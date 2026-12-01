# Banco de Dados — NEXA

A camada de dados do NEXA é responsável pela persistência das informações acadêmicas, relacionamentos entre entidades, integridade referencial, consultas analíticas e governança dos dados.

A estrutura relacional está especificada para **PostgreSQL 16**. O repositório mantém documentação de modelagem, scripts SQL, migrations versionadas e um schema Prisma.

## Tecnologias

| Tecnologia | Responsabilidade |
|---|---|
| PostgreSQL 16 | Sistema gerenciador de banco de dados relacional. |
| SQL / PL/pgSQL | Definição de estruturas, restrições, funções e consultas. |
| Docker Compose | Definição do serviço PostgreSQL e persistência em volume. |
| Prisma Schema | Representação declarativa dos modelos, enums e relacionamentos. |
| Migrations SQL | Versionamento das alterações estruturais do banco. |

## Organização dos arquivos

~~~text
BancoNexa/
├── docker/
│   └── initdb/         # Scripts de inicialização do PostgreSQL
├── migrations/         # Migrations SQL versionadas
├── sql/                # DDL, DML, seeds e consultas
├── types/              # Tipos e documentação de dados
├── 01-*.md             # Modelo conceitual
├── 02-*.md             # Modelo lógico em 3FN
├── ...                 # Especificações DB-001 a DB-050
└── README.md

prisma/
├── schema.prisma       # Modelos, enums e relações
└── migrations/         # Histórico de migrations Prisma
~~~

## Organização lógica dos dados

| Domínio | Entidades e estruturas |
|---|---|
| Usuários e segurança | Usuários, perfis, sessões, papéis e logs de auditoria. |
| Estrutura acadêmica | Cursos, turmas, disciplinas, módulos, competências e matrículas. |
| Diário eletrônico | Aulas ministradas, registros de presença e avaliações. |
| Atividades práticas | Tarefas, critérios, submissões e avaliações por rubrica. |
| Desempenho | Notas, autoavaliações, evidências, alertas e diagnósticos explicáveis. |
| Comunicação | Avisos, solicitações confidenciais, observações pedagógicas e mensagens. |
| Gamificação | Conquistas, distintivos e histórico de marcos do estudante. |
| Governança | Auditoria, índices, retenção, anonimização e rotinas de backup. |

A modelagem documenta chaves primárias e estrangeiras, restrições, tipos, enumerações e regras de integridade. O modelo lógico é organizado em terceira forma normal (3FN).

## Views analíticas

| View | Finalidade |
|---|---|
| `vw_student_360_performance` | Visão consolidada de desempenho do estudante. |
| `vw_module_attendance_risk` | Indicadores de frequência e risco por módulo. |
| `vw_self_eval_discrepancy` | Comparação entre autoavaliação e avaliação docente. |

## Persistência e infraestrutura

O serviço PostgreSQL é definido em [docker-compose.yml](../docker-compose.yml), utiliza a imagem `postgres:16-alpine` e mantém os dados no volume `nexa_postgres_data`. Os scripts de inicialização são montados a partir de `BancoNexa/docker/initdb`.

O schema Prisma está em [prisma/schema.prisma](../prisma/schema.prisma). As migrations SQL e Prisma mantêm o histórico de evolução da estrutura.

## Configurações de ambiente

| Variável | Finalidade |
|---|---|
| `POSTGRES_CONTAINER_NAME` | Identificação do container. |
| `POSTGRES_HOST` | Host da instância PostgreSQL. |
| `POSTGRES_PORT` | Porta publicada para conexão. |
| `POSTGRES_USER` | Usuário da instância. |
| `POSTGRES_PASSWORD` | Credencial do usuário do banco. |
| `POSTGRES_DB` | Nome do banco de dados. |
| `POSTGRES_TZ` | Fuso horário da instância. |
| `DATABASE_URL` | String de conexão utilizada pelas aplicações e ferramentas. |

As credenciais devem ser mantidas em variáveis protegidas e nunca incluídas em commits. O valor de `DATABASE_URL` deve corresponder ao ambiente e ao driver utilizado pela aplicação.

## Migrations e integridade

As migrations registram alterações no schema de forma versionada. Os scripts de validação verificam estruturas e requisitos de banco associados aos itens DB-001 a DB-050.

As alterações devem preservar integridade referencial, restrições, índices e compatibilidade com os modelos utilizados pelo back-end.

## Backup, retenção e privacidade

A documentação do banco contempla:

- Rotinas de backup e restauração com ferramentas PostgreSQL.
- Políticas de retenção e anonimização de dados.
- Registro de operações sensíveis em estruturas de auditoria.
- Proteção de informações pessoais e acadêmicas.
- Índices e otimizações para consultas analíticas.

## Documentação complementar

- [Modelo conceitual](./01-modelo-conceitual.md)
- [Modelo lógico relacional — 3FN](./02-modelo-logico-3fn.md)
- [Instância PostgreSQL e Docker](./03-instancia-postgresql-docker.md)
- [Estrutura de migrations](./04-estrutura-migrations-versionadas.md)
- [Enumerações globais](./05-enumeracoes-globais-sistema.md)
- [Documentação detalhada dos itens DB-001 a DB-050](./)

---
