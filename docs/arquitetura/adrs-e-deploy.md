# 🏛️ Registro de Decisões de Arquitetura (ADRs) e Guia de Deploy — Sistema NEXA

> **ID do Card**: `DOC-018` | **Epic**: `EPIC-10: Relatórios, Governança de Dados & Qualidade`  
> **Sprint / Lote**: `Lote 5 (S5)` | **Prioridade**: `P1` | **Estimativa**: `2 SP`  
> **Rastreabilidade**: ⬅️ Anterior: [`DOC-017` — Segurança, LGPD e Backup](../governanca/seguranca-lgpd-backup.md) | ➡️ Próximo: [`DOC-019` — Roteiro Banca Final](../apresentacao/roteiro-banca-final.md)  
> **Desbloqueia**: `DOC-020`  
> **Última Revisão**: Novembro/2026

---

## 📌 Sumário

1. [Registro de Decisões de Arquitetura (ADRs)](#1-registro-de-decisões-de-arquitetura-adrs)
   - [ADR-001 — Front-end SPA com React 19, Vite e Tailwind CSS v4](#adr-001--front-end-spa-com-react-19-vite-e-tailwind-css-v4)
   - [ADR-002 — Back-end em Python 3.12+ / FastAPI / Pydantic v2 / SQLAlchemy 2.0 em Camadas](#adr-002--back-end-em-python-312--fastapi--pydantic-v2--sqlalchemy-20-em-camadas)
   - [ADR-003 — PostgreSQL 16 (3FN) + Views Analíticas + Dualidade Prisma/SQL Nativo](#adr-003--postgresql-16-3fn--views-analíticas--dualidade-prismasql-nativo)
   - [ADR-004 — Autenticação JWT + Refresh Token Rotation em Cookie HttpOnly + AES-256-GCM](#adr-004--autenticação-jwt--refresh-token-rotation-em-cookie-httponly--aes-256-gcm)
   - [ADR-005 — Motor Determinístico Explicável Baseado em Regras vs. IA Caixa-Preta](#adr-005--motor-determinístico-explicável-baseado-em-regras-vs-ia-caixa-preta)
2. [Guia de Deploy em Produção e Homologação](#2-guia-de-deploy-em-produção-e-homologação)
3. [Checklist de Segurança para Publicação (HTTPS, CORS e Segredos)](#3-checklist-de-segurança-para-publicação-https-cors-e-segredos)

---

## 1. Registro de Decisões de Arquitetura (ADRs)

### `ADR-001` — Front-end SPA com React 19, Vite e Tailwind CSS v4
- **Status**: Aceita e Implementada (`frontend/`)
- **Contexto**: A interface do NEXA precisa atender dois perfis distintos (Professor/Coordenador e Aluno) com navegação fluida em desktops, tablets de bancada e smartphones, carregamento rápido em redes locais escolares e conformidade com tokens visuais institucionais SENAI e acessibilidade WCAG 2.1 AA.
- **Decisão**: Adotar **React 19** empacotado com **Vite 8**, estilização via **Tailwind CSS v4** (`@tailwindcss/vite`), roteamento leve com Wouter (`frontend/src/lib/router.jsx`) e linting estático com **Oxlint**.
- **Consequências Positivas**:
  - Builds estáticos rápidos e leves (`vite build`), fáceis de servir via Nginx ou CDN sem servidor SSR complexo.
  - Design system consistente e responsividade mobile nativa para uso em oficina.
  - Componentização clara separando visões docente (`/dashboard`, `/oficina`, `/alunos/:id`) e discente (`/aluno/painel`, `/aluno/autoavaliacao`, `/aluno/ajuda`).
- **Limitações / Trade-offs**:
  - Por ser SPA *client-side*, depende de configuração correta de *history fallback* (`try_files $uri /index.html`) no servidor web de produção e de headers CORS alinhados com a API.

---

### `ADR-002` — Back-end em Python 3.12+ / FastAPI / Pydantic v2 / SQLAlchemy 2.0 em Camadas
- **Status**: Aceita e Implementada (`backend/`) — *evolução formal sobre rascunho inicial Node/Fastify*
- **Contexto**: Inicialmente considerou-se Node.js + Fastify + Zod (`04-documentacao.md` / rascunho de `DOC-007`). Contudo, a equipe necessitava de forte ecossistema para cálculos analíticos pedagógicos (`RiskEngineService`, `DiagnosticService`, exportação CSV), geração automática e nativa de contrato OpenAPI 3.1 sem código duplicado, e alta produtividade com tipagem estrita em Python.
- **Decisão**: Padronizar o Back-end em **Python 3.12+ + FastAPI + Uvicorn ASGI + Pydantic v2 + SQLAlchemy 2.0 + ORJSON**, estruturado em camadas rígidas: `routers → schemas → services → repositories → models`.
- **Consequências Positivas**:
  - Documentação interativa (`/docs` Swagger UI e `/redoc`) gerada automaticamente a partir das assinaturas e schemas Pydantic, garantindo paridade 1:1 com [`docs/api/openapi.json`](../api/openapi.json).
  - Isolamento de regras de negócio na camada `services/`, permitindo testes unitários puros para o Motor de Risco (`BE-032`) e Motor de Diagnóstico (`BE-037`).
  - Suíte robusta de **44 arquivos Pytest (316 funções de teste)**.
- **Limitações / Trade-offs**:
  - Mantém dois runtimes no monorepo (Python para API e Node.js 20+ para Front-end e scripts CLI `scripts/db-*.js`), exigindo disciplina na padronização do `.env` e documentação de setup (`DOC-010`).

---

### `ADR-003` — PostgreSQL 16 (3FN) + Views Analíticas + Dualidade Prisma/SQL Nativo
- **Status**: Aceita e Implementada (`BancoNexa/` + `prisma/`)
- **Contexto**: O domínio acadêmico SENAI possui alta densidade relacional (cursos, turmas, módulos, competências, rubricas, frequência por aula e auditoria LGPD), além de consultas agregadas pesadas nos dashboards 360°.
- **Decisão**: Utilizar **PostgreSQL 16** containerizado em Docker, normalizado até a **3ª Forma Normal (3FN)** com chaves `UUID v4`, **18 Enums nativos**, **41 migrations SQL versionadas**, **3 Views Analíticas** (`vw_student_360_performance`, `vw_module_attendance_risk`, `vw_self_eval_discrepancy`), **Row-Level Security (RLS)** em 4 tabelas sensíveis e espelhamento documental no `prisma/schema.prisma` (consumido por scripts de verificação de integridade e geração de dicionário).
- **Consequências Positivas**:
  - Integridade referencial defensiva (`ON DELETE RESTRICT`) e triggers de bloqueio de período fechado (`DB-029`) garantidos no próprio motor do banco.
  - Dashboards consultam views e índices B-Tree compostos otimizados (`DB-047`), mantendo queries abaixo de 50 ms.
- **Limitações / Trade-offs**:
  - Alterações de schema exigem sincronismo disciplinado entre os scripts SQL (`BancoNexa/migrations/`), `prisma/schema.prisma` e os modelos SQLAlchemy em `backend/app/models/`.

---

### `ADR-004` — Autenticação JWT + Refresh Token Rotation em Cookie HttpOnly + AES-256-GCM
- **Status**: Aceita e Implementada (`backend/app/core/security.py` + `encryption.py`)
- **Contexto**: O NEXA manipula dados acadêmicos de menores/jovens aprendizes e observações pedagógicas confidenciais sob tutela da LGPD, com acesso via navegadores em laboratórios compartilhados.
- **Decisão**: Adotar **JWT Access Token** de curta duração (**15 min**) no header `Authorization: Bearer`, combinado com **Refresh Token** de **7 dias** em cookie **`HttpOnly`** com rotação em `auth_sessions` e detecção de reuso, hash **Bcrypt (`rounds=12`)** e criptografia autenticada **`AES-256-GCM + Fernet`** (`PedagogicalNoteCipher`) para `pedagogical_notes`.
- **Consequências Positivas**:
  - Reduz janela de exposição em caso de vazamento de Access Token e impede leitura do Refresh Token por scripts maliciosos (XSS).
  - Protege observações pedagógicas mesmo contra acesso indevido a backups/dumps de banco.
- **Limitações / Trade-offs**:
  - Exige configuração cuidadosa de HTTPS (`Secure=true`), `SameSite` e origens confiáveis (`CORS_ORIGINS` + `CORS_ALLOW_CREDENTIALS=true`) entre Front-end e Back-end em produção.

---

### `ADR-005` — Motor Determinístico Explicável Baseado em Regras vs. IA Caixa-Preta
- **Status**: Aceita e Implementada (`RiskEngineService` + `DiagnosticService`)
- **Contexto**: Em ambientes educacionais, algoritmos opacos (modelos de *Machine Learning* caixa-preta) geram desconfiança docente, risco de viés algorítmico e dificuldade de justificativa em Conselhos de Classe e auditorias LGPD.
- **Decisão**: Implementar motores **100% determinísticos, baseados em regras auditáveis e limiares pedagógicos explícitos** (frequência `< 75%` / `< 78%`, `>= 2` / `>= 3` entregas atrasadas, nota `< passing_score`, gap de autoavaliação `>= 1.50` / `<= -1.50` e `<= 0.80`), sempre acompanhados de `explainable_reason`, `metric_snapshot`, `limitations_note` e disclaimers éticos obrigatórios.
- **Consequências Positivas**:
  - Cada alerta é imediatamente compreendido e contestável pelo professor e pelo aluno.
  - Zero dependência de GPU, APIs pagas de LLM ou grandes massas históricas prévias para funcionar desde o dia 1.
- **Limitações / Trade-offs**:
  - Limiares são estáticos/configuráveis e não capturam nuances qualitativas não estruturadas fora das métricas cadastradas (motivo pelo qual o diagnóstico sempre destaca que a decisão final é humana).

---

## 2. Guia de Deploy em Produção e Homologação

### 2.1. Arquitetura Recomendada de Publicação

```mermaid
flowchart LR
    User["🌐 Navegadores<br/>(HTTPS :443)"] --> Proxy["🛡️ Reverse Proxy<br/>(Nginx / Caddy com TLS)"]
    Proxy -->|"/ (arquivos estáticos)"| Dist["📦 Front-end Build<br/>(frontend/dist/)"]
    Proxy -->|"/api/* e /docs"| Uvicorn["⚙️ Back-end ASGI<br/>(Uvicorn/Gunicorn :8000)"]
    Uvicorn --> PG[("🗄️ PostgreSQL 16<br/>(Docker / Managed DB :5432)")]
```

### 2.2. Passo a Passo do Build e Deploy

#### 1) Banco de Dados PostgreSQL 16
1. Provisionar instância PostgreSQL 16 (via `docker compose up -d` com volume persistente `nexa_postgres_data` ou serviço gerenciado).
2. Configurar `POSTGRES_USER`, `POSTGRES_PASSWORD` forte e `POSTGRES_DB` no `.env`.
3. Aplicar migrations e verificar integridade:
   ```bash
   npm run db:migrate
   npm run db:verify
   ```
4. Ativar rotina agendada (cron / Task Scheduler) de `npm run db:backup` (ou `bash scripts/db-backup.sh`).

#### 2) Back-end FastAPI (`backend/`)
1. Definir variáveis de produção em `backend/.env` (ou *secrets* do orquestrador):
   - `ENVIRONMENT="production"` e `DEBUG=false`
   - `HOST="0.0.0.0"` e `PORT=8000`
   - `DATABASE_URL="postgresql://<user>:<pass>@<host>:5432/<db>"`
   - Chaves criptográficas exclusivas (`JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET`, `PEDAGOGICAL_NOTE_ENCRYPTION_KEY`) geradas conforme `DOC-012`.
2. Instalar dependências e iniciar com múltiplos workers ASGI:
   ```bash
   cd backend
   pip install -r requirements.txt
   uvicorn app.main:app --host 0.0.0.0 --port 8000 --workers 4 --proxy-headers
   ```
3. Validar health check em `GET /health` (HTTP `200`).

#### 3) Front-end React (`frontend/`)
1. Definir a URL pública da API no ambiente de build:
   ```bash
   VITE_API_URL="https://api.nexa.senai.exemplo.br/api/v1"
   ```
2. Gerar os arquivos estáticos otimizados:
   ```bash
   cd frontend
   npm ci
   npm run build
   ```
3. Publicar o diretório `frontend/dist/` no Nginx/Caddy/CDN com *fallback* de rotas SPA:
   ```nginx
   location / {
       root /var/www/nexa/dist;
       try_files $uri $uri/ /index.html;
   }

   location /api/ {
       proxy_pass http://127.0.0.1:8000;
       proxy_set_header Host $host;
       proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
       proxy_set_header X-Forwarded-Proto $scheme;
   }
   ```

---

## 3. Checklist de Segurança para Publicação (HTTPS, CORS e Segredos)

- [ ] **HTTPS / TLS Obrigatório**: Certificado TLS válido (Let's Encrypt / institucional) no proxy reverso; redirecionar `HTTP :80` → `HTTPS :443`.
- [ ] **Cookies Protegidos**: `REFRESH_COOKIE_HTTPONLY=true`, `REFRESH_COOKIE_SECURE=true` e `REFRESH_COOKIE_SAMESITE="strict"` (ou `"lax"` caso subdomínios distintos).
- [ ] **CORS Restrito**: `CORS_ORIGINS` contendo **apenas** o(s) domínio(s) oficial(is) do Front-end em HTTPS (nunca usar `"*"` com `CORS_ALLOW_CREDENTIALS=true`).
- [ ] **Segredos Únicos**: Todas as chaves JWT, senha do PostgreSQL e `PEDAGOGICAL_NOTE_ENCRYPTION_KEY` rotacionadas em relação ao `.env.example`.
- [ ] **Debug Desativado**: `DEBUG=false` e `ENVIRONMENT=production` no Back-end.
- [ ] **Porta 5432 Isolada**: PostgreSQL acessível apenas na rede interna Docker/VPC, nunca exposto diretamente à internet pública.
- [ ] **Backups Testados**: Pelo menos um ciclo `db:backup` → `db:restore` validado em ambiente de homologação.

---

*Documento elaborado pela Squad de Documentação — Projeto Integrador SENAI.*  
*Referência: DOC-018 | Epic: EPIC-10 | Sprint S5 | Issue #169*
