# Arquitetura NEXA — visão C4

> DOC-007 · Diagramas baseados na estrutura atual do repositório. O back-end implementado é **Python 3.12+ / FastAPI**, não Node.js/Fastify. O banco principal documentado é PostgreSQL 16; SQLAlchemy aparece na API e Prisma mantém schema/migrations do banco.

## Nível 1 — Contexto do sistema

~~~mermaid
flowchart LR
  Student[Estudante] --> NEXA[NEXA — Plataforma de acompanhamento acadêmico]
  Teacher[Professor] --> NEXA
  Coord[Coordenação] --> NEXA
  Admin[Administrador] --> NEXA
  NEXA --> DB[(PostgreSQL 16)]
~~~

A plataforma centraliza dados acadêmicos e oferece funcionalidades conforme o papel autenticado. Integrações externas não são presumidas neste diagrama.

## Nível 2 — Containers

~~~mermaid
flowchart TB
  U[Browser: estudantes, professores, coordenação] -->|HTTPS em produção / HTTP local| FE[SPA React 19 + Vite 8]
  FE -->|REST / JSON| API[API Python 3.12+ / FastAPI]
  API -->|SQL via SQLAlchemy| PG[(PostgreSQL 16)]
  Prisma[Prisma schema + migrations SQL] -.->|modelagem / migrações do banco| PG
  Docker[Docker Compose] -.->|orquestra container| PG
~~~

## Nível 3 — Componentes do back-end

~~~mermaid
flowchart TB
  Router[app/routers — rotas REST] --> Middleware[app/middlewares — CORS e controles HTTP]
  Router --> Schemas[app/schemas — contratos Pydantic]
  Router --> Services[app/services — regras de negócio]
  Services --> Repositories[app/repositories — consultas e persistência]
  Repositories --> Models[app/models — modelos SQLAlchemy]
  Models --> DB[(PostgreSQL / banco configurado)]
  Core[app/core — configuração, segurança, logging, OpenAPI] --> Router
  Core --> Services
~~~

## Protocolos e portas

| Comunicação | Protocolo | Porta / referência |
|---|---|---|
| Navegador → Vite (desenvolvimento) | HTTP | 5173 (padrão local do front-end) |
| Front-end → API | REST sobre HTTP/HTTPS, JSON | API local 8000 |
| API → PostgreSQL | TCP / protocolo PostgreSQL | 5432 |
| Swagger UI | HTTP/HTTPS | /docs |
| OpenAPI JSON | HTTP/HTTPS | /openapi.json |

As portas devem ser confirmadas na configuração do ambiente antes de um deploy. Em produção, todo tráfego externo deve usar HTTPS; a porta 5432 não deve ser exposta publicamente.

## Limites de segurança

- O front-end não é uma fronteira confiável: autorização deve ser aplicada no back-end.
- O access token JWT identifica a sessão; o refresh token é tratado por cookie HttpOnly e fluxo de rotação/revogação.
- RBAC utiliza os papéis ADMIN, COORDINATOR, TEACHER e STUDENT.
- O professor deve acessar somente turmas atribuídas; o estudante deve acessar apenas os próprios dados.
- Segredos e credenciais não devem ser incorporados ao bundle do Vite nem armazenados no Git.
- Consultas SQL devem utilizar parâmetros/ORM e validar o escopo de acesso.

## Observação sobre a stack

As issues DOC-007/DOC-018 citam Fastify/Node em trechos de texto antigos. O código atual em backend/app/main.py, backend/requirements.txt e o README do back-end confirmam FastAPI/Python. Este documento prioriza o estado atual do código.
