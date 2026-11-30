# 📑 Especificação de Requisitos Funcionais e Não-Funcionais — Sistema NEXA

> **ID do Card**: `DOC-002` | **Epic**: `EPIC-01: Autenticação, Perfis (RBAC) & Segurança`  
> **Sprint / Lote**: `Lote 1 (S1)` | **Prioridade**: `P0` | **Estimativa**: `3 SP`  
> **Rastreabilidade**: ⬅️ Anterior: [`DOC-001` — Visão do Produto](./visao-produto.md) | ➡️ Próximo: [`DOC-003` — Personas e Jornadas](../design/personas-jornadas.md)  
> **Desbloqueia**: `DOC-004`, `DOC-005`, `DOC-008`, `DOC-013`, `DOC-016`, `DOC-017`  
> **Última Revisão**: Novembro/2026

---

## 📌 Sumário

1. [Objetivo e Convenções da Especificação](#1-objetivo-e-convenções-da-especificação)
2. [Classificação de Prioridades (MoSCoW)](#2-classificação-de-prioridades-moscow)
3. [Requisitos Funcionais (`RF-01` a `RF-36`)](#3-requisitos-funcionais-rf-01-a-rf-36)
4. [Requisitos Não-Funcionais (`RNF-01` a `RNF-16`)](#4-requisitos-não-funcionais-rnf-01-a-rnf-16)
5. [Matriz de Rastreabilidade Épicos × Requisitos × Camadas](#5-matriz-de-rastreabilidade-épicos--requisitos--camadas)

---

## 1. Objetivo e Convenções da Especificação

Este documento estabelece com rigor analítico os **Requisitos Funcionais (RF)** e os **Requisitos Não-Funcionais (RNF)** do **Sistema NEXA** (Nexo Educacional de Acompanhamento Acadêmico — SENAI), derivando diretamente dos problemas (`P-01` a `P-06`) e objetivos específicos (`OE-01` a `OE-08`) formalizados em [`DOC-001`](./visao-produto.md).

Cada requisito possui:
- **Código único** (`RF-XX` ou `RNF-XX`);
- **Prioridade MoSCoW** (`Must`, `Should`, `Could`, `Won't`);
- **Épico associado** (`EPIC-01` a `EPIC-10`);
- **Critério verificável e rastreabilidade** para os módulos reais de Banco de Dados (`DB-*`), Back-end (`BE-*`) e Front-end (`FE-*`).

---

## 2. Classificação de Prioridades (MoSCoW)

| Categoria | Significado no Projeto NEXA |
|---|---|
| **`Must` (Obrigatório)** | Essencial ao MVP e à aprovação pedagógica/técnica na banca SENAI; sua ausência inviabiliza o sistema. |
| **`Should` (Importante)** | Alta agregação de valor pedagógico, analítico ou operacional; incluído na entrega v1.0.0 sempre que possível. |
| **`Could` (Desejável)** | Aprimoramentos de experiência e visualização que não bloqueiam o núcleo funcional. |
| **`Won't` (Fora do Escopo v1.0)** | Itens explicitamente postergados para versões futuras pós-MVP (ex.: integração direta com ERP legado corporativo ou chat síncrono em tempo real via WebSockets). |

---

## 3. Requisitos Funcionais (`RF-01` a `RF-36`)

### 3.1. `EPIC-01` — Autenticação, Perfis (RBAC) & Segurança

| Código | Requisito Funcional | Prioridade | Critério de Verificação / Origem |
|---|---|:---:|---|
| **`RF-01`** | **Cadastro de Usuários com Papel RBAC**: Permitir o registro de usuários com e-mail institucional único (normalizado em minúsculas), senha com validação mínima de complexidade e atribuição de papel (`ADMIN`, `COORDINATOR`, `TEACHER`, `STUDENT`), isolando dados pessoais em `user_profiles`. | `Must` | `POST /api/v1/auth/register` (`BE-005`, `DB-006`, `DB-007`) |
| **`RF-02`** | **Autenticação com JWT e Refresh Token em Cookie HttpOnly**: Autenticar credenciais contra hash Bcrypt (`rounds >= 12`) e emitir `access_token` JWT (15 min) no corpo JSON e `refresh_token` rotativo (7 dias) em cookie `HttpOnly`, `SameSite`. | `Must` | `POST /api/v1/auth/login`, `/refresh`, `/logout` (`BE-005`..`BE-008`, `DB-008`) |
| **`RF-03`** | **Consulta do Perfil Autenticado e Redirecionamento por Papel**: Disponibilizar endpoint `/api/v1/auth/me` retornando identidade, perfil e escopo de permissões para redirecionar professores/coordenadores ao `/dashboard` e estudantes ao `/aluno/painel`. | `Must` | `GET /api/v1/auth/me` (`BE-010`, `FE-009`, `FE-010`) |
| **`RF-04`** | **Controle de Acesso Baseado em Papéis (RBAC) Granular**: Impor autorização estrita por papel e vínculo de turma (`teacher_assignments` para professores e matrícula própria para alunos), retornando HTTP `401` (não autenticado) ou `403` (sem permissão). | `Must` | `require_role` / `require_roles` (`BE-009`, `FE-008`) |

### 3.2. `EPIC-02` — Gestão Acadêmica & Estrutura Curricular SENAI

| Código | Requisito Funcional | Prioridade | Critério de Verificação / Origem |
|---|---|:---:|---|
| **`RF-05`** | **Gestão de Cursos Técnicos SENAI**: Cadastrar, listar (com paginação e busca), consultar, atualizar e desativar logicamente cursos técnicos (impedindo desativação se houver turmas ativas). | `Must` | `/api/v1/courses` (`BE-011`, `DB-011`, `FE-011`) |
| **`RF-06`** | **Gestão de Turmas Acadêmicas e Ciclo de Vida**: Criar turmas vinculadas a cursos com turno (`MORNING`, `AFTERNOON`, `NIGHT`), período letivo, lotação máxima e transição controlada de status (`PLANNING`, `ACTIVE`, `COMPLETED`, `ARCHIVED`). | `Must` | `/api/v1/classes`, `PATCH /classes/{id}/status` (`BE-012`, `DB-012`, `FE-012`) |
| **`RF-07`** | **Gestão de Disciplinas Técnicas**: Cadastrar, listar e atualizar unidades curriculares teórico-práticas vinculadas ao curso com carga horária e ementa. | `Must` | `/api/v1/subjects` (`BE-013`, `DB-013`, `FE-013`) |
| **`RF-08`** | **Gestão de Módulos de Aprendizagem Prática**: Estruturar cada disciplina em módulos sequenciais de oficina (`learning_modules`) com ordem didática, carga horária prática e nota mínima de aprovação (`passing_score`). | `Must` | `/api/v1/modules`, `/subjects/{id}/modules` (`BE-014`, `DB-014`, `FE-014`) |
| **`RF-09`** | **Catálogo e Matriz de Competências Técnicas**: Cadastrar competências (`TECHNICAL`, `SAFETY`, `PROCEDURAL`) e associá-las aos módulos práticos com peso e nível requerido (`1` a `5`). | `Must` | `/api/v1/competencies`, `/modules/{id}/competencies` (`BE-015`, `DB-015`, `DB-016`, `FE-015`) |
| **`RF-10`** | **Matrícula de Estudantes com Validação de Vagas e Status**: Matricular alunos em turmas validando unicidade (`student_id, class_id`) e limite `max_students`, além de permitir consulta da turma e alteração auditada do status da matrícula (`ACTIVE`, `COMPLETED`, `DROPPED`, `SUSPENDED`). | `Must` | `/api/v1/enrollments`, `/classes/{id}/students` (`BE-016`, `BE-017`, `BE-019`, `DB-017`, `DB-019`) |
| **`RF-11`** | **Alocação Docente em Turma e Disciplina**: Vincular professores (`TEACHER`) a pares `(class_id, subject_id)` garantindo autorização contextual no diário e em avaliações. | `Must` | `/api/v1/teacher-assignments` (`BE-018`, `DB-018`) |

### 3.3. `EPIC-03` — Diário de Classe: Notas & Frequência

| Código | Requisito Funcional | Prioridade | Critério de Verificação / Origem |
|---|---|:---:|---|
| **`RF-12`** | **Registro de Aulas no Diário de Classe**: Cadastrar aulas ministradas com data, carga horária (`1..8h`), laboratório/oficina e resumo do conteúdo, pré-inicializando os registros de presença dos alunos ativos. | `Must` | `POST /api/v1/lessons`, `GET /api/v1/classes/{id}/lessons` (`BE-021`, `DB-021`, `FE-021`) |
| **`RF-13`** | **Chamada Rápida em Lote (1 Clique)**: Registrar ou atualizar presença (`PRESENT`, `ABSENT`, `LATE`, `JUSTIFIED`), horas ausentes e justificativa em lote, recalculando `attendance_rate` na matrícula e verificando o limite legal de 75%. | `Must` | `POST /api/v1/lessons/{id}/attendance` (`BE-022`, `DB-022`, `FE-022`, `FE-023`) |
| **`RF-14`** | **Extrato Consolidado de Frequência do Estudante**: Exibir ao aluno e aos docentes o histórico de presença detalhado por disciplina e módulo com alerta visual de proximidade ao limite regimental de 75%. | `Must` | `GET /api/v1/students/{id}/attendance` (`BE-023`, `FE-023`, `FE-037`) |
| **`RF-15`** | **Cadastro de Avaliações Formativas e Lançamento de Notas em Lote**: Cadastrar provas, microavaliações e projetos (`EXAM`, `MICRO_EVALUATION`, `PROJECT`) e lançar notas/recuperações em lote com registro de retificações em `audit_logs`. | `Must` | `/api/v1/assessments`, `/assessments/{id}/grades` (`BE-027`, `DB-027`, `DB-028`, `FE-027`) |
| **`RF-16`** | **Cálculo de Médias Ponderadas e Bloqueio de Período Fechado**: Calcular e consolidar médias ponderadas da turma (`final_grade`) e impedir mutações em notas, presenças e submissões quando a turma estiver `COMPLETED` ou `ARCHIVED` (exceto via processo autorizado/trigger). | `Must` | `POST /api/v1/classes/{id}/calculate-averages`, `/grades-summary` (`BE-028`, `BE-029`, `DB-029`, `FE-028`) |

### 3.4. `EPIC-04` — Atividades Práticas de Oficina & Competências

| Código | Requisito Funcional | Prioridade | Critério de Verificação / Origem |
|---|---|:---:|---|
| **`RF-17`** | **Cadastro de Atividades Práticas com Rubricas Industriais**: Criar tarefas de bancada/oficina vinculadas a módulo prático com prazo, desenho técnico (`blueprint_url`), obrigatoriedade e critérios de rubrica associados a competências (ex.: tolerância dimensional, EPI/NR-10/NR-12), gerando entregas `PENDING`. | `Must` | `POST /api/v1/practical-tasks`, `GET /modules/{id}/practical-tasks` (`BE-024`, `DB-023`, `DB-024`, `FE-024`) |
| **`RF-18`** | **Avaliação Prática por Rubrica e Geração de Evidências**: Permitir ao professor validar conclusão e pontuar cada critério na escala `1..5`, gerando automaticamente registros em `submission_evaluations` e `skill_evidences`. | `Must` | `POST /api/v1/tasks/{id}/evaluations` (`BE-025`, `DB-025`, `DB-026`, `DB-033`, `FE-025`, `FE-026`) |
| **`RF-19`** | **Consulta de Pendências Práticas do Estudante**: Listar para o aluno (e seus professores) as tarefas `PENDING`, `LATE`, `SUBMITTED` e `EVALUATED` com destaque de prazo. | `Must` | `GET /api/v1/students/{id}/pending-tasks` (`BE-026`, `FE-036`) |

### 3.5. `EPIC-05` — Dashboard Híbrido do Professor & Visão 360°

| Código | Requisito Funcional | Prioridade | Critério de Verificação / Origem |
|---|---|:---:|---|
| **`RF-20`** | **Dashboard Híbrido do Professor (KPIs e Evolução Modular)**: Exibir KPIs da turma (média geral, frequência média, entregas pendentes, alunos em atenção), gráfico de evolução de competências/módulos e lista filtrável da turma apoiados em `vw_student_360_performance`. | `Must` | `GET /api/v1/dashboard/teacher/classes/{id}` (`BE-031`, `DB-036`, `FE-031`, `FE-033`) |
| **`RF-21`** | **Ficha 360° Individual do Estudante**: Consolidar em tela única notas, frequência por módulo, entregas de oficina, radar de competências, histórico de marcos e alertas ativos do aluno. | `Must` | `GET /api/v1/students/{id}/360` (`BE-031`, `FE-034`) |
| **`RF-22`** | **Motor Explicável de Risco Acadêmico Precoce**: Avaliar regras determinísticas auditáveis (frequência `< 75%` `CRITICAL` ou `< 78%` `HIGH`, `>= 2`/`>= 3` tarefas atrasadas, média `< passing_score`), gravando `academic_alerts` com `explainable_reason`, `metric_snapshot` e ação pedagógica recomendada, sem rótulos punitivos. | `Must` | `POST /api/v1/dashboard/teacher/classes/{id}/evaluate-risk`, `GET /at-risk` (`BE-032`, `BE-033`, `DB-034`, `DB-037`, `FE-032`) |
| **`RF-23`** | **Gestão, Assunção e Resolução Auditada de Alertas**: Permitir ao professor/coordenador assumir (`ACKNOWLEDGED`) ou encerrar (`RESOLVED`) alertas acadêmicos registrando intervenção pedagógica e consultando seu histórico. | `Should` | `PATCH /api/v1/alerts/{id}/resolve`, `GET /alerts/{id}/history` (`BE-039`) |

### 3.6. `EPIC-06` — Portal de Autonomia do Aluno & Pendências

| Código | Requisito Funcional | Prioridade | Critério de Verificação / Origem |
|---|---|:---:|---|
| **`RF-24`** | **Portal de Autonomia do Aluno**: Exibir visão personalizada exclusiva do estudante autenticado com progresso por módulo, notas, termômetro regimental de 75% de frequência, radar de competências e linha do tempo de marcos (`student_milestone_history`). | `Must` | `GET /api/v1/dashboard/student/me` (`BE-034`, `DB-039`, `FE-035`, `FE-037`, `FE-038`, `FE-039`) |
| **`RF-25`** | **Visualização e Exportação de Boletim Individual**: Permitir ao estudante consultar suas notas por etapa (`AV1`, `AV2`, `Oficina Prática`) e exportar seu boletim individual em PDF/impressão estruturada na interface. | `Should` | `/aluno/notas` (`FE-037`) |

### 3.7. `EPIC-07` — Autoavaliação & Motor de Diagnóstico Explicável

| Código | Requisito Funcional | Prioridade | Critério de Verificação / Origem |
|---|---|:---:|---|
| **`RF-26`** | **Gestão de Questionários de Autoavaliação**: Permitir que professores criem formulários de autoavaliação vinculados a módulos e competências com janela de abertura/fechamento (`opens_at`, `closes_at`) e reabertura controlada. | `Should` | `POST/PATCH/GET /api/v1/self-assessments/forms` (`BE-035`, `DB-031`, `FE-041`) |
| **`RF-27`** | **Submissão de Autoavaliação pelo Estudante**: Permitir ao aluno registrar nível percebido (`1..5`), índice de confiança (`1..5`) e observações de dificuldade por competência, garantindo isolamento estrito entre estudantes. | `Should` | `POST /api/v1/self-assessments/submit` (`BE-036`, `DB-032`, `FE-041`) |
| **`RF-28`** | **Cruzamento Diagnóstico Explicável (Autoavaliação × Evidência Prática)**: Classificar cada competência em `ALIGNED`, `OVERCONFIDENCE_RISK` (`gap >= 1.50`), `UNDERCONFIDENCE_SUPPORT` (`gap <= -1.50`) ou `INSUFFICIENT_EVIDENCE`, exibindo texto explicativo, nota de limitações e comparativo visual. | `Should` | `POST /classes/{id}/diagnostics/evaluate`, `GET /diagnostics/discrepancies` (`BE-037`, `BE-038`, `DB-035`, `DB-038`, `FE-042`) |

### 3.8. `EPIC-08` — Comunicação Oficial & Solicitações Confidenciais

| Código | Requisito Funcional | Prioridade | Critério de Verificação / Origem |
|---|---|:---:|---|
| **`RF-29`** | **Mural Oficial de Avisos da Turma**: Permitir publicação, edição, fixação e exclusão de avisos por docentes/coordenadores com prioridade (`NORMAL`, `IMPORTANT`, `URGENT`) e consulta filtrada por turma/disciplina pelos alunos matriculados. | `Should` | `/api/v1/announcements` (`BE-041`, `BE-042`, `DB-041`, `FE-043`) |
| **`RF-30`** | **Canal Confidencial de Pedidos de Ajuda e Mentoria**: Permitir ao estudante abrir chamado confidencial (`TECHNICAL_DOUBT`, `PRACTICAL_DIFFICULTY`, `PERSONAL_PEDAGOGICAL`), trocar mensagens internas (`chat_messages`) com o professor designado e permitir ao docente atender e encerrar o chamado com resumo de resolução. | `Must` | `/api/v1/help-requests` (`BE-043`, `BE-044`, `DB-042`, `DB-044`, `FE-044`, `FE-045`) |
| **`RF-31`** | **Diário de Observações Pedagógicas Restritas e Criptografadas**: Permitir a professores/coordenadores registrar pareceres pedagógicos protegidos por criptografia autenticada (`AES-256-GCM + Fernet`) e `visibility_scope` (`PRIVATE_AUTHOR`, `TEACHERS_AND_COORD`, `COORDINATION_ONLY`), bloqueando e auditando qualquer acesso de `STUDENT`. | `Must` | `POST /api/v1/pedagogical-notes`, `GET /students/{id}/pedagogical-notes` (`BE-045`, `DB-043`, `FE-046`) |

### 3.9. `EPIC-09` — Gamificação Pedagógica Transparente & Níveis

| Código | Requisito Funcional | Prioridade | Critério de Verificação / Origem |
|---|---|:---:|---|
| **`RF-32`** | **Cálculo Automático de Nível e Desbloqueio de Conquistas (Badges)**: Calcular XP e níveis individuais de habilidade com base em entregas práticas avaliadas, assiduidade e marcos acadêmicos, desbloqueando `gamification_badges` sem rankings públicos punitivos. | `Could` | `GamificationService` (`BE-047`, `DB-045`, `DB-046`) |
| **`RF-33`** | **Consulta Transparente de Badges e Critérios de XP**: Exibir ao estudante suas insígnias conquistadas, próximas conquistas e critérios explícitos de pontuação para cada badge. | `Could` | `GET /api/v1/gamification/badges` (`BE-046`, `FE-047`) |

### 3.10. `EPIC-10` — Relatórios, Governança de Dados & Qualidade

| Código | Requisito Funcional | Prioridade | Critério de Verificação / Origem |
|---|---|:---:|---|
| **`RF-34`** | **Exportação de Relatórios Consolidados de Turma**: Exportar indicadores de desempenho, frequência e situação de risco por turma em formatos `CSV` e `JSON` para suporte a Conselhos de Classe. | `Should` | `GET /api/v1/reports/performance` (`BE-049`, `FE-048`) |
| **`RF-35`** | **Consulta de Logs de Auditoria de Ações Sensíveis**: Disponibilizar para `ADMIN` e `COORDINATOR` consulta paginada e filtrável da trilha `audit_logs` com mascaramento de segredos. | `Must` | `GET /api/v1/admin/audit-logs` (`BE-048`, `DB-009`) |
| **`RF-36`** | **Anonimização LGPD e Integração ERP Externa (Fora do Escopo v1.0)**: Suportar anonimização irreversível de PII (`fn_anonymize_user_lgpd` — `Must` via banco/CLI `DB-049`), mantendo **fora do escopo v1.0** (`Won't`) a sincronização bidirecional automática com ERPs escolares externos legados. | `Must` / `Won't` | `DB-049` (`Must`); ERP legado externo (`Won't` v1.0) |

---

## 4. Requisitos Não-Funcionais (`RNF-01` a `RNF-16`)

| Código | Categoria | Requisito Não-Funcional | Prioridade | Métrica Objetiva / Validação |
|---|---|---|:---:|---|
| **`RNF-01`** | **Performance** | **Latência de Endpoints da API e Dashboards**: As rotas de leitura padrão e dashboards consolidados devem responder abaixo do limiar de latência definido no projeto, apoiadas nas 3 views analíticas e nos 121 índices B-Tree/GIN/parciais. | `Must` | Tempo de resposta p95 `< 200 ms` nas rotas de dashboard (`BE-040`) e `< 50 ms` nas queries SQL indexadas (`DB-047`). |
| **`RNF-02`** | **Performance** | **Serialização JSON de Alta Velocidade**: A API FastAPI deve utilizar serializador de alta performance para payloads analíticos. | `Should` | Uso de `ORJSONResponse` como `default_response_class` em `backend/app/main.py`. |
| **`RNF-03`** | **Segurança** | **Hashing Seguro de Credenciais**: Senhas nunca podem ser armazenadas ou logadas em texto claro; deve ser aplicado salt dinâmico por usuário e mitigação contra timing attacks. | `Must` | Bcrypt com `rounds >= 12` (`DEFAULT_BCRYPT_ROUNDS=12`) e verificação em tempo constante (`hmac.compare_digest`). |
| **`RNF-04`** | **Segurança** | **Proteção de Sessão e Prevenção a XSS/CSRF**: Tokens de acesso devem ter vida curta e tokens de atualização devem trafegar em cookies protegidos com rotação automática e detecção de reuso. | `Must` | Access Token `15 min`; Refresh Token `7 dias` em cookie `HttpOnly`, `SameSite=lax/strict`, `Secure`. |
| **`RNF-05`** | **Segurança** | **Criptografia de Dados Pedagógicos Sensíveis**: Observações pedagógicas restritas devem ser cifradas na aplicação antes da persistência em banco. | `Must` | Dupla camada `AES-256-GCM` (nonce 96 bits) + `Fernet` (`PedagogicalNoteCipher`) em `pedagogical_notes`. |
| **`RNF-06`** | **Segurança** | **Prevenção de Enumeração de IDs (IDOR)**: Identificadores públicos e chaves primárias não devem usar inteiros sequenciais previsíveis e rotas devem validar propriedade/vínculo. | `Must` | Uso de `UUID v4` (`gen_random_uuid()`) em todas as tabelas e checagem de escopo/turma + RLS em 4 tabelas sensíveis. |
| **`RNF-07`** | **Privacidade / LGPD** | **Minimização, Retenção e Anonimização Irreversível**: Dados pessoais identificáveis (PII) devem ficar isolados em `user_profiles` e possuir rotina automatizada de retenção e anonimização irreversível sem corromper estatísticas históricas. | `Must` | Retenção padrão de `5 anos` (`DB-049`), execução via `fn_anonymize_user_lgpd` / `npm run db:lgpd-anonymize` e zero PII em `audit_logs`. |
| **`RNF-08`** | **Auditabilidade** | **Trilha Imutável de Auditoria**: Alterações em notas, status de matrícula, resoluções de alerta e acessos a observações pedagógicas devem gerar registro persistente com mascaramento de credenciais. | `Must` | Tabela `audit_logs` com `action`, `entity`, `old_values`, `new_values`, `ip_address` e sanitização de campos sensíveis (`BE-048`). |
| **`RNF-09`** | **Usabilidade** | **Eficiência Operacional em Bancada de Oficina**: Fluxos repetitivos como chamada de turma e marcação de peça prática concluída devem exigir o mínimo de toques/cliques. | `Must` | Chamada da turma completa em `1 clique` (*"Marcar todos presentes"*) e avaliação de rubrica em tela única (`OE-01`). |
| **`RNF-10`** | **Responsividade** | **Compatibilidade Multi-Dispositivo**: A interface web deve adaptar-se fluentemente a desktops de secretaria, notebooks, tablets de oficina e smartphones de docentes/alunos. | `Must` | Layout responsivo Tailwind v4 sem overflow horizontal em viewports `>= 360px` (`FE-040`, `useMobileViewport`). |
| **`RNF-11`** | **Acessibilidade** | **Conformidade WCAG 2.1 Nível AA**: Contraste adequado, navegação por teclado, skip link para conteúdo principal, semântica HTML5 e atributos ARIA. | `Should` | `AccessibilityController` + skip link `#conteudo-principal` + contraste AA (`FE-049`). |
| **`RNF-12`** | **Disponibilidade & Recuperação** | **Backup Automatizado e Continuidade Operacional**: O banco PostgreSQL deve possuir rotinas automatizadas de backup comprimido, validação por checksum e restauração verificada. | `Must` | Retenção de últimos `7 backups`, verificação `SHA-256`, `RPO <= 24h` e `RTO <= 30 min` (`DB-048`). |
| **`RNF-13`** | **Portabilidade** | **Ambiente Reprodutível via Containers**: A infraestrutura de banco e scripts de inicialização devem rodar de forma determinística em Windows, Linux e macOS. | `Must` | `docker-compose.yml` com `postgres:16-alpine`, healthcheck automático e scripts multiplataforma (`.sh` + `.js`). |
| **`RNF-14`** | **Manutenibilidade** | **Arquitetura em Camadas e Tipagem Estrita**: Separação clara entre rotas, esquemas, regras de negócio e persistência, com validação estática de contratos. | `Must` | FastAPI (`routers -> schemas -> services -> repositories -> models`), Pydantic v2, `oxlint` no Front-end e 41 migrations SQL com hash SHA-256. |
| **`RNF-15`** | **Testabilidade** | **Cobertura e Verificação Automatizada Multi-Camada**: Todas as camadas devem possuir suítes automatizadas reproduzíveis cobrindo regras de negócio, integridade SQL, RBAC e fluxos críticos E2E. | `Must` | `44` arquivos Pytest (`316` funções de teste), `50` scripts de validação DB (`validate-db-001`..`050`), `7` testes de integridade referencial e `5` fluxos E2E Playwright (`FE-050`). |
| **`RNF-16`** | **Ética & Transparência** | **Explicabilidade Sem Rótulos Punitivos**: Nenhum algoritmo do sistema pode operar como caixa-preta ou gerar reprovação/rotulação automática; todo diagnóstico e alerta deve exibir métrica, critério e limitação. | `Must` | `ETHICAL_PEDAGOGICAL_DISCLAIMER` e `SELF_ASSESSMENT_NON_DEFINITIVE_DISCLAIMER` obrigatórios nos serviços `RiskEngineService` e `DiagnosticService`. |

---

## 5. Matriz de Rastreabilidade Épicos × Requisitos × Camadas

| Épico | Requisitos Associados | Cards de Banco (`DB`) | Cards de Back-end (`BE`) | Cards de Front-end (`FE`) |
|---|---|---|---|---|
| **EPIC-01**: Autenticação, Perfis & Segurança | `RF-01`..`RF-04`, `RNF-03`..`RNF-08` | `DB-001`..`DB-010` | `BE-001`..`BE-010` | `FE-001`..`FE-010` |
| **EPIC-02**: Gestão Acadêmica SENAI | `RF-05`..`RF-11` | `DB-011`..`DB-020` | `BE-011`..`BE-020` | `FE-011`..`FE-020` |
| **EPIC-03**: Diário de Classe: Notas & Frequência | `RF-12`..`RF-16`, `RNF-09` | `DB-021`, `DB-022`, `DB-027`..`DB-030` | `BE-021`..`BE-023`, `BE-027`..`BE-030` | `FE-021`..`FE-023`, `FE-027`..`FE-030` |
| **EPIC-04**: Atividades Práticas & Rubricas | `RF-17`..`RF-19`, `RNF-09` | `DB-023`..`DB-026`, `DB-033` | `BE-024`..`BE-026` | `FE-024`..`FE-026` |
| **EPIC-05**: Dashboard do Professor & Visão 360° | `RF-20`..`RF-23`, `RNF-01`, `RNF-16` | `DB-034`, `DB-036`, `DB-037`, `DB-040` | `BE-031`..`BE-033`, `BE-039`, `BE-040` | `FE-031`..`FE-034` |
| **EPIC-06**: Portal de Autonomia do Aluno | `RF-24`, `RF-25`, `RNF-10`, `RNF-11` | `DB-036`, `DB-039` | `BE-034` | `FE-035`..`FE-040` |
| **EPIC-07**: Autoavaliação & Diagnóstico Explicável | `RF-26`..`RF-28`, `RNF-16` | `DB-031`, `DB-032`, `DB-035`, `DB-038` | `BE-035`..`BE-038` | `FE-041`, `FE-042` |
| **EPIC-08**: Comunicação & Canal Confidencial | `RF-29`..`RF-31`, `RNF-05` | `DB-041`..`DB-044` | `BE-041`..`BE-045` | `FE-043`..`FE-046` |
| **EPIC-09**: Gamificação Transparente | `RF-32`, `RF-33` | `DB-045`, `DB-046` | `BE-046`, `BE-047` | `FE-047` |
| **EPIC-10**: Relatórios, Governança & Qualidade | `RF-34`..`RF-36`, `RNF-12`..`RNF-15` | `DB-047`..`DB-050` | `BE-048`..`BE-050` | `FE-048`..`FE-050` |

---

*Documento elaborado pela Squad de Documentação — Projeto Integrador SENAI.*  
*Referência: DOC-002 | Epic: EPIC-01 | Sprint S1 | Issue #63*
