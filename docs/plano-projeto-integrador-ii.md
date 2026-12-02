# Plano de Execução e Evidências — Projeto Integrador II

**Projeto:** NEXA — Sistema Inteligente de Monitoramento do Desempenho Acadêmico  
**Escopo Temático:** DevOps, Ciência de Dados e Computação em Nuvem  
**Versão de Referência:** `v1.0.0` | **Data:** Dezembro de 2026  
**Repositório Oficial:** `https://github.com/AlmanDMD/NEXA`  
**Aplicação em Produção (Front-end):** `https://nexa-six-puce.vercel.app`  
**API em Produção (Back-end):** `https://nexa-backend-api-qtjm.onrender.com` (`GET /health`)

---

## 1. Problema, Público-Alvo, Valor e Escopo

### 1.1 Problema de Negócio
Instituições de ensino técnico e profissionalizante frequentemente gerenciam frequência, notas, avaliações práticas de oficina e alertas de evasão em planilhas isoladas e registros manuais. Essa fragmentação impede a identificação precoce de estudantes com risco de reprovação por falta (< 75% de presença) ou queda de rendimento, além de dificultar o acompanhamento transparente pelo próprio aluno.

### 1.2 Usuários e Perguntas Respondidas
- **Professor:** *Qual é a taxa de frequência e a média geral por turma? Quais estudantes estão abaixo de 75% de presença ou em risco pedagógico? Onde há discrepância entre o que o aluno acredita dominar e o resultado prático?*
- **Aluno:** *Como está minha média geral e minha frequência regimental? Quais disciplinas exigem atenção imediata e quais orientações meus professores registraram?*

### 1.3 Valor Gerado
Centralizar o ciclo de monitoramento acadêmico em uma plataforma web segura em nuvem, com autenticação separada por perfil (RBAC: `STUDENT` e `TEACHER`), cálculo automatizado de indicadores pedagógicos e rastreabilidade completa via auditoria e pipeline de entrega contínua.

### 1.4 Escopo Definido e Limites (Fora de Escopo)
- **Dentro do escopo obrigatório (PI II):**
  - Fluxo completo ponta a ponta: `Fonte de dados → Ingestão → Validação/Armazenamento (PostgreSQL 16 / Supabase) → Indicadores → API REST (FastAPI / Render) → Aplicação Web (React / Vercel) → Pipeline CI/CD → Logs e Recuperação`.
  - Autenticação institucional com separação rigorosa de perfis (`STUDENT` / `TEACHER`), hash Bcrypt (cost 12), JWT + Refresh Token HttpOnly e Row Level Security (RLS) no Supabase.
- **Fora do escopo da entrega atual (Extensões Futuras):**
  - Automação industrial (sensores IoT, CLP ou telemetria MQTT) — classificada como opcional no guia do PI II e mantida fora do escopo crítico para não comprometer segurança e estabilidade.
  - Integração direta com ERPs acadêmicos proprietários externos.

---

## 2. Arquitetura, Fluxo de Dados e Computação em Nuvem

### 2.1 Fluxo Mínimo Implementado
```
[Dados Institucionais / Sintéticos (LGPD)]
        │
        ▼
[Ingestão & Validação] ──► Pydantic v2 (API) + CHECK Constraints & Triggers (PostgreSQL 16)
        │
        ▼
[Armazenamento em Nuvem] ──► Supabase PostgreSQL 16 (us-west-2) + RLS Ativo + pgcrypto
        │
        ▼
[Análise & Indicadores] ──► Views Analíticas SQL + Serviços de Dashboard & Motor de Risco
        │
        ▼
[API REST em Nuvem] ──► Render (FastAPI + Uvicorn + Python 3.12 + SQLAlchemy 2.0 + psycopg v3)
        │
        ▼
[Aplicação Web em Nuvem] ──► Vercel (React 19 + Vite 8 + Tailwind CSS v4)
        │
        ▼
[Observabilidade & DevOps] ──► Logs JSON (Loguru) + /health + audit_logs + GitHub Actions CI
```

### 2.2 Serviços Publicados em Produção

| Camada | Plataforma | Endereço / Identificador | Health / Diagnóstico |
|---|---|---|---|
| **Front-end Web** | Vercel | `https://nexa-six-puce.vercel.app` | SPA com rewrites (`frontend/vercel.json`) e `VITE_API_URL` |
| **Back-end API** | Render (Oregon) | `https://nexa-backend-api-qtjm.onrender.com` | `GET /health` → `HTTP 200 {"status":"ok"}` e Swagger `/docs` |
| **Banco de Dados** | Supabase (Oregon) | Projeto `NEXA-Monitoramento Academico` (`us-west-2`) | PostgreSQL 16 via Session Pooler IPv4 (`sslmode=require`) + RLS |

