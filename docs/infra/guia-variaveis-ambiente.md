# 🔐 Guia de Variáveis de Ambiente e Segurança (`.env.example`) — Sistema NEXA

> **ID do Card**: `DOC-012` | **Epic**: `EPIC-01: Autenticação, Perfis (RBAC) & Segurança`  
> **Sprint / Lote**: `Lote 3 (S3)` | **Prioridade**: `P0` | **Estimativa**: `1 SP`  
> **Rastreabilidade**: ⬅️ Anterior: [`DOC-011` — README Principal](../../README.md) | ➡️ Próximo: [`DOC-013` — Especificação API](../api/especificacao-api-openapi.md)  
> **Desbloqueia**: `DOC-018`  
> **Última Revisão**: Novembro/2026

---

## 📌 Sumário

1. [Visão Geral dos Arquivos `.env.example`](#1-visão-geral-dos-arquivos-envexample)
2. [Catálogo Completo de Variáveis de Ambiente](#2-catálogo-completo-de-variáveis-de-ambiente)
3. [Geração Segura de Segredos e Chaves Criptográficas](#3-geração-segura-de-segredos-e-chaves-criptográficas)
4. [Boas Práticas de Versionamento e Rotação de Credenciais](#4-boas-práticas-de-versionamento-e-rotação-de-credenciais)

---

## 1. Visão Geral dos Arquivos `.env.example`

O repositório NEXA organiza as variáveis de ambiente em dois templates complementares:
1. **[`/.env.example`](../../.env.example)** (raiz): orquestração Docker (`docker-compose.yml`), conexão PostgreSQL 16 (`POSTGRES_*`, `DATABASE_URL`), segredos compartilhados, `VITE_API_URL` do Front-end e automação do GitHub Projects (`GITHUB_TOKEN`).
2. **[`/backend/.env.example`](../../backend/.env.example)**: configurações consumidas diretamente pela classe `Settings` (`pydantic-settings`) em `backend/app/core/config.py`.

> [!CAUTION]
> **Nunca** comite arquivos `.env`, tokens `ghp_*` ou chaves reais no Git. Ambos `.env` e `backend/.env` estão protegidos no `.gitignore`.

---

## 2. Catálogo Completo de Variáveis de Ambiente

### 2.1. Banco de Dados & Docker (`.env.example` / `backend/.env.example`)

| Variável | Onde se aplica | Padrão de Desenvolvimento | Obrigatória em Produção? | Finalidade |
|---|---|---|:---:|---|
| `POSTGRES_CONTAINER_NAME` | Raiz / Docker | `nexa-postgres` | Opcional | Nome do container PostgreSQL 16 |
| `POSTGRES_HOST` | Raiz / Docker | `localhost` | **Sim** | Hostname do SGBD (em rede Docker interna usar nome do serviço) |
| `POSTGRES_PORT` | Raiz / Docker | `5432` | **Sim** | Porta TCP de escuta do PostgreSQL |
| `POSTGRES_USER` | Raiz / Docker | `nexa_admin` | **Sim** | Usuário administrador do banco |
| `POSTGRES_PASSWORD` | Raiz / Docker | `troque_esta_senha_local_segura` | **Sim** | Senha do banco (exigir senha forte aleatória em produção) |
| `POSTGRES_DB` | Raiz / Docker | `nexa_senai_db` | **Sim** | Nome da base de dados acadêmica |
| `POSTGRES_TZ` | Raiz / Docker | `America/Sao_Paulo` | **Sim** | Fuso horário padrão do container e sessões SQL |
| `DATABASE_URL` | Raiz e Back-end | `postgresql://...` (raiz) / `sqlite:///./nexa.db` (`backend/`) | **Sim** | String de conexão SQLAlchemy / Prisma (`postgresql://user:pass@host:5432/db`) |

### 2.2. Autenticação, Criptografia LGPD & Segurança (`backend/.env.example` + `.env.example`)

| Variável | Padrão de Desenvolvimento | Obrigatória em Produção? | Finalidade e Formato |
|---|---|:---:|---|
| `JWT_ACCESS_SECRET` | `gere_com_openssl_rand_hex_32_access` | **Sim** | Chave HMAC-SHA256 para assinar tokens JWT de acesso (`>= 32` bytes / hex 64 chars) |
| `JWT_REFRESH_SECRET` | `gere_com_openssl_rand_hex_32_refresh` | **Sim** | Chave independente para Refresh Tokens em `auth_sessions` (`>= 32` bytes) |
| `COOKIE_SECRET` | `gere_com_openssl_rand_hex_32_cookie` | **Sim** | Segredo para assinatura/integridade de cookies auxiliares |
| `PEDAGOGICAL_NOTES_AES_KEY` / `PEDAGOGICAL_NOTE_ENCRYPTION_KEY` | `nexa-dev-pedagogical-notes-encryption-secret-key-aes256-2026` | **Sim** | Segredo mestre usado pelo `PedagogicalNoteCipher` para derivar chaves `AES-256-GCM` + `Fernet` (`>= 16` chars; recomendado `>= 32` bytes aleatórios) |
| `JWT_ALGORITHM` | `HS256` | **Sim** | Algoritmo de assinatura JWT |
| `ACCESS_TOKEN_EXPIRE_MINUTES` | `15` | **Sim** | Tempo de expiração do Access Token (recomendado `<= 15`) |
| `REFRESH_TOKEN_EXPIRE_DAYS` | `7` | **Sim** | Validade máxima do Refresh Token em dias |
| `BCRYPT_ROUNDS` | `12` | **Sim** | Fator de custo do hash Bcrypt (`12` ou maior em produção) |
| `REFRESH_COOKIE_NAME` | `refresh_token` | **Sim** | Nome do cookie de atualização |
| `REFRESH_COOKIE_HTTPONLY` | `true` | **Sim** | Deve permanecer `true` para mitigar roubo via XSS |
| `REFRESH_COOKIE_SECURE` | `true` | **Sim** | Exige HTTPS em produção (`false` apenas se HTTP local estrito) |
| `REFRESH_COOKIE_SAMESITE` | `lax` | **Sim** | Política CSRF do cookie (`lax` ou `strict`) |
| `REFRESH_COOKIE_PATH` | `/` | **Sim** | Escopo de caminho do cookie |

### 2.3. Aplicação, CORS, Front-end e Automação GitHub

| Variável | Padrão de Desenvolvimento | Obrigatória em Produção? | Finalidade |
|---|---|:---:|---|
| `APP_NAME` / `APP_VERSION` | `NEXA Backend API` / `0.1.0` | Opcional | Identificação exibida no OpenAPI `/docs` |
| `ENVIRONMENT` / `DEBUG` | `development` / `true` | **Sim** | Em produção definir `ENVIRONMENT=production` e `DEBUG=false` |
| `HOST` / `PORT` | `127.0.0.1` / `8000` | **Sim** | Interface e porta do servidor Uvicorn ASGI (`0.0.0.0` em container) |
| `LOG_LEVEL` / `LOG_JSON` | `INFO` / `true` | Opcional | Nível e formato JSON estruturado do Loguru |
| `CORS_ORIGIN` / `CORS_ORIGINS` | `http://localhost:5173` / `["http://localhost:5173","http://127.0.0.1:5173"]` | **Sim** | Origens autorizadas no middleware CORS (restringir ao domínio oficial em produção) |
| `CORS_ALLOW_CREDENTIALS` | `true` | **Sim** | Necessário para envio de cookies `HttpOnly` entre Front-end e API |
| `VITE_API_URL` | `http://localhost:8000/api/v1` | **Sim** | URL base da API injetada no build do Front-end Vite |
| `GITHUB_TOKEN` | `coloque_seu_token_ghp_aqui` | Apenas scripts CI/admin | PAT ou token com escopos `repo, project` para `scripts/*.js` (nunca expor no Front-end) |
| `GITHUB_REPO_OWNER` / `GITHUB_REPO_NAME` | `AlmanDMD` / `NEXA` | Apenas scripts | Repositório alvo dos scripts de automação do GitHub Projects |

---

## 3. Geração Segura de Segredos e Chaves Criptográficas

Nunca reutilize os valores de exemplo do `.env.example` em homologação ou produção. Gere chaves exclusivas e independentes para cada variável sensível:

**Linux / macOS / Git Bash (OpenSSL):**
```bash
openssl rand -hex 32   # Para JWT_ACCESS_SECRET
openssl rand -hex 32   # Para JWT_REFRESH_SECRET
openssl rand -hex 32   # Para COOKIE_SECRET
openssl rand -base64 32 # Para PEDAGOGICAL_NOTE_ENCRYPTION_KEY / PEDAGOGICAL_NOTES_AES_KEY
```

**Windows PowerShell / Python (sem OpenSSL):**
```powershell
python -c "import secrets; print('JWT_ACCESS_SECRET=' + secrets.token_hex(32)); print('JWT_REFRESH_SECRET=' + secrets.token_hex(32)); print('COOKIE_SECRET=' + secrets.token_hex(32)); print('PEDAGOGICAL_NOTE_ENCRYPTION_KEY=' + secrets.token_urlsafe(32))"
```

---

## 4. Boas Práticas de Versionamento e Rotação de Credenciais

1. **Bloqueio no Git**: mantenha `.env`, `backend/.env`, `frontend/.env.local` e `backups/` sempre listados no `.gitignore`.
2. **Separação de Segredos**: `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET` e `PEDAGOGICAL_NOTE_ENCRYPTION_KEY` **devem ser valores distintos**.
3. **Procedimento em Caso de Exposição Acidental**:
   - **Tokens JWT (`JWT_ACCESS_SECRET` / `JWT_REFRESH_SECRET`)**: substitua imediatamente as chaves no ambiente, reinicie o serviço FastAPI e invalide sessões ativas em `auth_sessions` (`UPDATE auth_sessions SET is_revoked = TRUE`).
   - **Credencial do Banco (`POSTGRES_PASSWORD`)**: altere a senha no PostgreSQL (`ALTER USER ... WITH PASSWORD ...`), atualize `DATABASE_URL` e reinicie os containers.
   - **Chave AES de Notas Pedagógicas (`PEDAGOGICAL_NOTE_ENCRYPTION_KEY`)**: **não apague a chave antiga antes de re-cifrar**; execute rotina controlada lendo os registros existentes com a chave antiga (`decrypt`) e persistindo com a nova chave (`encrypt`) antes de descartar a anterior.
   - **`GITHUB_TOKEN`**: revogue imediatamente em *GitHub → Settings → Developer settings → Personal access tokens* e gere um novo token com menor privilégio.

---

*Documento elaborado pela Squad de Documentação — Projeto Integrador SENAI.*  
*Referência: DOC-012 | Epic: EPIC-01 | Sprint S3 | Issue #163*
