# 🏛️ NEXA — Sistema Inteligente de Monitoramento do Desempenho Acadêmico

> **Plataforma de Governança Pedagógica, Acompanhamento de Competências Práticas de Oficina e Diagnóstico Precoce para a Formação Profissional SENAI.**

---

[![GitHub Repo](https://img.shields.io/badge/Repositório-AlmanDMD%2FNEXA-181717?style=for-the-badge&logo=github)](https://github.com/AlmanDMD/NEXA)
[![FastAPI](https://img.shields.io/badge/FastAPI-005571?style=for-the-badge&logo=fastapi)](https://fastapi.tiangolo.com/)
[![Python](https://img.shields.io/badge/Python-3.12%2B-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://www.python.org/)
[![React](https://img.shields.io/badge/React-19-20232A?style=for-the-badge&logo=react&logoColor=61DAFB)](https://react.dev/)
[![Tailwind CSS](https://img.shields.io/badge/Tailwind_CSS-v4-38B2AC?style=for-the-badge&logo=tailwind-css&logoColor=white)](https://tailwindcss.com/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-316192?style=for-the-badge&logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![Docker](https://img.shields.io/badge/Docker-Enabled-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![LGPD](https://img.shields.io/badge/Compliance-LGPD%20%7C%20AES--256-green?style=for-the-badge&logo=shield)](docs/governanca/seguranca-lgpd-backup.md)

---

## 📌 Sumário
1. [Sobre o Projeto e Tema](#-sobre-o-projeto-e-tema)
2. [Diferenciais e Funcionalidades Principais](#-diferenciais-e-funcionalidades-principais)
3. [Stack Tecnológica](#️-stack-tecnológica)
4. [Arquitetura e Portal de Documentação (`DOC-001` a `DOC-020`)](#-arquitetura-e-portal-de-documentação-doc-001-a-doc-020)
5. [Estrutura do Repositório](#-estrutura-do-repositório)
6. [Governança Ágil e os 5 GitHub Projects](#-governança-ágil-e-os-5-github-projects)
7. [Como Executar o Projeto Localmente (Quick Start)](#-como-executar-o-projeto-localmente-quick-start)
8. [Padronização de Código e Fluxo GitFlow](#-padronização-de-código-e-fluxo-gitflow)
9. [Equipe e Informações do Projeto](#-equipe-e-informações-do-projeto)

---

## 📖 Sobre o Projeto e Tema

O **NEXA** (Nexo Educacional de Acompanhamento Acadêmico) é uma plataforma web desenvolvida para modernizar o monitoramento formativo em cursos técnicos do **SENAI** (Serviço Nacional de Aprendizagem Industrial).

Diferente de sistemas acadêmicos tradicionais baseados apenas em médias bimestrais estáticas, o NEXA integra:
- **Professores / Instrutores**: chamada rápida em 1 clique, avaliação prática por rubricas industriais (tolerâncias dimensionais, acabamento e normas NR-10/NR-12), alertas precoces explicáveis e Ficha 360° do aluno.
- **Estudantes**: Portal de Autonomia com acompanhamento de notas, termômetro regimental de 75% de frequência, pendências práticas, autoavaliação reflexiva, conquistas transparentes e canal confidencial de apoio.
- **Coordenação Pedagógica e TI**: indicadores consolidados para Conselhos de Classe, exportação CSV/JSON, trilha imutável de auditoria (`audit_logs`) e rotinas de conformidade LGPD.

---

## ✨ Diferenciais e Funcionalidades Principais

```mermaid
mindmap
  root((NEXA SENAI))
    Gestao Academica
      Cursos e Turmas
      Matriculas com Limite de Vagas
      Modulos Praticos e Competencias
    Diario de Oficina
      Chamada Rapida em 1 Clique
      Avaliacao por Rubricas Industriais
      Bloqueio de Periodo Fechado
    Inteligencia Pedagogica
      Alertas Precoces Nao-Rotuladores
      Dashboard 360 do Professor
      Diagnostico Autoavaliacao vs Docente
    Engajamento Seguro
      Portal de Autonomia do Aluno
      Canal Confidencial de Apoio
      Notas Pedagogicas AES-256-GCM
      Gamificacao Transparente Sem Ranking
```

---

## 🛠️ Stack Tecnológica

| Camada | Tecnologias Implementadas no Repositório |
|---|---|
| **Front-end (`frontend/`)** | React `19.2`, Vite `8.3`, Tailwind CSS `v4`, Wouter Router, Oxlint, suíte E2E Playwright (`FE-050`) |
| **Back-end (`backend/`)** | Python `3.12+`, FastAPI, Uvicorn ASGI, Pydantic v2, SQLAlchemy `2.0`, ORJSON, PyJWT, Bcrypt, Cryptography (`AES-256-GCM + Fernet`), Loguru, Pytest (`44` arquivos / `316` testes) |
| **Banco de Dados (`BancoNexa/` & `prisma/`)** | PostgreSQL `16-alpine` (Docker), `33` tabelas em 3FN, `18` enums nativos, `3` views analíticas (`vw_student_360_performance`, `vw_module_attendance_risk`, `vw_self_eval_discrepancy`), `41` migrations SQL, RLS em `4` tabelas |
| **Automação & Governança** | Docker Compose, GitHub Actions (`project-auto-sync.yml`), GitHub Projects v2 (`5` quadros integrados) |

---

## 📚 Arquitetura e Portal de Documentação (`DOC-001` a `DOC-020`)

Toda a engenharia de software, arquitetura, banco de dados, manuais e governança do projeto está organizada na pasta [`docs/`](./docs):

| Card | Entregável | Documento |
|---|---|---|
| `DOC-001` | Visão do Produto e Justificativa de Negócio | [`docs/academico/visao-produto.md`](./docs/academico/visao-produto.md) |
| `DOC-002` | Especificação de Requisitos Funcionais (RF) e Não-Funcionais (RNF) | [`docs/academico/requisitos.md`](./docs/academico/requisitos.md) |
| `DOC-003` | Personas, Matriz de Perfis RBAC e Jornadas de Uso | [`docs/design/personas-jornadas.md`](./docs/design/personas-jornadas.md) |
| `DOC-004` | Histórias de Usuário Globais e Critérios Gherkin | [`docs/academico/historias-usuario.md`](./docs/academico/historias-usuario.md) |
| `DOC-005` | Diagrama de Casos de Uso Formal em Mermaid | [`Diagrama_caso_de_uso/diagrama-caso-de-uso.md`](./Diagrama_caso_de_uso/diagrama-caso-de-uso.md) |
| `DOC-006` | Diagrama de Atividades dos Fluxos Críticos (Chamada e Avaliação) | [`docs/diagramas/atividades.md`](./docs/diagramas/atividades.md) |
| `DOC-007` | Arquitetura em Camadas e Modelo C4 | [`docs/diagramas/arquitetura-c4.md`](./docs/diagramas/arquitetura-c4.md) |
| `DOC-008` | Diagrama Entidade-Relacionamento (DER) Oficial | [`docs/banco/der-oficial.md`](./docs/banco/der-oficial.md) |
| `DOC-009` | Dicionário de Dados Completo (33 Tabelas / 300 Colunas) | [`docs/banco/dicionario-dados.md`](./docs/banco/dicionario-dados.md) |
| `DOC-010` | Manual de Instalação, Configuração Local e Docker | [`docs/infra/setup-local.md`](./docs/infra/setup-local.md) |
| `DOC-011` | README.md Principal do Repositório | [`README.md`](./README.md) |
| `DOC-012` | Guia de Variáveis de Ambiente e Segurança (`.env.example`) | [`docs/infra/guia-variaveis-ambiente.md`](./docs/infra/guia-variaveis-ambiente.md) |
| `DOC-013` | Especificação Completa da API REST (OpenAPI / Swagger + RBAC) | [`docs/api/especificacao-api-openapi.md`](./docs/api/especificacao-api-openapi.md) · [`openapi.json`](./docs/api/openapi.json) |
| `DOC-014` | Manual de Usabilidade do Professor e Diário Eletrônico | [`docs/manuais/manual-professor.md`](./docs/manuais/manual-professor.md) |
| `DOC-015` | Manual de Usabilidade do Aluno (Portal e Autoavaliação) | [`docs/manuais/manual-aluno.md`](./docs/manuais/manual-aluno.md) |
| `DOC-016` | Plano Estratégico de Testes e Relatório de Qualidade | [`docs/qualidade/plano-e-relatorio-testes.md`](./docs/qualidade/plano-e-relatorio-testes.md) |
| `DOC-017` | Relatório de Conformidade LGPD, Segurança e Plano de Backup | [`docs/governanca/seguranca-lgpd-backup.md`](./docs/governanca/seguranca-lgpd-backup.md) |
| `DOC-018` | Registro de Decisões de Arquitetura (ADRs) e Guia de Deploy | [`docs/arquitetura/adrs-e-deploy.md`](./docs/arquitetura/adrs-e-deploy.md) |
| `DOC-019` | Roteiro de Demonstração, Slides e Pitch da Banca Final | [`docs/apresentacao/roteiro-banca-final.md`](./docs/apresentacao/roteiro-banca-final.md) |
| `DOC-020` | Relatório Final Consolidado do Projeto (170/170 Cards) | [`docs/academico/relatorio-final-nexa.md`](./docs/academico/relatorio-final-nexa.md) |

---

## 📂 Estrutura do Repositório

```plaintext
NEXA/
├── .github/workflows/project-auto-sync.yml  # Sincronização automática com GitHub Projects v2
├── BancoNexa/                               # DDL SQL nativo, migrations, docker/initdb e data-dictionary.json
├── Diagrama_caso_de_uso/                    # Diagrama de Casos de Uso formal (DOC-005)
├── backend/                                 # API Python 3.12+ / FastAPI (routers, schemas, services, repositories, models, tests)
├── docs/                                    # Portal completo de documentação (academico, api, apresentacao, arquitetura, backlog, banco, design, diagramas, governanca, infra, manuais, qualidade)
├── frontend/                                # SPA React 19 + Vite + Tailwind v4 + Playwright E2E
├── prisma/                                  # Schema Prisma espelhado, migrations, seed e verify-schema-integrity.ts
├── scripts/                                 # Automação de banco (backup/restore/LGPD), validadores DB-001..050 e gestão de issues
├── .env.example                             # Variáveis de ambiente raiz (Docker / Postgres / Scripts)
├── docker-compose.yml                       # PostgreSQL 16 Alpine com healthcheck
├── NEXA_Apresentacao.pptx                   # Slides oficiais da banca final
├── Roteiro_Apresentacao_NEXA.md             # Falas integradas ao Speaker Notes
└── README.md                                # Guia principal do projeto
```

---

## 📊 Governança Ágil e os 5 GitHub Projects

O backlog totaliza **170 cards encadeados** (`50 DB + 50 BE + 50 FE + 20 DOC`) distribuídos em **10 Épicos** e **5 Sprints/Lotes**, acompanhados na organização **AlmanDMD** em 5 quadros nativos (detalhes em [`docs/infra/guia-github-projects.md`](./docs/infra/guia-github-projects.md)):

| Projeto | Escopo | Link Direto |
|---|---|---|
| **NEXA – Geral** | Visão executiva consolidada (170 cards por Squad) | [github.com/orgs/AlmanDMD/projects/19](https://github.com/orgs/AlmanDMD/projects/19) |
| **NEXA – Frontend** | Squad de Interface React (`FE-001` a `FE-050`) | [github.com/orgs/AlmanDMD/projects/15](https://github.com/orgs/AlmanDMD/projects/15) |
| **NEXA – Backend** | Squad de API Python/FastAPI (`BE-001` a `BE-050`) | [github.com/orgs/AlmanDMD/projects/16](https://github.com/orgs/AlmanDMD/projects/16) |
| **NEXA – Banco de Dados** | Squad PostgreSQL/Prisma (`DB-001` a `DB-050`) | [github.com/orgs/AlmanDMD/projects/17](https://github.com/orgs/AlmanDMD/projects/17) |
| **NEXA – Documentação** | Squad de Documentação & Qualidade (`DOC-001` a `DOC-020`) | [github.com/orgs/AlmanDMD/projects/18](https://github.com/orgs/AlmanDMD/projects/18) |

---

## 🚀 Como Executar o Projeto Localmente (Quick Start)

> Para o passo a passo completo, validação e troubleshooting, consulte [`docs/infra/setup-local.md`](./docs/infra/setup-local.md).

```bash
# 1. Clonar e copiar variáveis de ambiente
git clone https://github.com/AlmanDMD/NEXA.git
cd NEXA
cp .env.example .env
cp backend/.env.example backend/.env   # No PowerShell: Copy-Item

# 2. Subir PostgreSQL 16 (Docker) e executar migrations/verificações
docker compose up -d
npm run db:migrate
npm run db:verify

# 3. Subir Back-end FastAPI (em backend/)
cd backend
python -m venv .venv
source .venv/bin/activate              # No PowerShell: .\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
# Swagger UI: http://127.0.0.1:8000/docs | ReDoc: http://127.0.0.1:8000/redoc

# 4. Subir Front-end React (em outro terminal, em frontend/)
cd frontend
npm install
npm run dev
# Interface: http://localhost:5173
```

---

## 🌿 Padronização de Código e Fluxo GitFlow

```plaintext
main (produção / entregas homologadas)
 └── develop (integração contínua das squads)
      ├── feature/FE-xxx-nome-da-funcionalidade
      ├── feature/BE-xxx-nome-da-funcionalidade
      ├── feature/DB-xxx-modelagem-tabela
      ├── docs/DOC-xxx-nome-do-entregavel
      └── bugfix/correcao-ponto-critico
```

### Convenção de Commits (Conventional Commits)
- `feat(escopo): descrição` — nova funcionalidade ou endpoint
- `fix(escopo): descrição` — correção de bug
- `docs(escopo): descrição` — documentação (`README.md`, `docs/`)
- `test(escopo): descrição` — testes unitários, integração ou E2E
- `refactor(escopo): descrição` — refatoração sem alteração externa
- `chore(escopo): descrição` — scripts, build e dependências

---

## 👥 Equipe e Informações do Projeto

- **Instituição**: **SENAI Gaspar Ricardo Junior** — Tecnologia em Análise e Desenvolvimento de Sistemas (2026)
- **Integrantes**: Ahslam Mendes · Letícia Vieira · Matheus Boff · Nicolas Pureza
- **Organização**: [AlmanDMD](https://github.com/AlmanDMD)
- **Finalidade**: Projeto Integrador / Conclusão de Semestre — Uso Acadêmico e Institucional SENAI.