### 2.3 Variáveis de Ambiente (Sem Exposição de Credenciais)
Nenhuma credencial, token ou arquivo `.env` real é versionado no Git (`.gitignore` bloqueia `.env`, mantendo apenas `.env.example`).
- **Render (Back-end):** `DATABASE_URL` (Session Pooler + `sslmode=require`), `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET`, `PEDAGOGICAL_NOTE_ENCRYPTION_KEY`, `CORS_ORIGINS`, `REFRESH_COOKIE_SECURE=true`, `REFRESH_COOKIE_SAMESITE=none`, `ENVIRONMENT=production`, `LOG_JSON=true`.
- **Vercel (Front-end):** `VITE_API_URL=https://nexa-backend-api-qtjm.onrender.com`.

---

## 3. Ciência de Dados: Origem, Qualidade, Armazenamento e Indicadores

### 3.1 Origem, Formato e Privacidade dos Dados (LGPD)
- **Origem:** registros sintéticos e anônimos gerados especificamente para o contexto acadêmico (`prisma/seed.ts`, `BancoNexa/sql/20_seed_estrutura_curricular_senai.sql`, `30_seed_frequencias_notas_parciais.sql` e `51_seed_credenciais_acesso_padrao.sql`), sem CPFs ou dados pessoais reais de estudantes.
- **Armazenamento:** PostgreSQL 16 normalizado em 3FN com **41 migrations SQL versionadas** (`prisma/migrations/`) e bootstrap consolidado com RLS em `BancoNexa/sql/52_supabase_full_bootstrap.sql`.

### 3.2 Validação e Tratamento de Dados Inconsistentes
- **Camada de API (Pydantic v2):** valida formato de e-mail institucional, complexidade mínima de senha, intervalos numéricos de notas (`0.0` a `10.0`) e compatibilidade estrita de perfil (`expected_role` → rejeita divergência com `HTTP 403 PROFILE_MISMATCH`).
- **Camada de Banco (PostgreSQL):**
  - `CHECK` constraints impedem e-mails fora do padrão minúsculo, senhas em texto puro (`chk_users_password_hash_not_plaintext`), notas fora da faixa `[0, 10]` e sessões expiradas (`expires_at > created_at`).
  - `UNIQUE` constraints bloqueiam duplicidade de e-mail, matrícula, presenças na mesma aula e avaliações repetidas.
  - Triggers PL/pgSQL normalizam e-mails, protegem períodos letivos fechados contra edição indevida e tornam `audit_logs` imutável (`BEFORE DELETE` bloqueado).

### 3.3 Indicadores Calculados (Fórmula, Fonte e Interpretação)

| Indicador | Fórmula Matemática | Fonte de Dados (SQL / API) | Interpretação e Ação |
|---|---|---|---|
| **1. Taxa de Frequência Acadêmica (F)** | `F = (Aulas com Presença ou Justificada ÷ Total de Aulas Ministradas) × 100` | `attendance_records`, `class_lessons` e view `vw_module_attendance_risk` | **≥ 75%:** situação regular. **< 75%:** dispara alerta regimental de risco de reprovação/evasão para intervenção docente imediata. |
| **2. Média de Desempenho Consolidada (M)** | `M = Σ(Nota_i × Peso_i) ÷ Σ(Peso_i)` | `student_grades`, `submission_evaluations`, view `vw_student_360_performance` e `/api/v1/dashboard/teacher/classes/{class_id}` | **≥ 7,0:** acima da meta institucional. **5,5 a 6,9:** faixa de atenção pedagógica. **< 5,5:** estado crítico com plano de recuperação. |
| **3. Índice de Discrepância (Autoavaliação vs. Docente) (Δ)** | `Δ = Nível Autoavaliado − Nível Avaliado pelo Docente` | `student_self_assessments`, `skill_evidences` e view `vw_self_eval_discrepancy` | **Δ ≥ +1,5:** risco de excesso de confiança (aluno acredita dominar prática sem evidência). **Δ ≤ −1,5:** baixa autoconfiança (requer reforço positivo). |

---

## 4. DevOps, Qualidade, Segurança e Observabilidade

### 4.1 Pipeline CI/CD Automatizado (`.github/workflows/ci.yml`)
Executado automaticamente a cada `push` e `pull_request` no GitHub Actions com 3 jobs paralelos:
1. **`backend-tests`:** Python 3.12, instalação de `backend/requirements.txt`, verificação de compilação (`compileall`) e execução da suíte `pytest` (`37` arquivos de teste em `backend/tests/`).
2. **`frontend-build-and-e2e`:** Node 20, `npm ci`, análise estática (`oxlint`), build de produção (`vite build`) e validação E2E (`node scripts/verify-e2e-flows.js` — `29/29` verificações).
3. **`security-and-deliverables`:** bloqueia arquivos `.env` sensíveis no Git, valida a existência e cabeçalho `%PDF-` de `docs/plano-projeto-integrador-ii.pdf` + fonte `.md`, e confere artefatos de nuvem (`render.yaml`, `docker-compose.yml`, `frontend/vercel.json`).

### 4.2 Segurança Aplicada
- **Autenticação:** Bcrypt (`rounds=12`) via `bcrypt` (Python) e `pgcrypto` (PostgreSQL), JWT `HS256` (Access Token de 15 min) + Refresh Token HttpOnly com rotação e hash SHA-256 salvo em `auth_sessions`.
- **Isolamento de Banco (Supabase):** Row Level Security (**RLS**) habilitado em todas as tabelas `public` com `REVOKE ALL` para `anon` e `authenticated`, garantindo que todo acesso passe pela camada RBAC do FastAPI.
- **CORS Estrito:** apenas origens autorizadas (`https://nexa-six-puce.vercel.app` e `http://localhost:5173`).

