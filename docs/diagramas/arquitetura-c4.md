# 🏗️ Diagrama de Arquitetura em Camadas e Visão de Containers C4 — Sistema NEXA

> **ID do Card**: `DOC-007` | **Epic**: `EPIC-01: Autenticação, Perfis (RBAC) & Segurança`  
> **Sprint / Lote**: `Lote 2 (S2)` | **Prioridade**: `P0` | **Estimativa**: `3 SP`  
> **Rastreabilidade**: ⬅️ Anterior: [`DOC-006` — Diagrama de Atividades](./atividades.md) | ➡️ Próximo: [`DOC-008` — DER Oficial](../banco/der-oficial.md)  
> **Desbloqueia**: `DOC-011` (`README.md`), `DOC-018` (`ADRs e Deploy`)  
> **Última Revisão**: Novembro/2026

---

## 📌 Sumário

1. [Visão Geral da Arquitetura e Nota de Evolução Tecnológica](#1-visão-geral-da-arquitetura-e-nota-de-evolução-tecnológica)
2. [Nível 1 — Diagrama de Contexto de Sistema (C4 Context)](#2-nível-1--diagrama-de-contexto-de-sistema-c4-context)
3. [Nível 2 — Diagrama de Containers (C4 Container)](#3-nível-2--diagrama-de-containers-c4-container)
4. [Nível 3 — Diagrama de Componentes da API (C4 Component)](#4-nível-3--diagrama-de-componentes-da-api-c4-component)
5. [Protocolos, Portas e Fronteiras de Segurança JWT / LGPD](#5-protocolos-portas-e-fronteiras-de-segurança-jwt--lgpd)

---

## 1. Visão Geral da Arquitetura e Nota de Evolução Tecnológica

O **NEXA** adota a notação **C4 Model (Simon Brown)** combinada a uma **Arquitetura em Camadas Desacopladas** (*Decoupled Layered Architecture*), isolando interface de usuário, regras de negócio pedagógicas, criptografia e persistência relacional.

> [!NOTE]
> **Alinhamento entre Planejamento Inicial e Implementação Final**: O esboço preliminar da squad de documentação mencionava Node.js + Fastify para o Back-end. Durante a definição arquitetural da equipe (`00-visao-arquitetura.md` e `ADR-002`), optou-se por implementar o Back-end integralmente em **Python 3.12+ com FastAPI, Pydantic v2 e SQLAlchemy 2.0** (mantendo o Front-end em **React 19 + Vite + Tailwind CSS v4** e o banco em **PostgreSQL 16 Docker** com espelhamento de schema via `prisma/schema.prisma` + SQL nativo). Os diagramas abaixo refletem com precisão a arquitetura real em produção no repositório.

---

## 2. Nível 1 — Diagrama de Contexto de Sistema (C4 Context)

```mermaid
flowchart TB
    Estudante["👤 Estudante SENAI<br/>[Pessoa / STUDENT]<br/>Acompanha notas, faltas, autoavaliação<br/>e solicita ajuda confidencial"]
    Professor["👤 Professor / Instrutor<br/>[Pessoa / TEACHER]<br/>Registra chamada, rubricas práticas,<br/>alertas e notas pedagógicas"]
    Coordenador["👤 Coordenação Pedagógica<br/>[Pessoa / COORDINATOR]<br/>Gere turmas, conselhos de classe<br/>e exporta relatórios"]
    Admin["👤 Administrador de TI<br/>[Pessoa / ADMIN]<br/>Audita logs, backups e LGPD"]

    NEXA["🏛️ Sistema NEXA<br/>[Sistema de Software]<br/>Plataforma web de monitoramento acadêmico,<br/>competências práticas de oficina e diagnóstico<br/>explicável para o ensino técnico SENAI"]

    GitHub["⚙️ GitHub & Actions<br/>[Sistema Externo]<br/>Versionamento, CI e sincronização<br/>automática dos 5 GitHub Projects"]

    Estudante -->|"Consulta painel e envia autoavaliação<br/>[HTTPS]"| NEXA
    Professor -->|"Registra diário, oficina e pareceres<br/>[HTTPS]"| NEXA
    Coordenador -->|"Supervisiona turmas e relatórios<br/>[HTTPS]"| NEXA
    Admin -->|"Administra RBAC e auditoria<br/>[HTTPS]"| NEXA
    NEXA -.->|"Automação de backlog e governança<br/>[HTTPS / GraphQL API]"| GitHub
```

---

## 3. Nível 2 — Diagrama de Containers (C4 Container)

```mermaid
flowchart LR
    Usuario["👤 Usuários SENAI<br/>(Desktop, Tablet de Oficina, Mobile)"]

    subgraph DockerHost["Ambiente NEXA (Local / Produção Containerizada)"]
        direction LR
        SPA["🖥️ Front-end SPA<br/>[Container Web: React 19 + Vite + Tailwind v4]<br/>Porta dev: 5173 | Build estático: Nginx/CDN<br/>Wouter Router, Context API, Acessibilidade WCAG AA"]

        API["⚙️ Back-end API REST<br/>[Container Python 3.12+ / FastAPI + Uvicorn ASGI]<br/>Porta: 8000 | Swagger: /docs | Redoc: /redoc<br/>Pydantic v2, PyJWT, Bcrypt, Cryptography AES-256"]

        DB[("🗄️ Banco de Dados Relacional<br/>[Container Docker: PostgreSQL 16 Alpine]<br/>Porta: 5432 | Volume: nexa_postgres_data<br/>33 Tabelas 3FN, 18 Enums, 3 Views Analíticas, RLS")]
    end

    Usuario -->|"Navegador Web<br/>HTTPS / HTML5 / JS"| SPA
    SPA -->|"Chamadas REST JSON + Bearer JWT<br/>+ Cookie HttpOnly refresh_token<br/>HTTPS / HTTP :8000 (/api/v1/*)"| API
    API -->|"Queries SQLAlchemy 2.0 & Views 360°<br/>TCP 5432 (Pool com pool_pre_ping)"| DB
```

### Resumo Técnico dos Containers

| Container | Tecnologia Real no Repositório | Porta | Protocolo / Formato |
|---|---|---:|---|
| **Front-end SPA** | React `19.2.8`, Vite `8.3.0`, Tailwind CSS `v4.3.3`, Oxlint | `5173` (dev) / `443` (prod) | `HTTP/HTTPS` (`text/html`, ES Modules) |
| **Back-end API** | Python `3.12+`, FastAPI `>=0.115`, Uvicorn `>=0.32`, Pydantic v2, ORJSON | `8000` | `HTTP/HTTPS` (`REST / JSON`, OpenAPI 3.1) |
| **Banco de Dados** | PostgreSQL `16-alpine` (`docker-compose.yml`) + Prisma/SQL Nativo | `5432` | `TCP/IP` (Wire Protocol PostgreSQL; `sqlite://` apenas em testes locais) |

---

## 4. Nível 3 — Diagrama de Componentes da API (C4 Component)

Estrutura interna de `backend/app/` dividida estritamente em **4 camadas principais** + **núcleo transversal (`core/`)**:

```mermaid
flowchart TB
    SPA["🖥️ SPA React (frontend/)"]

    subgraph FastAPI["⚙️ Back-end FastAPI (backend/app/)"]
        direction TB
        MW["🔒 Middlewares & Core Security<br/>cors.py | security.py (JWT + Bcrypt + require_role)<br/>exception_handlers.py | class_period_guard.py | logging.py"]

        Routers["🚪 Camada de Rotas / Controllers (routers/)<br/>auth, courses, classes, subjects, learning_modules,<br/>competencies, enrollments, teacher_assignments,<br/>lessons, practical_tasks, assessments, dashboard,<br/>self_assessments, announcements, help_requests,<br/>pedagogical_notes, gamification, audit_logs, reports, health"]

        Schemas["📦 Contratos DTO (schemas/)<br/>Pydantic v2 + Validators + Enums<br/>(69 operações documentadas em OpenAPI)"]

        Services["🧠 Camada de Serviços / Regras de Negócio (services/)<br/>AuthService, RiskEngineService, DiagnosticService,<br/>PracticalTaskService, AcademicAssessmentService,<br/>GamificationService, AuditService, ReportService"]

        Cipher["🔐 Criptografia LGPD (core/encryption.py)<br/>PedagogicalNoteCipher<br/>(AES-256-GCM + Fernet)"]

        Repos["💾 Camada de Persistência (repositories/)<br/>20 Repositórios SQLAlchemy 2.0<br/>Consultas transacionais e Views 360°"]

        Models["🧱 Entidades ORM (models/)<br/>22 módulos mapeando 33 tabelas 3FN"]
    end

    PG[("🗄️ PostgreSQL 16 (:5432)")]

    SPA -->|"REST/JSON + Bearer + HttpOnly Cookie"| MW
    MW --> Routers
    Routers <-->|"Validação entrada/saída"| Schemas
    Routers --> Services
    Services --> Cipher
    Services --> Repos
    Repos --> Models
    Models -->|"SQLAlchemy Engine (TCP 5432)"| PG
```

---

## 5. Protocolos, Portas e Fronteiras de Segurança JWT / LGPD

### 5.1. Fluxo de Fronteira de Autenticação e Sessão
1. **Login (`POST /api/v1/auth/login`)**: Valida senha contra hash **Bcrypt (`rounds=12`)** em tempo constante (`hmac.compare_digest`). Emite `access_token` JWT HS256 (expiração **15 min**) no JSON e grava `refresh_token` (expiração **7 dias**) em cookie **`HttpOnly`**, `SameSite=lax` (configurável para `strict`), `Secure=true`, persistindo o hash da sessão em `auth_sessions`.
2. **Autorização nas Rotas Protegidas**:
   - Toda requisição autenticada trafega com `Authorization: Bearer <access_token>`.
   - Os guards `CurrentUserDep` e `require_role(...)` validam assinatura, expiração e papel RBAC (`ADMIN`, `COORDINATOR`, `TEACHER`, `STUDENT`) antes de invocar a camada de serviço.
   - Professores passam por verificação contextual adicional de alocação na turma (`teacher_assignments`), enquanto estudantes são isolados exclusivamente às próprias matrículas e registros.
3. **Proteção de Dados Sensíveis (LGPD)**:
   - Observações pedagógicas em `pedagogical_notes` atravessam o componente `PedagogicalNoteCipher` antes de chegar ao repositório, recebendo cifragem em dupla camada (**AES-256-GCM** com nonce aleatório de 96 bits encapsulado em token **Fernet**).
   - Tentativas não autorizadas de acesso (ex.: aluno consultando `pedagogical_notes`) retornam `403 Forbidden` e disparam registro imutável em `audit_logs`.

### 5.2. Matriz de Comunicação e Portas

| Origem | Destino | Porta / Canal | Criptografia / Autenticação |
|---|---|---:|---|
| Navegador do Usuário | Front-end (Vite/Nginx) | `5173` (dev) / `443` (prod) | TLS 1.2+ (HTTPS em produção) |
| Front-end SPA | API FastAPI (`/api/v1/*`) | `8000` (dev) / `443` (prod) | CORS restrito (`CORS_ORIGINS`), JWT Bearer + Cookie `HttpOnly` |
| API FastAPI | PostgreSQL 16 | `5432` (rede Docker `nexa_network`) | Credenciais `.env`, pool com `pool_pre_ping`, TLS opcional em produção |
| Scripts CLI (`npm run db:*`) | PostgreSQL 16 | `5432` / `docker exec` | Credenciais `.env`, dump comprimido + checksum `SHA-256` |

---

*Documento elaborado pela Squad de Documentação — Projeto Integrador SENAI.*  
*Referência: DOC-007 | Epic: EPIC-01 | Sprint S2 | Issue #68*
