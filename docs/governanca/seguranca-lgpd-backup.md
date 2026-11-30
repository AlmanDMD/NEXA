# 🛡️ Relatório de Conformidade LGPD, Segurança e Plano de Backup — Sistema NEXA

> **ID do Card**: `DOC-017` | **Epic**: `EPIC-10: Relatórios, Governança de Dados & Qualidade`  
> **Sprint / Lote**: `Lote 5 (S5)` | **Prioridade**: `P1` | **Estimativa**: `3 SP`  
> **Rastreabilidade**: ⬅️ Anterior: [`DOC-016` — Plano e Relatório de Testes](../qualidade/plano-e-relatorio-testes.md) | ➡️ Próximo: [`DOC-018` — ADRs e Deploy](../arquitetura/adrs-e-deploy.md)  
> **Desbloqueia**: `DOC-020`  
> **Última Revisão**: Novembro/2026

---

## 📌 Sumário

1. [Conformidade com a LGPD (Lei nº 13.709/2018) — Privacy by Design](#1-conformidade-com-a-lgpd-lei-nº-137092018--privacy-by-design)
2. [Controles Técnicos de Segurança e Criptografia](#2-controles-técnicos-de-segurança-e-criptografia)
3. [Isolamento de Dados e Proteção de Registros Confidenciais (RLS + RBAC)](#3-isolamento-de-dados-e-proteção-de-registros-confidenciais-rls--rbac)
4. [Política de Retenção e Anonimização Irreversível (`DB-049`)](#4-política-de-retenção-e-anonimização-irreversível-db-049)
5. [Plano de Continuidade, Backup e Restauração (`DB-048`)](#5-plano-de-continuidade-backup-e-restauração-db-048)
6. [Diretriz Ética de Inteligência Pedagógica e Transparência](#6-diretriz-ética-de-inteligência-pedagógica-e-transparência)

---

## 1. Conformidade com a LGPD (Lei nº 13.709/2018) — Privacy by Design

O Sistema **NEXA** aplica os princípios da LGPD desde a modelagem do banco de dados até a interface do usuário:

| Princípio LGPD | Implementação Técnica Verificada no Repositório |
|---|---|
| **Finalidade e Adequação** | Coleta estrita de dados necessários ao acompanhamento formativo SENAI (frequência, avaliações, competências, pedidos de apoio). |
| **Minimização de Dados (`DB-007`)** | Separação 1:1 entre credenciais (`users`) e Dados Pessoais Identificáveis — PII (`user_profiles`), permitindo anonimização sem destruir métricas acadêmicas. |
| **Segurança e Sigilo** | Hash Bcrypt (`rounds=12`), JWT + `HttpOnly` Refresh Rotation, criptografia dupla `AES-256-GCM + Fernet` em `pedagogical_notes` e Row-Level Security (RLS) em 4 tabelas sensíveis. |
| **Prevenção e Não Discriminação** | Alertas precoces e diagnósticos explicáveis exibem métricas objetivas e nota ética explícita, proibindo rotulação automática ou exposição competitiva entre alunos. |
| **Responsabilização e Prestação de Contas** | Tabela imutável `audit_logs` registrando operações sensíveis e tentativas bloqueadas de acesso indevido com mascaramento de segredos (`BE-048`). |
| **Eliminação / Anonimização (`DB-049`)** | Retenção institucional padrão de **5 anos** após encerramento/inativação e função SQL `fn_anonymize_user_lgpd` / CLI `npm run db:lgpd-anonymize`. |

---

## 2. Controles Técnicos de Segurança e Criptografia

### 2.1. Autenticação e Proteção de Credenciais (`backend/app/core/security.py`)
- **Hash de Senhas (`PasswordHasher`)**: utiliza **Bcrypt** com salt aleatório por usuário, fator de custo padrão **`rounds = 12`** (`BCRYPT_ROUNDS`), validação contra bytes nulos/excesso (>72 bytes) e verificação contra *timing attacks* com comparação em tempo constante (`hmac.compare_digest` + hash *dummy* para contas inexistentes).
- **Sessão JWT + Cookie HttpOnly**:
  - `access_token`: JWT assinado em `HS256` com expiração de **15 minutos** (`ACCESS_TOKEN_EXPIRE_MINUTES=15`).
  - `refresh_token`: validade de **7 dias** (`REFRESH_TOKEN_EXPIRE_DAYS=7`), trafegado exclusivamente em cookie `HttpOnly`, `SameSite=lax/strict`, `Secure=true`, persistido em `auth_sessions` via hash SHA-256 com rotação automática e revogação em caso de reuso.

### 2.2. Criptografia em Dupla Camada para Notas Pedagógicas (`backend/app/core/encryption.py`)
A classe `PedagogicalNoteCipher` protege o campo `note_content` da tabela `pedagogical_notes` antes da persistência:
1. **Camada Interna (`AES-256-GCM`)**: chave de 256 bits derivada via `SHA-256`, nonce aleatório de **96 bits** (`os.urandom(12)`) e dados autenticados (`b"pedagogical_notes"`), garantindo confidencialidade e integridade autenticada (AEAD).
2. **Camada Externa (`Fernet`)**: encapsulamento em token Fernet (`AES-128-CBC + HMAC-SHA256` com carimbo temporal), armazenado com prefixo `ENC::FERNET+AES256GCM::`.
- Resultado: mesmo diante de acesso direto a um dump SQL da tabela `pedagogical_notes`, o conteúdo das observações pedagógicas permanece ilegível sem `PEDAGOGICAL_NOTE_ENCRYPTION_KEY`.

### 2.3. Auditoria Imutável e Sanitização (`audit_logs` / `BE-048`)
- Registra `user_id`, `action`, `entity`, `entity_id`, `old_values`, `new_values`, `ip_address` e `created_at` para: retificação de notas, alteração de status de matrícula, resolução de alertas acadêmicos, criação/leitura de observações pedagógicas, tentativas bloqueadas (`403`) de acesso por estudantes a pareceres docentes e execução de rotinas LGPD.
- Campos sensíveis (`password`, `token`, `secret`, `authorization`) são sanitizados/mascarados antes da persistência e listagem.

---

## 3. Isolamento de Dados e Proteção de Registros Confidenciais (RLS + RBAC)

### 3.1. Princípio do Menor Privilégio (RBAC)
- Endpoints validam papel (`ADMIN`, `COORDINATOR`, `TEACHER`, `STUDENT`) via `require_role(...)` e vínculo contextual de turma (`teacher_assignments`).
- **Prevenção de IDOR**: todas as chaves primárias utilizam **`UUID v4`** (`gen_random_uuid()`), e rotas de aluno verificam propriedade do `student_id` contra o usuário autenticado.
- **Pedidos de Ajuda Confidenciais (`help_requests` / `chat_messages`)**: visíveis apenas para o estudante autor e docentes/coordenadores autorizados da turma.
- **Observações Pedagógicas (`pedagogical_notes`)**: acesso **integralmente bloqueado para `STUDENT`** (HTTP `403` + registro automático em `audit_logs`) e filtrado por `visibility_scope` (`PRIVATE_AUTHOR`, `TEACHERS_AND_COORD`, `COORDINATION_ONLY`).

### 3.2. Row-Level Security (RLS) no PostgreSQL 16
Conforma validado em `DB-050`, **4 tabelas sensíveis** possuem políticas nativas de RLS ativas no banco:
1. `student_self_assessments` (isolamento das respostas de autoavaliação por estudante);
2. `help_requests` (sigilo dos pedidos de apoio);
3. `chat_messages` (sigilo das mensagens da thread de apoio);
4. `pedagogical_notes` (sigilo das observações docentes restritas).

---

## 4. Política de Retenção e Anonimização Irreversível (`DB-049`)

- **Prazo Padrão de Retenção**: **5 anos** após conclusão ou inativação do vínculo acadêmico.
- **Execução Individual / Lote**: `fn_anonymize_user_lgpd` e `fn_enforce_lgpd_retention_policy(p_retention_years, p_actor_id)`, acionáveis via `npm run db:lgpd-anonymize` (`scripts/db-lgpd-anonymize.js`).
- **Tratamento por Tabela**:
  - `users`: `email` → `anon_<sha256_20>@anonymized.nexa.local`, `password_hash` irreversível, `is_active = FALSE`;
  - `user_profiles`: `full_name` → `Titular Anonimizado #<HASH8>`, `registration_number` → `ANON-<HASH12>`, `phone`/`avatar_url`/`bio` → `NULL`;
  - `auth_sessions`: `is_revoked = TRUE`, `ip_address = '0.0.0.0'`, `user_agent = 'ANONYMIZED_LGPD'`;
  - `help_requests`, `chat_messages`, `pedagogical_notes`: textos livres substituídos por marcadores `[ANONIMIZADO LGPD]`;
  - `student_self_assessments`: `difficulty_notes = NULL`, mantendo escalas numéricas anônimas;
  - `enrollments`, `attendance_records`, `student_grades`, `skill_evidences`: preservados sem PII para não distorcer séries históricas institucionais.
- **Auditoria da Anonimização**: `audit_logs` registra apenas metadados quantitativos e prefixo de hash, **jamais** armazenando nome, e-mail ou telefone original.

---

## 5. Plano de Continuidade, Backup e Restauração (`DB-048`)

### 5.1. Objetivos de Recuperação (RPO / RTO)
- **RPO (Recovery Point Objective)**: **`<= 24 horas`** (rotina diária automatizada de dump comprimido `pg_dump -Fc -Z 9`).
- **RTO (Recovery Time Objective)**: **`<= 30 minutos`** para subida de container limpo + validação SHA-256 + `pg_restore --clean --if-exists`.
- **Retenção de Cópias**: rotação automática preservando os **7 backups mais recentes** em `backups/` (pasta explicitamente ignorada no `.gitignore`), sempre acompanhados de `.sha256` e `.meta.json`.

### 5.2. Passo a Passo Operacional de Backup e Restore

**Gerar Backup:**
```bash
# Multiplataforma (Node / Windows / Linux)
npm run db:backup

# Linux / macOS / CI direto
bash scripts/db-backup.sh
```

**Restaurar e Auditar Integridade:**
```bash
# 1. Validar hash SHA-256 e restaurar dump alvo
npm run db:restore -- backups/nexa_backup_YYYYMMDD_HHMMSS.dump nexa_senai_db
# ou em Linux / CI:
bash scripts/db-restore.sh backups/nexa_backup_YYYYMMDD_HHMMSS.dump nexa_senai_db

# 2. Verificar integridade completa pós-restore
npm run db:verify
```

---

## 6. Diretriz Ética de Inteligência Pedagógica e Transparência

Tanto o **Motor Explicável de Risco** (`RiskEngineService`) quanto o **Motor de Diagnóstico** (`DiagnosticService`) incorporam travas éticas explícitas (`ETHICAL_PEDAGOGICAL_DISCLAIMER` e `SELF_ASSESSMENT_NON_DEFINITIVE_DISCLAIMER`):
1. **Zero Caixa-Preta**: todo alerta exibe a regra exata acionada (`ATTENDANCE_CRITICAL_BELOW_75`, `ATTENDANCE_PREVENTIVE_75_TO_78`, `LATE_TASKS_*`, `GRADE_DROP`) e o `metric_snapshot` do momento da avaliação.
2. **Apoio, Não Punição**: alertas e diagnósticos nunca reprovam alunos nem geram rótulos determinísticos; servem exclusivamente para orientar o acolhimento humano do professor e da coordenação.
3. **Transparência de Limitações**: quando não há evidências práticas suficientes em `skill_evidences`, o sistema classifica explicitamente como `INSUFFICIENT_EVIDENCE` em vez de inferir nota ou competência.

---

*Documento elaborado pela Squad de Documentação — Projeto Integrador SENAI.*  
*Referência: DOC-017 | Epic: EPIC-10 | Sprint S5 | Issue #168*
