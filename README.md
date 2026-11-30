# NEXA — Sistema de Acompanhamento Acadêmico SENAI

O **NEXA** é uma plataforma de apoio à gestão pedagógica e ao acompanhamento do desempenho de estudantes de cursos técnicos. Reúne informações acadêmicas e práticas para apoiar alunos, professores e coordenação na identificação de dificuldades e no acompanhamento da evolução formativa.

Projeto acadêmico desenvolvido no contexto do curso de Análise e Desenvolvimento de Sistemas — SENAI.

## Objetivos

- Centralizar informações de cursos, turmas, disciplinas e estudantes.
- Apoiar o registro de aulas, frequência, avaliações e atividades práticas.
- Oferecer ao estudante uma visão de seu desempenho, notas e pendências.
- Apoiar professores e coordenação com indicadores e alertas acadêmicos.
- Facilitar a comunicação entre estudantes e equipe pedagógica.
- Organizar os dados com atenção à segurança e à privacidade.

## Módulos do sistema

| Módulo | Descrição |
|---|---|
| Gestão acadêmica | Cursos, turmas, disciplinas, módulos e matrículas. |
| Diário de classe | Registro de aulas, frequência e avaliações. |
| Atividades práticas | Tarefas, critérios de avaliação e acompanhamento de entregas. |
| Painel do professor | Informações da turma, desempenho e alertas. |
| Portal do aluno | Notas, frequência, progresso e atividades. |
| Autoavaliação | Percepção do estudante sobre suas competências. |
| Comunicação | Mural de avisos e solicitações de apoio pedagógico. |
| Relatórios | Consolidação de informações para acompanhamento acadêmico. |

> A interface contém dados demonstrativos e estado local em partes do fluxo. A existência de uma tela ou módulo no planejamento não significa, por si só, que todas as funcionalidades estejam integradas ao banco de dados.

## Arquitetura e tecnologias

| Camada | Tecnologias |
|---|---|
| Front-end | React 19, JavaScript, Vite 8, Tailwind CSS 4 e Oxlint. |
| Back-end | Python 3.12+, FastAPI, Pydantic 2, SQLAlchemy 2 e Uvicorn. |
| Banco de dados | PostgreSQL 16, Docker Compose, SQL nativo e schema Prisma. |
| Testes | Pytest no back-end e scripts de validação/E2E no front-end. |

~~~mermaid
flowchart TD
    A[Usuário] --> B[Front-end React]
    B -->|HTTP / JSON| C[API FastAPI]
    C --> D[Serviços e Repositórios]
    D --> E[(Banco de Dados)]
    E --> F[PostgreSQL 16]
~~~

O back-end utiliza SQLAlchemy para acesso a dados. O projeto também mantém o schema Prisma e migrations SQL versionadas para representar e controlar a estrutura do PostgreSQL.

## Estrutura do repositório

~~~text
NEXA/
├── backend/             # API Python/FastAPI e testes
├── frontend/            # Interface web React
├── BancoNexa/           # Modelagem, scripts SQL e migrations
├── prisma/              # Schema Prisma e rotinas de validação
├── scripts/             # Scripts e automações
├── docs/                # Documentação técnica e acadêmica
├── docker-compose.yml   # Serviço PostgreSQL 16
├── .env.example         # Exemplo de configuração geral
└── README.md
~~~

## Documentação por módulo

- [Back-end](./backend/README.md) — instalação, configuração, execução e testes da API.
- [Front-end](./frontend/README.md) — interface, estrutura e comandos de desenvolvimento.
- [Banco de Dados](./BancoNexa/README.md) — modelagem, migrations, PostgreSQL e validações.

Outros materiais estão na pasta [docs](./docs/) e nos arquivos de modelagem do repositório.

## Pré-requisitos

- Git.
- Node.js 20 ou superior e npm.
- Python 3.12 ou superior.
- Docker com Docker Compose.

## Como executar

### 1. Clonar o repositório

~~~bash
git clone https://github.com/AlmanDMD/NEXA.git
cd NEXA
~~~

### 2. Configurar o ambiente geral

~~~bash
cp .env.example .env
~~~

No Windows PowerShell:

~~~powershell
Copy-Item .env.example .env
~~~

Edite o arquivo com suas configurações locais. Nunca envie arquivos .env com credenciais reais ao Git.

### 3. Iniciar o PostgreSQL

Na raiz do projeto:

~~~bash
docker compose up -d
docker compose ps
~~~

Os comandos de migration e validação estão descritos no [README do Banco de Dados](./BancoNexa/README.md).

### 4. Executar o back-end

Em outro terminal:

~~~bash
cd backend
python -m venv .venv
~~~

Ative o ambiente virtual:

~~~powershell
# Windows PowerShell
.venv\Scripts\Activate.ps1
~~~

~~~bash
# Linux ou macOS
source .venv/bin/activate
~~~

Instale as dependências:

~~~bash
pip install -r requirements.txt
~~~

Crie o arquivo de ambiente a partir do exemplo (Copy-Item .env.example .env no PowerShell ou cp .env.example .env no Linux/macOS) e execute:

~~~bash
uvicorn app.main:app --reload
~~~

API: http://127.0.0.1:8000. Documentação: /docs e /redoc.

**Banco utilizado pelo back-end:** o arquivo backend/.env.example utiliza SQLite como padrão local. Para conectar a API ao PostgreSQL do Docker, configure DATABASE_URL no backend/.env e disponibilize o driver Python compatível com essa URL.

### 5. Executar o front-end

Em outro terminal, na raiz:

~~~bash
cd frontend
npm install
npm run dev
~~~

Interface: http://localhost:5173. O endereço da API pode ser configurado por VITE_API_URL; o cliente HTTP utiliza http://127.0.0.1:8000 como padrão.

## Comandos úteis

| Local | Comando | Finalidade |
|---|---|---|
| Raiz | npm run db:up | Inicia o PostgreSQL. |
| Raiz | npm run db:down | Para o serviço do banco. |
| Raiz | npm run db:migrate | Executa o fluxo de migrations configurado. |
| Raiz | npm run db:verify | Verifica a integridade do schema. |
| Raiz | npm run db:validate | Executa as validações do banco. |
| backend/ | pytest | Executa os testes da API. |
| frontend/ | npm run build | Gera a versão de produção. |
| frontend/ | npm run lint | Executa o Oxlint. |
| frontend/ | npm run test:e2e | Executa o script de validação E2E. |

## Organização do desenvolvimento

O projeto utiliza issues e GitHub Projects para organizar as atividades por área. Consulte a [lista de issues](https://github.com/AlmanDMD/NEXA/issues).

Padrão sugerido para branches:

~~~text
main
└── develop
    ├── feature/FE-xxx-descricao
    ├── feature/BE-xxx-descricao
    ├── feature/DB-xxx-descricao
    └── docs/descricao
~~~

### Conventional Commits

Formato:

~~~text
tipo(escopo): descrição da alteração
~~~

Exemplos: feat(auth): adicionar validação de login, fix(api): corrigir resposta de frequência e docs(readme): atualizar instruções.

## Segurança

- Não versione arquivos .env, tokens, senhas ou chaves privadas.
- Utilize segredos próprios para cada ambiente.
- Restrinja o acesso a informações acadêmicas conforme o papel do usuário.
- Trate dados pessoais de acordo com os princípios da LGPD.
- Utilize dados fictícios nos ambientes de demonstração e teste.

## Informações do projeto

**Organização:** [AlmanDMD](https://github.com/AlmanDMD)  
**Contexto:** Projeto acadêmico de Análise e Desenvolvimento de Sistemas — SENAI.

---
