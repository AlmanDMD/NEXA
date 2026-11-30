# NEXA — Sistema de Monitoramento Acadêmico

![React](https://img.shields.io/badge/React-19-61DAFB?logo=react&logoColor=black)
![Python](https://img.shields.io/badge/Python-3.12%2B-3776AB?logo=python&logoColor=white)
![FastAPI](https://img.shields.io/badge/API-FastAPI-009688?logo=fastapi&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/Database-PostgreSQL%2016-4169E1?logo=postgresql&logoColor=white)

O **NEXA** é um sistema de monitoramento e acompanhamento acadêmico voltado à gestão pedagógica da educação profissional. A plataforma centraliza informações de estudantes, turmas, disciplinas, frequência, avaliações e atividades práticas, oferecendo recursos de acompanhamento para estudantes, professores e coordenação.

## Finalidade

O sistema apoia o acompanhamento contínuo do desenvolvimento acadêmico e de competências práticas, facilitando a identificação de dificuldades, a consulta de indicadores e a comunicação entre os participantes do processo educacional.

## Principais módulos

| Módulo | Responsabilidade |
|---|---|
| Gestão acadêmica | Organização de cursos, turmas, disciplinas, módulos, competências e matrículas. |
| Diário eletrônico | Registro de aulas, frequência e avaliações. |
| Atividades práticas | Cadastro de tarefas, critérios, entregas e avaliações por rubrica. |
| Acompanhamento acadêmico | Indicadores de desempenho, frequência, alertas e diagnósticos explicáveis. |
| Portal do estudante | Consulta de desempenho, atividades, autoavaliação e conquistas. |
| Comunicação | Avisos, solicitações de apoio e observações pedagógicas com acesso restrito. |
| Governança | Autenticação, controle de acesso, auditoria, privacidade e gestão de dados. |

## Arquitetura

O NEXA está organizado em três camadas principais:

~~~mermaid
flowchart TD
    U[Usuários] --> FE[Front-end React]
    FE -->|REST / JSON| API[API FastAPI]
    API --> CORE[Serviços e regras de negócio]
    CORE --> ORM[SQLAlchemy]
    ORM --> DB[(PostgreSQL 16)]
~~~

| Camada | Tecnologias e responsabilidades |
|---|---|
| Front-end | React 19, JavaScript, Vite 8 e Tailwind CSS 4. Interface e navegação dos perfis de usuário. |
| Back-end | Python 3.12+, FastAPI, Pydantic 2 e SQLAlchemy 2. API, validação, autenticação e regras de negócio. |
| Banco de dados | PostgreSQL 16, SQL, migrations versionadas e schema Prisma. Persistência e integridade dos dados. |

## Início rápido

Pré-requisitos: Git, Node.js 20+, Python 3.12+ e Docker.

1. Clone o repositório e entre na pasta:
   ```bash
   git clone https://github.com/AlmanDMD/NEXA.git
   cd NEXA
   ```
2. Copie os exemplos de ambiente:
   ```bash
   cp .env.example .env
   cp backend/.env.example backend/.env
   cp frontend/.env.example frontend/.env
   ```
   No Windows PowerShell, use `Copy-Item` no lugar de `cp`.
3. Suba o PostgreSQL e prepare o schema:
   ```bash
   npm run db:up
   npm run db:generate
   npm run db:migrate
   npm run db:seed
   npm run db:check
   ```
4. Em um terminal, inicie a API:
   ```bash
   cd backend
   python -m venv .venv
   # Ative o ambiente virtual e instale as dependências
   pip install -r requirements.txt
   uvicorn app.main:app --reload
   ```
5. Em outro terminal, inicie a interface:
   ```bash
   cd frontend
   npm install
   npm run dev
   ```

A API disponibiliza Swagger em `/docs` e ReDoc em `/redoc`. Para comandos completos, solução de problemas e validações, consulte o [guia de instalação](./docs/infra/setup-local.md). Não utilize valores de exemplo em produção.

## Estrutura do repositório

~~~text
NEXA/
├── backend/       # API, modelos, serviços, rotas e testes
├── frontend/      # Interface web e componentes React
├── BancoNexa/     # Documentação, SQL e migrations do banco
├── prisma/        # Schema Prisma e migrations
├── scripts/       # Scripts de validação e manutenção
├── docs/          # Documentação funcional e técnica
├── .env.example   # Referência de variáveis de ambiente
└── README.md
~~~

## Documentação por componente

- [Back-end](./backend/README.md)
- [Front-end](./frontend/README.md)
- [Banco de Dados](./BancoNexa/README.md)
- [Visão do produto](./docs/academico/visao-produto.md)
- [Documentação da API](./docs/api/especificacao-api-openapi.md) · [OpenAPI JSON](./docs/api/openapi.json)
- [Guia de instalação local](./docs/infra/setup-local.md)
- [Variáveis de ambiente](./docs/infra/guia-variaveis-ambiente.md)
- [Manual do professor](./docs/manuais/manual-professor.md)
- [Manual do aluno](./docs/manuais/manual-aluno.md)
- [Plano de testes e qualidade](./docs/qualidade/plano-e-relatorio-testes.md)
- [Segurança, LGPD e backup](./docs/governanca/seguranca-lgpd-backup.md)
- [ADRs e deploy](./docs/arquitetura/adrs-e-deploy.md)
- [Roteiro da banca](./docs/apresentacao/roteiro-banca-final.md)
- [Relatório final](./docs/academico/relatorio-final-nexa.md)
- [Documentação do banco](./docs/banco/)

## Gestão do desenvolvimento

O acompanhamento do trabalho está organizado em cinco GitHub Projects: quatro quadros setoriais e um quadro consolidado.

| Projeto | Escopo |
|---|---|
| NEXA – Frontend | Interface e experiência do usuário. |
| NEXA – Backend | API, autenticação e regras de negócio. |
| NEXA – Banco de Dados | Modelagem, persistência e integridade. |
| NEXA – Documentação | Documentação funcional e técnica. |
| NEXA – Geral | Visão consolidada das áreas do projeto. |

**Acessar os quadros:**

- [GitHub Project #18](https://github.com/orgs/AlmanDMD/projects/18)
- [GitHub Project #19](https://github.com/orgs/AlmanDMD/projects/19)
- [GitHub Project #15](https://github.com/orgs/AlmanDMD/projects/15)
- [GitHub Project #16](https://github.com/orgs/AlmanDMD/projects/16)
- [GitHub Project #17](https://github.com/orgs/AlmanDMD/projects/17)

### Fluxo de branches

~~~text
main
└── develop
    ├── feature/*
    └── bugfix/*
~~~

- **main:** versão estável do projeto.
- **develop:** integração das alterações em desenvolvimento.
- **feature/***: implementação de funcionalidades.
- **bugfix/***: correção de defeitos.

### Convenção de commits

As mensagens seguem o padrão Conventional Commits:

~~~text
tipo(escopo): descrição objetiva
~~~

Tipos utilizados incluem `feat`, `fix`, `docs`, `refactor`, `test` e `chore`.

## Configuração e segurança

As variáveis de ambiente são separadas por camada. Os arquivos de referência são `.env.example` na raiz, `backend/.env.example` para a API e `frontend/.env.example` para o Vite. Consulte o [guia completo](./docs/infra/guia-variaveis-ambiente.md).

| Variável | Camada | Finalidade |
|---|---|---|
| `DATABASE_URL` | Banco / Back-end | Endereço de conexão com o banco de dados. |
| `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`, `POSTGRES_PORT` | Banco | Parâmetros da instância PostgreSQL. |
| `JWT_ACCESS_SECRET` | Back-end | Assinatura dos tokens de acesso. |
| `JWT_REFRESH_SECRET` | Back-end | Assinatura dos tokens de renovação. |
| `COOKIE_SECRET` | Raiz / automação | Exemplo legado; não é consumido pela classe Settings atual da API. |
| `CORS_ORIGIN` / `CORS_ORIGINS` | Back-end | Origens autorizadas para comunicação com a API. |
| `VITE_API_URL` | Front-end | URL base da API consumida pela interface. |
| `GITHUB_TOKEN` | Automação | Autorização de operações automatizadas no GitHub. |

Segredos devem ser exclusivos por ambiente, mantidos fora do controle de versão e rotacionados quando houver suspeita ou confirmação de exposição. Valores de exemplo não devem ser utilizados em produção. Variáveis com prefixo `VITE_` são incorporadas ao bundle público e não devem conter credenciais privadas.