### 4.3 Observabilidade, Logs e Procedimento de Rollback / Recuperação
- **Logs e Diagnóstico:**
  - API emite logs estruturados em JSON via **Loguru** (`LOG_JSON=true`), acessíveis em tempo real no painel **Render → Logs**.
  - Endpoint `GET /health` monitora disponibilidade da instância; eventos críticos ficam gravados na tabela imutável `audit_logs` no Supabase.
- **Procedimento de Recuperação / Rollback:**
  - **Back-end (Render):** em caso de falha pós-deploy, acessar *Render → nexa-backend-api → Events/Deploys* e acionar **Rollback** para o último deploy `Live` (ou `git revert <commit>` + push).
  - **Front-end (Vercel):** acessar *Vercel → Deployments* e promover instantaneamente a versão anterior estável (**Instant Rollback**).
  - **Banco de Dados (Supabase):** restaurar snapshot pelo painel do Supabase ou via rotina documentada `pg_dump`/`pg_restore` em `scripts/db-backup.js` e `scripts/db-restore.js` (detalhada em `docs/banco/48-rotina-backup-restore-pg-dump.md`).

---

## 5. Critérios de Aceite, Testes Executados e Resultados

| Critério de Aceite (PI II) | Evidência / Teste Executado | Resultado |
|---|---|---|
| Aplicação web e API acessíveis em nuvem e conectadas ao banco | `GET https://nexa-backend-api-qtjm.onrender.com/health` (`200 OK`) + acesso em `https://nexa-six-puce.vercel.app` | **Aprovado** |
| Validação rigorosa de entrada e separação de perfis no banco real | Login Aluno (`200 OK`), Login Professor (`200 OK`), Aluno tentando entrar como Professor (`403 PROFILE_MISMATCH`), senha inválida (`401 UNAUTHORIZED`) | **Aprovado (5/5 API + 3/3 E2E)** |
| Comunicação cross-origin segura sem erros de navegador | Preflight `OPTIONS /api/v1/auth/login` (`200 OK`), `0` erros de CORS e `0` erros JS no console em produção | **Aprovado** |
| Validação de fluxos críticos do front-end | `node frontend/scripts/verify-e2e-flows.js` | **Aprovado (29/29)** |
| Pipeline CI/CD automatizado e versionamento sem segredos | `.github/workflows/ci.yml` + `git ls-files .env*` (somente `.env.example`) | **Implementado e versionado** |
| Documentação obrigatória em PDF + fonte editável + README | `docs/plano-projeto-integrador-ii.pdf`, `docs/plano-projeto-integrador-ii.md` e `README.md` | **Entregue** |

> **Transparência técnica (Limitação de ambiente local):** a estação Windows local não possui interpretador Python instalado; por isso, a suíte unitária `pytest` (`37` arquivos) é executada automaticamente no ambiente Linux do GitHub Actions (`backend-tests`), enquanto os endpoints de autenticação em produção foram validados ao vivo no Render + Supabase.

---

## 6. Roteiro Reproduzível de Demonstração (Banca Final)

1. **Verificação da API em Nuvem:** abrir `https://nexa-backend-api-qtjm.onrender.com/health` (`200 OK`) e `https://nexa-backend-api-qtjm.onrender.com/docs` (Swagger interativo).
2. **Teste de Segurança (Bloqueio entre Perfis):** acessar `https://nexa-six-puce.vercel.app`, selecionar **Professor**, informar `aluno@nexa.edu.br` / `Aluno@2026` e demonstrar o bloqueio real `HTTP 403` vindo do Render + Supabase.
3. **Acesso aos Dashboards:** entrar como **Aluno** (`aluno@nexa.edu.br` / `Aluno@2026` → `/aluno/painel`) e como **Professor** (`professor@nexa.edu.br` / `Professor@2026` → `/dashboard`).
4. **Demonstração de DevOps e Logs:** mostrar o workflow `.github/workflows/ci.yml` rodando no GitHub Actions após um commit, exibir os logs JSON em tempo real no Render e explicar o procedimento de rollback em 1 clique no Render/Vercel.

---

## 7. Retrospectiva e Melhorias Futuras

- **Principais aprendizados:** importância da normalização de URLs PostgreSQL (`psycopg` v3 + `sslmode=require` + Session Pooler IPv4 para compatibilidade Render ↔ Supabase), configuração de cookies `SameSite=none` em domínios distintos e automação de validação contínua via CI.
- **Próximos passos pós-entrega:**
  - Conectar os gráficos dos dashboards do front-end diretamente aos endpoints agregados de indicadores do Render (`/api/v1/dashboard/...`) alimentados pelo seed completo no Supabase.
  - Finalizar a migração visual da paleta roxa NEXA nos dashboards internos (Aluno e Professor).
  - Avaliar, como extensão futura, telemetria de bancadas de oficina via MQTT.
