# Banco de Dados — NEXA

Este diretório reúne os materiais de modelagem, scripts SQL, migrations e documentação da camada de dados do NEXA.

A estrutura de persistência foi planejada para **PostgreSQL 16**, executado localmente por meio do Docker Compose. O repositório mantém scripts SQL nativos e um schema Prisma como representação dos modelos e relacionamentos.

## Tecnologias e ferramentas

- **PostgreSQL 16** — sistema gerenciador de banco de dados relacional.
- **Docker Compose** — criação e execução do container PostgreSQL.
- **SQL (DDL, DML e PL/pgSQL)** — tabelas, restrições, funções e consultas.
- **Prisma Schema** — representação declarativa de modelos, enums e relacionamentos.
- **Migrations versionadas** — histórico de alterações da estrutura do banco.

## Organização dos arquivos

~~~text
BancoNexa/
├── docker/
│   └── initdb/         # Scripts executados na inicialização do container
├── migrations/         # Migrations SQL versionadas
├── sql/                # Scripts DDL, seeds e consultas SQL
├── types/              # Tipos e dicionário de dados
├── 01-*.md             # Modelo conceitual
├── 02-*.md             # Modelo lógico relacional em 3FN
├── ...                 # Documentação dos itens DB-001 a DB-050
└── README.md
~~~

Arquivos relacionados fora desta pasta:

- [docker-compose.yml](../docker-compose.yml) — configuração do PostgreSQL.
- [prisma/schema.prisma](../prisma/schema.prisma) — schema de dados.
- [prisma/migrations/](../prisma/migrations/) — migrations mantidas pelo Prisma.
- [scripts/](../scripts/) — rotinas de migration, backup, restore e validação.
- [.env.example](../.env.example) — variáveis gerais de ambiente.

## Modelagem

O modelo contempla as principais áreas do domínio acadêmico:

| Área | Exemplos de entidades |
|---|---|
| Identidade e segurança | users, user_profiles, auth_sessions, audit_logs. |
| Estrutura acadêmica | courses, classes, subjects, learning_modules, enrollments. |
| Diário e avaliações | class_lessons, attendance_records, academic_assessments, student_grades. |
| Atividades práticas | practical_tasks, task_criteria, task_submissions, submission_evaluations. |
| Acompanhamento | self_assessment_forms, student_self_assessments, academic_alerts, explainable_diagnostics. |
| Comunicação e apoio | class_announcements, help_requests, pedagogical_notes, chat_messages. |
| Gamificação e histórico | gamification_badges, student_achievements, student_milestone_history. |

A modelagem busca manter integridade referencial e normalização relacional. As migrations incluem índices, restrições, triggers e views analíticas.

Views documentadas:

- vw_student_360_performance — consolidação de indicadores do estudante.
- vw_module_attendance_risk — acompanhamento de frequência por módulo.
- vw_self_eval_discrepancy — comparação entre autoavaliação e avaliação docente.

## Executar o banco localmente

Os comandos abaixo devem ser executados na **raiz do repositório**.

### 1. Configurar as variáveis de ambiente

Windows PowerShell:

~~~powershell
Copy-Item .env.example .env
~~~

Linux ou macOS:

~~~bash
cp .env.example .env
~~~

Revise POSTGRES_USER, POSTGRES_PASSWORD, POSTGRES_DB e POSTGRES_PORT no arquivo .env. Não versione credenciais reais.

### 2. Iniciar o PostgreSQL

~~~bash
docker compose up -d
~~~

Verifique o serviço:

~~~bash
docker compose ps
docker compose logs -f postgres
~~~

O container utiliza a imagem postgres:16-alpine e mantém os dados em um volume Docker chamado nexa_postgres_data.

### 3. Executar migrations e validações

O projeto disponibiliza scripts npm na raiz:

~~~bash
npm run db:generate
npm run db:migrate
npm run db:check
npm run db:verify
~~~

Para executar a sequência de validações do banco:

~~~bash
npm run db:validate
~~~

Execute após configurar as variáveis de ambiente e iniciar o serviço PostgreSQL.

## Migrations e scripts SQL

- migrations/ contém arquivos SQL versionados e o manifesto de migrations.
- sql/ contém scripts de criação e alteração de estruturas, enums, seeds e consultas.
- docker/initdb/ contém scripts destinados à inicialização do container.
- prisma/schema.prisma descreve modelos, enums e relações.

Antes de alterar o banco, verifique as migrations existentes e a documentação do item correspondente. Evite modificar migrations já aplicadas: prefira criar uma nova migration para registrar alterações posteriores.

## Backup e restauração

O repositório possui scripts de apoio para backup e restauração, além de rotinas relacionadas à retenção e anonimização de dados. Consulte os arquivos em scripts/ e a documentação dos itens DB-048 e DB-049 antes de executar essas operações.

## Documentação da modelagem

- [Modelo conceitual](./01-modelo-conceitual.md)
- [Modelo lógico relacional — 3FN](./02-modelo-logico-3fn.md)
- [Instância PostgreSQL e Docker](./03-instancia-postgresql-docker.md)
- [Estrutura de migrations versionadas](./04-estrutura-migrations-versionadas.md)
- [Enumerações globais](./05-enumeracoes-globais-sistema.md)

Os demais documentos detalham estruturas, regras de integridade, índices, views, backup, LGPD e dicionário de dados dos itens DB-001 a DB-050.

## Integração com o back-end

A API utiliza SQLAlchemy para acesso aos dados e lê a variável DATABASE_URL. O exemplo de ambiente do back-end (backend/.env.example) utiliza SQLite como padrão local. Para conectar a API ao PostgreSQL, configure a URL e o driver Python compatível no ambiente do back-end.

Consulte também o [README do Back-end](../backend/README.md).

---
