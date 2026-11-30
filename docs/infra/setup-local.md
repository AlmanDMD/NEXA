# 🛠️ Manual de Instalação, Configuração Local e Docker — Sistema NEXA

> **ID do Card**: `DOC-010` | **Epic**: `EPIC-01: Autenticação, Perfis (RBAC) & Segurança`  
> **Sprint / Lote**: `Lote 2 (S2)` | **Prioridade**: `P0` | **Estimativa**: `2 SP`  
> **Rastreabilidade**: ⬅️ Anterior: [`DOC-009` — Dicionário de Dados](../banco/dicionario-dados.md) | ➡️ Próximo: [`DOC-011` — README Principal](../../README.md)  
> **Desbloqueia**: `DOC-011`, `DOC-012`, `DOC-018`  
> **Última Revisão**: Novembro/2026

---

## 📌 Sumário

1. [Pré-requisitos do Ambiente](#1-pré-requisitos-do-ambiente)
2. [Clonagem e Configuração das Variáveis de Ambiente](#2-clonagem-e-configuração-das-variáveis-de-ambiente)
3. [Subindo o Banco PostgreSQL 16 com Docker Compose](#3-subindo-o-banco-postgresql-16-com-docker-compose)
4. [Executando Migrations, Seeds e Validação do Banco](#4-executando-migrations-seeds-e-validação-do-banco)
5. [Executando o Back-end (Python / FastAPI)](#5-executando-o-back-end-python--fastapi)
6. [Executando o Front-end (React + Vite)](#6-executando-o-front-end-react--vite)
7. [Rastreabilidade Completa de Scripts (`package.json`)](#7-rastreabilidade-completa-de-scripts-packagejson)
8. [Resolução de Problemas Comuns (Troubleshooting)](#8-resolução-de-problemas-comuns-troubleshooting)

---

## 1. Pré-requisitos do Ambiente

Instale as ferramentas abaixo antes de iniciar:

| Ferramenta | Versão Mínima | Finalidade no NEXA |
|---|---|---|
| **Git** | `2.40+` | Controle de versão e clonagem do repositório |
| **Docker Desktop / Docker Engine** | `24+` (com `docker compose` v2) | Container `postgres:16-alpine` (`nexa-postgres`) |
| **Python** | `3.12+` (com `pip` e `venv`) | API Back-end FastAPI, Uvicorn e suíte Pytest |
| **Node.js & npm** | `20.0.0+` | Front-end React/Vite e scripts CLI de banco/E2E (`scripts/`) |

Verifique as versões instaladas:

```powershell
# Windows (PowerShell)
git --version
docker --version
docker compose version
python --version
node --version
npm --version
```

```bash
# Linux / macOS
git --version && docker --version && docker compose version && python3 --version && node --version && npm --version
```

---

## 2. Clonagem e Configuração das Variáveis de Ambiente

### 2.1. Clonar o repositório
```bash
git clone https://github.com/AlmanDMD/NEXA.git
cd NEXA
```

### 2.2. Criar os arquivos `.env`

O repositório possui dois templates de configuração:
- **Raiz (`./.env.example`)**: usado pelo `docker-compose.yml` e pelos scripts Node de banco (`scripts/db-*.js`).
- **Back-end (`./backend/.env.example`)**: usado diretamente pelo `pydantic-settings` em `backend/app/core/config.py`.

**Windows (PowerShell):**
```powershell
Copy-Item .env.example .env
Copy-Item backend\.env.example backend\.env
```

**Linux / macOS:**
```bash
cp .env.example .env
cp backend/.env.example backend/.env
```

> [!IMPORTANT]
> Para rodar o Back-end integrado ao **PostgreSQL 16 do Docker**, ajuste `DATABASE_URL` no arquivo `backend/.env` para apontar para o mesmo usuário, senha e banco definidos no `.env` da raiz (ex.: `postgresql://nexa_admin:troque_esta_senha_local_segura@localhost:5432/nexa_senai_db`), e configure chaves seguras conforme [`DOC-012` — Guia de Variáveis de Ambiente](./guia-variaveis-ambiente.md).  
> Para testes rápidos isolados sem Docker, o `backend/.env.example` utiliza `sqlite:///./nexa.db` por padrão.

---

## 3. Subindo o Banco PostgreSQL 16 com Docker Compose

Na **raiz do projeto (`NEXA/`)**:

```bash
docker compose up -d
```

Verifique se o container `nexa-postgres` subiu com status `healthy`:

```bash
docker compose ps
docker compose logs -f postgres
```

O `docker-compose.yml` cria automaticamente:
- Imagem: `postgres:16-alpine`
- Container: `nexa-postgres` (porta `5432`)
- Volume persistente: `nexa_postgres_data`
- Rede isolada: `nexa_network`
- Inicialização SQL automática via `./BancoNexa/docker/initdb`

---

## 4. Executando Migrations, Seeds e Validação do Banco

Na **raiz do projeto (`NEXA/`)**, execute os scripts definidos em `package.json`:

```powershell
# Windows PowerShell (ou bash/zsh no Linux/macOS usando npm run ...)
npm run db:generate
npm run db:migrate
npm run db:seed
npm run db:check
npm run db:verify
```

Para rodar a bateria completa de validação dos **50 cards de Banco de Dados** (`DB-001` a `DB-050`):

```bash
npm run db:validate
```

---

## 5. Executando o Back-end (Python / FastAPI)

Abra um terminal dentro da pasta **`backend/`**:

**Windows (PowerShell):**
```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

**Linux / macOS:**
```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

Após iniciar:
- **API Base**: `http://127.0.0.1:8000`
- **Health Check**: `http://127.0.0.1:8000/health`
- **Swagger UI**: `http://127.0.0.1:8000/docs`
- **ReDoc**: `http://127.0.0.1:8000/redoc`
- **Schema OpenAPI JSON**: `http://127.0.0.1:8000/openapi.json`

Para rodar a suíte de testes automatizados do Back-end:
```bash
pytest
```

---

## 6. Executando o Front-end (React + Vite)

Abra um segundo terminal dentro da pasta **`frontend/`**:

```bash
cd frontend
npm install
npm run dev
```

A interface SPA estará acessível em **`http://localhost:5173`**.

Outros comandos disponíveis em `frontend/`:
```bash
npm run build     # Gera bundle otimizado de produção em frontend/dist/
npm run lint      # Executa análise estática com Oxlint
npm run test:e2e  # Executa verificador dos 5 fluxos críticos E2E (FE-050)
```

---

## 7. Rastreabilidade Completa de Scripts (`package.json`)

### 7.1. Raiz (`./package.json`)

| Script | Comando Interno | Descrição |
|---|---|---|
| `npm run db:up` | `docker compose up -d` | Inicia o container PostgreSQL 16 em segundo plano |
| `npm run db:down` | `docker compose stop` | Para o container PostgreSQL preservando o volume |
| `npm run db:logs` | `docker compose logs -f postgres` | Acompanha os logs do banco em tempo real |
| `npm run db:generate` | `node scripts/db-generate.js` | Gera contratos de tipos e artefatos derivados |
| `npm run db:migrate` | `node scripts/db-migrate.js` | Aplica as 41 migrations SQL versionadas com hash SHA-256 |
| `npm run db:seed` | `node prisma/seed.ts` | Executa carga idempotente de dados curriculares SENAI |
| `npm run db:check` | `node prisma/check-connection.ts` | Verifica conectividade e sanidade das tabelas base |
| `npm run db:backup` | `node scripts/db-backup.js` | Gera backup comprimido + `.sha256` em `backups/` |
| `npm run db:restore` | `node scripts/db-restore.js` | Valida checksum e restaura dump em banco alvo |
| `npm run db:lgpd-anonymize` | `node scripts/db-lgpd-anonymize.js` | Executa rotina de anonimização irreversível LGPD |
| `npm run db:verify` | `node prisma/verify-schema-integrity.ts` | Valida integridade referencial, dicionário e RLS (`DB-050`) |
| `npm run db:validate` | `node scripts/validate-db-001.js && ...` | Executa validadores sequenciais `DB-001` a `DB-050` |

### 7.2. Front-end (`./frontend/package.json`)

| Script | Comando Interno | Descrição |
|---|---|---|
| `npm run dev` | `vite` | Servidor de desenvolvimento HMR na porta `5173` |
| `npm run build` | `vite build` | Empacotamento estático para produção |
| `npm run lint` | `oxlint` | Análise estática de código React/JS |
| `npm run preview` | `vite preview` | Pré-visualização local do build de produção |
| `npm run test` / `test:e2e` | `node scripts/verify-e2e-flows.js` | Validação dos 5 fluxos críticos E2E (`FE-050`) |

---

## 8. Resolução de Problemas Comuns (Troubleshooting)

| Sintoma / Erro | Causa Provável | Solução |
|---|---|---|
| **`port is already allocated (5432)`** | Já existe um PostgreSQL instalado localmente ocupando a porta `5432`. | Pare o serviço local do Postgres ou altere `POSTGRES_PORT=5433` no `.env` e na `DATABASE_URL`. |
| **`Defina POSTGRES_USER no arquivo .env`** | Arquivo `.env` não foi copiado na raiz do repositório. | Execute `Copy-Item .env.example .env` (PowerShell) ou `cp .env.example .env` (Linux/macOS). |
| **`No module named app`** ao rodar `uvicorn` | Comando `uvicorn app.main:app` foi executado na raiz em vez de `backend/`. | Entre em `cd backend` antes de rodar `uvicorn app.main:app --reload`. |
| **Erro de política de execução no PowerShell ao ativar `.venv`** | `ExecutionPolicy` restrita no Windows. | Execute `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` no PowerShell e tente novamente. |
| **Erro de CORS no navegador (`localhost:5173` → `127.0.0.1:8000`)** | Origem não listada em `CORS_ORIGINS` ou cookie bloqueado. | Confirme `CORS_ORIGINS=["http://localhost:5173","http://127.0.0.1:5173"]` em `backend/.env` e acesse Front e Back no mesmo hostname (`localhost` ou `127.0.0.1`). |
| **`npm run db:check` falha por conexão recusada** | Container Docker ainda inicializando ou parado. | Rode `docker compose ps` e aguarde o status `(healthy)` antes de rodar as migrations. |

---

*Documento elaborado pela Squad de Documentação — Projeto Integrador SENAI.*  
*Referência: DOC-010 | Epic: EPIC-01 | Sprint S2 | Issue #71*
