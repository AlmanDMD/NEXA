# 🏆 Relatório Final Consolidado do Projeto — Sistema NEXA (170/170 Cards)

> **ID do Card**: `DOC-020` *(Marco Final de Encerramento 170/170)* | **Epic**: `EPIC-10: Relatórios, Governança de Dados & Qualidade`  
> **Sprint / Lote**: `Lote 5 (S5)` | **Prioridade**: `P0` | **Estimativa**: `8 SP`  
> **Instituição**: **SENAI Gaspar Ricardo Junior** — Tecnologia em Análise e Desenvolvimento de Sistemas (2026)  
> **Equipe**: Ahslam Mendes · Letícia Vieira · Matheus Boff · Nicolas Pureza  
> **Rastreabilidade**: ⬅️ Anterior: [`DOC-019` — Roteiro Banca Final](../apresentacao/roteiro-banca-final.md) | 🏁 **Marco Final Concluído (100%)**  
> **Última Revisão**: Novembro/2026

---

## 📌 Sumário

1. [Resumo Executivo e Propósito Institucional](#1-resumo-executivo-e-propósito-institucional)
2. [Arquitetura e Stack Tecnológica Validada](#2-arquitetura-e-stack-tecnológica-validada)
3. [Mapa Consolidado dos 10 Épicos](#3-mapa-consolidado-dos-10-épicos)
4. [Índice Completo dos Entregáveis de Documentação (`DOC-001` a `DOC-020`)](#4-índice-completo-dos-entregáveis-de-documentação-doc-001-a-doc-020)
5. [Matriz de Rastreabilidade Completa dos 170 Cards (`50 DB + 50 BE + 50 FE + 20 DOC`)](#5-matriz-de-rastreabilidade-completa-dos-170-cards-50-db--50-be--50-fe--20-doc)
6. [Qualidade, Segurança LGPD e Governança](#6-qualidade-segurança-lgpd-e-governança)
7. [Checklist Final de Entrega e Conclusão Semestral](#7-checklist-final-de-entrega-e-conclusão-semestral)

---

## 1. Resumo Executivo e Propósito Institucional

O **NEXA (Sistema Inteligente de Monitoramento do Desempenho Acadêmico — SENAI)** conclui integralmente o escopo planejado de **170 cards** distribuídos em **5 lotes/sprints** e **4 squads de engenharia** (`Banco de Dados`, `Back-end`, `Front-end` e `Documentação`).

Desenvolvido especificamente para o contexto do ensino técnico e profissionalizante SENAI (Metodologia SENAI de Educação Profissional — MSEP), o sistema resolve os quatro gargalos críticos identificados na pesquisa inicial:
1. **Diagnóstico tardio**: substituído pelo Motor Explicável de Risco Precoce (`RiskEngineService`), com alertas transparentes semanas antes do encerramento do módulo;
2. **Falta de registro de oficinas práticas**: atendida pelo Diário de Bancada, chamada rápida em 1 clique e rubricas industriais vinculadas a tolerâncias e normas NR-10/NR-12;
3. **Desalinhamento de autopercepção**: tratado pelo módulo de Autoavaliação Reflexiva cruzada com evidências docentes (`DiagnosticService`);
4. **Barreira de comunicação aluno–professor**: superada pelo Canal Confidencial de Pedidos de Ajuda e observações pedagógicas protegidas por criptografia e LGPD.

---

## 2. Arquitetura e Stack Tecnológica Validada

| Camada | Stack Implementada | Métricas / Evidências no Repositório |
|---|---|---|
| **Front-end** | React `19.2`, Vite `8.3`, Tailwind CSS `v4`, Wouter, Oxlint | `16` rotas autenticadas + login, `5` fluxos E2E Playwright (`FE-050`), WCAG 2.1 AA (`FE-049`) |
| **Back-end** | Python `3.12+`, FastAPI, Uvicorn, Pydantic v2, SQLAlchemy `2.0`, ORJSON | `69` operações OpenAPI (`docs/api/openapi.json`), `20` routers, `44` arquivos Pytest (`316` funções de teste) |
| **Banco de Dados** | PostgreSQL `16-alpine` (Docker), Prisma Schema + SQL Nativo | `33` tabelas 3FN, `300` colunas, `18` enums, `3` views 360°, `41` migrations SHA-256, `121` índices, `40` triggers, `4` tabelas RLS |
| **Segurança & LGPD** | Bcrypt (`rounds=12`), PyJWT + `HttpOnly` Refresh, `AES-256-GCM + Fernet` | `audit_logs` imutável, retenção `5 anos`, `fn_anonymize_user_lgpd`, backup/restore com `SHA-256` |

---

## 3. Mapa Consolidado dos 10 Épicos

| Épico | Nome | Cards Vinculados |
|---|---|---|
| **`EPIC-01`** | Autenticação, Perfis (RBAC) & Segurança | `DB-001`..`010`, `BE-001`..`010`, `FE-001`..`010`, `DOC-001`..`005`, `DOC-007`..`010`, `DOC-012` |
| **`EPIC-02`** | Gestão Acadêmica & Estrutura SENAI | `DB-011`..`020`, `BE-011`..`020`, `FE-011`..`020` |
| **`EPIC-03`** | Diário de Classe: Notas & Frequência | `DB-021`..`022`, `DB-027`..`030`, `BE-021`..`023`, `BE-027`..`030`, `FE-021`..`023`, `FE-027`..`030`, `DOC-006` |
| **`EPIC-04`** | Atividades Práticas de Oficina & Competências | `DB-023`..`026`, `DB-033`, `BE-024`..`026`, `FE-024`..`026` |
| **`EPIC-05`** | Dashboard Híbrido do Professor & Visão 360° | `DB-034`, `DB-036`, `DB-037`, `DB-040`, `BE-031`..`033`, `BE-039`, `BE-040`, `FE-031`..`034`, `DOC-014` |
| **`EPIC-06`** | Portal de Autonomia do Aluno & Pendências | `DB-036`, `DB-039`, `BE-034`, `FE-035`..`040`, `DOC-015` |
| **`EPIC-07`** | Autoavaliação & Motor de Diagnóstico Explicável | `DB-031`, `DB-032`, `DB-035`, `DB-038`, `BE-035`..`038`, `FE-041`, `FE-042` |
| **`EPIC-08`** | Comunicação Oficial & Solicitações Confidenciais | `DB-041`..`044`, `BE-041`..`045`, `FE-043`..`046` |
| **`EPIC-09`** | Gamificação Pedagógica Transparente & Níveis | `DB-045`, `DB-046`, `BE-046`, `BE-047`, `FE-047` |
| **`EPIC-10`** | Relatórios, Governança de Dados & Qualidade | `DB-047`..`050`, `BE-048`..`050`, `FE-048`..`050`, `DOC-011`, `DOC-013`, `DOC-016`..`020` |

---

## 4. Índice Completo dos Entregáveis de Documentação (`DOC-001` a `DOC-020`)

| Card | Título | Artefato Gerado no Repositório |
|---|---|---|
| `DOC-001` | Elaborar Documento de Visão do Produto e Justificativa de Negócio | [`docs/academico/visao-produto.md`](./visao-produto.md) |
| `DOC-002` | Mapear Especificação de Requisitos Funcionais (RF) e Não-Funcionais (RNF) | [`docs/academico/requisitos.md`](./requisitos.md) |
| `DOC-003` | Definir Personas, Matriz de Perfis de Usuário e Jornadas de Uso | [`docs/design/personas-jornadas.md`](../design/personas-jornadas.md) |
| `DOC-004` | Detalhar Histórias de Usuário Globais e Critérios de Aceitação | [`docs/academico/historias-usuario.md`](./historias-usuario.md) |
| `DOC-005` | Atualizar Diagrama de Casos de Uso Completo em Mermaid | [`Diagrama_caso_de_uso/diagrama-caso-de-uso.md`](../../Diagrama_caso_de_uso/diagrama-caso-de-uso.md) |
| `DOC-006` | Elaborar Diagrama de Atividades dos Fluxos Críticos (Chamada e Avaliação) | [`docs/diagramas/atividades.md`](../diagramas/atividades.md) |
| `DOC-007` | Elaborar Diagrama de Arquitetura em Camadas e Visão de Containers C4 | [`docs/diagramas/arquitetura-c4.md`](../diagramas/arquitetura-c4.md) |
| `DOC-008` | Elaborar Diagrama Entidade-Relacionamento (DER) Oficial do Banco de Dados | [`docs/banco/der-oficial.md`](../banco/der-oficial.md) |
| `DOC-009` | Construir Dicionário de Dados Completo com Tipos, Chaves e Restrições | [`docs/banco/dicionario-dados.md`](../banco/dicionario-dados.md) |
| `DOC-010` | Elaborar Manual de Instalação, Configuração Local e Docker | [`docs/infra/setup-local.md`](../infra/setup-local.md) |
| `DOC-011` | Elaborar README.md Principal do Repositório com Badges e Guia Rápido | [`README.md`](../../README.md) |
| `DOC-012` | Criar Guia de Variáveis de Ambiente e Segurança (.env.example) | [`docs/infra/guia-variaveis-ambiente.md`](../infra/guia-variaveis-ambiente.md) |
| `DOC-013` | Documentar Especificação de API REST com OpenAPI / Swagger | [`docs/api/especificacao-api-openapi.md`](../api/especificacao-api-openapi.md) · [`openapi-spec.json`](../api/openapi-spec.json) |
| `DOC-014` | Elaborar Manual de Usabilidade do Professor e Diário Eletrônico | [`docs/manuais/manual-professor.md`](../manuais/manual-professor.md) |
| `DOC-015` | Elaborar Manual de Usabilidade do Aluno (Portal e Autoavaliação) | [`docs/manuais/manual-aluno.md`](../manuais/manual-aluno.md) |
| `DOC-016` | Elaborar Plano Estratégico de Testes e Relatório de Qualidade | [`docs/qualidade/plano-e-relatorio-testes.md`](../qualidade/plano-e-relatorio-testes.md) |
| `DOC-017` | Elaborar Relatório de Conformidade LGPD, Segurança e Plano de Backup | [`docs/governanca/seguranca-lgpd-backup.md`](../governanca/seguranca-lgpd-backup.md) |
| `DOC-018` | Documentar Registro de Decisões de Arquitetura (ADRs) e Guia de Deploy | [`docs/arquitetura/adrs-e-deploy.md`](../arquitetura/adrs-e-deploy.md) |
| `DOC-019` | Preparar Slides, Roteiro de Demonstração e Pitch da Banca Final SENAI | [`docs/apresentacao/roteiro-banca-final.md`](../apresentacao/roteiro-banca-final.md) |
| `DOC-020` | Redigir Relatório Final Consolidado do Projeto de Conclusão de Semestre | [`docs/academico/relatorio-final-nexa.md`](./relatorio-final-nexa.md) |

---

## 5. Matriz de Rastreabilidade Completa dos 170 Cards (`50 DB + 50 BE + 50 FE + 20 DOC`)

### 5.1. Squad Banco de Dados (`DB-001` a `DB-050`) — 50 Cards
> Camada / Artefatos: PostgreSQL 16 / Prisma / SQL (`BancoNexa/`, `prisma/`)

| ID | Título do Card | Sprint / Lote | Situação |
|---|---|---|:---:|
| `DB-001` | Mapear Modelo Conceitual e Entidades do Domínio Acadêmico SENAI | S1 (Lote 1) | ✅ Concluído |
| `DB-002` | Elaborar Modelo Lógico Relacional Normalizado (3FN) | S1 (Lote 1) | ✅ Concluído |
| `DB-003` | Configurar Instância PostgreSQL 16 e Ambiente Docker Compose | S1 (Lote 1) | ✅ Concluído |
| `DB-004` | Inicializar Prisma ORM e Estrutura de Migrations Versionadas | S1 (Lote 1) | ✅ Concluído |
| `DB-005` | Criar Enumerações Globais de Sistema (Roles, Status, Graus de Risco) | S1 (Lote 1) | ✅ Concluído |
| `DB-006` | Implementar Tabela de Usuários (users) com Hash Seguro de Senha | S1 (Lote 1) | ✅ Concluído |
| `DB-007` | Implementar Tabela de Perfis de Usuário (user_profiles) e Dados de Contato | S1 (Lote 1) | ✅ Concluído |
| `DB-008` | Criar Tabela de Sessões e Refresh Tokens com Revogação (auth_sessions) | S1 (Lote 1) | ✅ Concluído |
| `DB-009` | Implementar Tabela de Registro de Atividades e Auditoria (audit_logs) | S1 (Lote 1) | ✅ Concluído |
| `DB-010` | Criar Script Base de Migração Inicial e Verificação de Conexão | S1 (Lote 1) | ✅ Concluído |
| `DB-011` | Implementar Tabela de Cursos Técnicos (courses) | S2 (Lote 2) | ✅ Concluído |
| `DB-012` | Implementar Tabela de Turmas Acadêmicas (classes) | S2 (Lote 2) | ✅ Concluído |
| `DB-013` | Criar Tabela de Disciplinas Teórico-Práticas (subjects) | S2 (Lote 2) | ✅ Concluído |
| `DB-014` | Implementar Tabela de Módulos de Aprendizagem Prática SENAI (learning_modules) | S2 (Lote 2) | ✅ Concluído |
| `DB-015` | Criar Tabela de Competências e Habilidades Técnicas (competencies) | S2 (Lote 2) | ✅ Concluído |
| `DB-016` | Modelar Relacionamento Módulo-Competência (module_competencies) | S2 (Lote 2) | ✅ Concluído |
| `DB-017` | Implementar Tabela de Matrículas de Estudantes (enrollments) | S2 (Lote 2) | ✅ Concluído |
| `DB-018` | Modelar Associação de Professores a Disciplinas e Turmas (teacher_assignments) | S2 (Lote 2) | ✅ Concluído |
| `DB-019` | Configurar Constraints de Unicidade e Integridade Acadêmica em Matrículas | S2 (Lote 2) | ✅ Concluído |
| `DB-020` | Criar Seed de Estrutura Curricular SENAI (Mecânica e Metrologia) | S2 (Lote 2) | ✅ Concluído |
| `DB-021` | Implementar Tabela de Aulas Ministradas e Diário de Bordo (class_lessons) | S3 (Lote 3) | ✅ Concluído |
| `DB-022` | Implementar Tabela de Registros de Presença e Faltas (attendance_records) | S3 (Lote 3) | ✅ Concluído |
| `DB-023` | Implementar Tabela de Tarefas e Atividades Práticas (practical_tasks) | S3 (Lote 3) | ✅ Concluído |
| `DB-024` | Criar Tabela de Critérios de Avaliação Prática / Rubricas (task_criteria) | S3 (Lote 3) | ✅ Concluído |
| `DB-025` | Implementar Tabela de Submissões e Entregas Práticas (task_submissions) | S3 (Lote 3) | ✅ Concluído |
| `DB-026` | Criar Tabela de Avaliações por Rubrica dos Professores (submission_evaluations) | S3 (Lote 3) | ✅ Concluído |
| `DB-027` | Implementar Tabela de Avaliações Formativas e Provas (academic_assessments) | S3 (Lote 3) | ✅ Concluído |
| `DB-028` | Implementar Tabela de Notas e Menções Finais (student_grades) | S3 (Lote 3) | ✅ Concluído |
| `DB-029` | Configurar Triggers / Funções para Validação de Período Letivo Fechado | S3 (Lote 3) | ✅ Concluído |
| `DB-030` | Criar Seed com Registro Realista de Frequências e Notas Parciais | S3 (Lote 3) | ✅ Concluído |
| `DB-031` | Implementar Tabela de Formulários de Autoavaliação (self_assessment_forms) | S4 (Lote 4) | ✅ Concluído |
| `DB-032` | Implementar Tabela de Respostas de Autoavaliação do Aluno (student_self_assessments) | S4 (Lote 4) | ✅ Concluído |
| `DB-033` | Criar Tabela de Evidências Práticas de Habilidades (skill_evidences) | S4 (Lote 4) | ✅ Concluído |
| `DB-034` | Implementar Tabela de Alertas e Indicadores de Risco (academic_alerts) | S4 (Lote 4) | ✅ Concluído |
| `DB-035` | Implementar Tabela de Diagnósticos Explicáveis de Turma (explainable_diagnostics) | S4 (Lote 4) | ✅ Concluído |
| `DB-036` | Criar View Analítica Consolidada de Desempenho do Aluno (vw_student_360_performance) | S4 (Lote 4) | ✅ Concluído |
| `DB-037` | Criar View Analítica de Frequência e Evasão por Módulo (vw_module_attendance_risk) | S4 (Lote 4) | ✅ Concluído |
| `DB-038` | Criar View de Discrepância: Autoavaliação vs Avaliação do Professor (vw_self_eval_discrepancy) | S4 (Lote 4) | ✅ Concluído |
| `DB-039` | Implementar Tabela de Histórico e Linha do Tempo Acadêmica (student_milestone_history) | S4 (Lote 4) | ✅ Concluído |
| `DB-040` | Criar Seed de Diagnósticos e Alertas Simulados para Validação de Dashboards | S4 (Lote 4) | ✅ Concluído |
| `DB-041` | Implementar Tabela de Mural de Avisos da Turma (class_announcements) | S5 (Lote 5) | ✅ Concluído |
| `DB-042` | Implementar Tabela de Solicitações de Apoio e Mentoria Confidenciais (help_requests) | S5 (Lote 5) | ✅ Concluído |
| `DB-043` | Implementar Tabela de Observações Pedagógicas Restritas (pedagogical_notes) | S5 (Lote 5) | ✅ Concluído |
| `DB-044` | Implementar Tabela de Conversações e Mensagens Internas (chat_messages) | S5 (Lote 5) | ✅ Concluído |
| `DB-045` | Implementar Tabela de Conquistas e Níveis de Gamificação (gamification_badges) | S5 (Lote 5) | ✅ Concluído |
| `DB-046` | Criar Tabela de Conquistas Desbloqueadas pelos Estudantes (student_achievements) | S5 (Lote 5) | ✅ Concluído |
| `DB-047` | Otimizar Esquema com Índices B-Tree e Compostos para Consultas Frequentes | S5 (Lote 5) | ✅ Concluído |
| `DB-048` | Implementar Rotina de Backup Automatizado e Script de Restauração (pg_dump/restore) | S5 (Lote 5) | ✅ Concluído |
| `DB-049` | Implementar Políticas de Retenção de Dados e Anonimização LGPD | S5 (Lote 5) | ✅ Concluído |
| `DB-050` | Gerar Dicionário de Dados Automatizado e Validação Final de Integridade | S5 (Lote 5) | ✅ Concluído |

### 5.2. Squad Back-end (`BE-001` a `BE-050`) — 50 Cards
> Camada / Artefatos: Python 3.12+ / FastAPI (`backend/app/`)

| ID | Título do Card | Sprint / Lote | Situação |
|---|---|---|:---:|
| `BE-001` | Configurar Boilerplate Python com FastAPI, Uvicorn e Arquitetura em Camadas | S1 (Lote 1) | ✅ Concluído |
| `BE-002` | Implementar Exception Handlers Globais e Logs Estruturados com Loguru | S1 (Lote 1) | ✅ Concluído |
| `BE-003` | Configurar Schemas de Validação e Serialização com Pydantic v2 | S1 (Lote 1) | ✅ Concluído |
| `BE-004` | Implementar Serviço de Hash de Senhas e Verificação Criptográfica com Passlib / Bcrypt | S1 (Lote 1) | ✅ Concluído |
| `BE-005` | Endpoint de Registro e Login com Emissão de Token JWT (PyJWT) e HttpOnly Cookie | S1 (Lote 1) | ✅ Concluído |
| `BE-006` | Endpoint de Renovação de Sessão via Refresh Token Seguro | S1 (Lote 1) | ✅ Concluído |
| `BE-007` | Endpoint de Logout com Invalidação de Sessão no Banco | S1 (Lote 1) | ✅ Concluído |
| `BE-008` | Dependência FastAPI de Autenticação JWT e Extração de Usuário no Contexto | S1 (Lote 1) | ✅ Concluído |
| `BE-009` | Dependência de Controle de Acesso por Papel (RBAC: Admin, Coord, Teacher, Student) | S1 (Lote 1) | ✅ Concluído |
| `BE-010` | Endpoint de Consulta do Usuário Autenticado Atual (/api/v1/auth/me) | S1 (Lote 1) | ✅ Concluído |
| `BE-011` | Endpoints CRUD de Cursos Técnicos SENAI com FastAPI e SQLAlchemy | S2 (Lote 2) | ✅ Concluído |
| `BE-012` | Endpoints CRUD de Turmas Acadêmicas e Períodos Letivos | S2 (Lote 2) | ✅ Concluído |
| `BE-013` | Endpoints CRUD de Disciplinas do Currículo Técnico | S2 (Lote 2) | ✅ Concluído |
| `BE-014` | Endpoints para Módulos de Aprendizagem Prática (Tornearia, Metrologia) | S2 (Lote 2) | ✅ Concluído |
| `BE-015` | Endpoints para Gestão de Competências e Habilidades Técnicas | S2 (Lote 2) | ✅ Concluído |
| `BE-016` | Endpoint para Matrícula de Estudante em Turma com Validação de Vagas | S2 (Lote 2) | ✅ Concluído |
| `BE-017` | Endpoint para Consulta de Alunos Matriculados por Turma | S2 (Lote 2) | ✅ Concluído |
| `BE-018` | Endpoint para Alocação de Docente em Disciplina/Turma | S2 (Lote 2) | ✅ Concluído |
| `BE-019` | Endpoint para Alteração de Status da Matrícula (Ativo, Trancado, Concluído) | S2 (Lote 2) | ✅ Concluído |
| `BE-020` | Testes de Integração da Camada de Gestão Acadêmica com Pytest | S2 (Lote 2) | ✅ Concluído |
| `BE-021` | Endpoint para Registro de Aula Ministrada e Conteúdo Prático | S3 (Lote 3) | ✅ Concluído |
| `BE-022` | Endpoint de Chamada Rápida em Lote (Presença e Faltas) | S3 (Lote 3) | ✅ Concluído |
| `BE-023` | Endpoint de Consulta de Frequência Consolidada do Aluno | S3 (Lote 3) | ✅ Concluído |
| `BE-024` | Endpoint para Criação de Atividade Prática com Critérios de Tolerância | S3 (Lote 3) | ✅ Concluído |
| `BE-025` | Endpoint para Registro de Conclusão de Tarefa Prática pelo Docente | S3 (Lote 3) | ✅ Concluído |
| `BE-026` | Endpoint para Listagem de Tarefas Práticas Pendentes de um Aluno | S3 (Lote 3) | ✅ Concluído |
| `BE-027` | Endpoint para Lançamento de Notas de Avaliações Formativas | S3 (Lote 3) | ✅ Concluído |
| `BE-028` | Endpoint para Fechamento de Médias e Cálculo Ponderado Automático | S3 (Lote 3) | ✅ Concluído |
| `BE-029` | Middleware / Dependência de Bloqueio de Alteração em Período Letivo Encerrado | S3 (Lote 3) | ✅ Concluído |
| `BE-030` | Testes Automatizados com Pytest para Cálculos de Médias e Frequência | S3 (Lote 3) | ✅ Concluído |
| `BE-031` | Endpoint de Dashboard do Professor com Métricas Consolidadas da Turma | S4 (Lote 4) | ✅ Concluído |
| `BE-032` | Motor de Regras para Identificação Precoce de Risco Acadêmico (Alerta) | S4 (Lote 4) | ✅ Concluído |
| `BE-033` | Endpoint para Listagem de Alunos em Risco com Justificativa Explicável | S4 (Lote 4) | ✅ Concluído |
| `BE-034` | Endpoint do Portal do Aluno com Progresso e Linha do Tempo (/api/v1/dashboard/student/me) | S4 (Lote 4) | ✅ Concluído |
| `BE-035` | Endpoint para Cadastro de Questionário de Autoavaliação de Competências | S4 (Lote 4) | ✅ Concluído |
| `BE-036` | Endpoint para Submissão de Respostas de Autoavaliação pelo Aluno | S4 (Lote 4) | ✅ Concluído |
| `BE-037` | Algoritmo em Python de Cruzamento: Autoavaliação vs Avaliação Prática do Docente | S4 (Lote 4) | ✅ Concluído |
| `BE-038` | Endpoint de Consulta de Discrepâncias de Aprendizagem para Apoio Pedagógico | S4 (Lote 4) | ✅ Concluído |
| `BE-039` | Endpoint para Resolução e Histórico de Alertas Acadêmicos | S4 (Lote 4) | ✅ Concluído |
| `BE-040` | Testes de Carga e Performance nas Rotas de Dashboard com Pytest | S4 (Lote 4) | ✅ Concluído |
| `BE-041` | Endpoint para Publicação de Avisos no Mural da Turma | S5 (Lote 5) | ✅ Concluído |
| `BE-042` | Endpoint para Consulta de Mural com Filtro de Turma e Disciplina | S5 (Lote 5) | ✅ Concluído |
| `BE-043` | Endpoint para Abertura de Solicitação de Apoio Confidencial pelo Aluno | S5 (Lote 5) | ✅ Concluído |
| `BE-044` | Endpoint para Atendimento e Encerramento de Pedidos de Ajuda | S5 (Lote 5) | ✅ Concluído |
| `BE-045` | Endpoint para Registro de Observações Pedagógicas com Acesso Restrito e Criptografia | S5 (Lote 5) | ✅ Concluído |
| `BE-046` | Endpoint de Conquistas e Badges Desbloqueadas pelo Estudante | S5 (Lote 5) | ✅ Concluído |
| `BE-047` | Serviço de Cálculo de Níveis de Habilidade Baseado em Entregas Práticas | S5 (Lote 5) | ✅ Concluído |
| `BE-048` | Middleware / Serviço de Registro de Ações Sensíveis no Log de Auditoria | S5 (Lote 5) | ✅ Concluído |
| `BE-049` | Exportação de Relatórios de Desempenho em Formato CSV / PDF com Python | S5 (Lote 5) | ✅ Concluído |
| `BE-050` | Documentação OpenAPI/Swagger Nativa do FastAPI e Contrato Final Integrado | S5 (Lote 5) | ✅ Concluído |

### 5.3. Squad Front-end (`FE-001` a `FE-050`) — 50 Cards
> Camada / Artefatos: React 19 / Vite / Tailwind v4 (`frontend/src/`)

| ID | Título do Card | Sprint / Lote | Situação |
|---|---|---|:---:|
| `FE-001` | Configurar Design System Base e Tokens de Cores SENAI no Tailwind v4 | S1 (Lote 1) | ✅ Concluído |
| `FE-002` | Criar Biblioteca de Componentes Primitivos: Botões, Badges e Tags | S1 (Lote 1) | ✅ Concluído |
| `FE-003` | Criar Componentes de Formulário com Validação Visual e Acessibilidade | S1 (Lote 1) | ✅ Concluído |
| `FE-004` | Criar Componente de Modal, Dialog e Confirmação com Foco Acessível | S1 (Lote 1) | ✅ Concluído |
| `FE-005` | Criar Componentes de Tabela de Dados com Paginação, Ordenação e Busca | S1 (Lote 1) | ✅ Concluído |
| `FE-006` | Implementar Estados Visuais Padrão: Skeleton Loading, Erro e Vazio (Empty State) | S1 (Lote 1) | ✅ Concluído |
| `FE-007` | Desenvolver Layout Principal (Header com Notificações e Perfil do Usuário) | S1 (Lote 1) | ✅ Concluído |
| `FE-008` | Desenvolver Sidebar Retrátil com Navegação Dinâmica Baseada em Papéis (RBAC) | S1 (Lote 1) | ✅ Concluído |
| `FE-009` | Configurar React Router DOM com Rotas Públicas, Privadas e Guardas de Acesso | S1 (Lote 1) | ✅ Concluído |
| `FE-010` | Criar Cliente HTTP Axios/Fetch Centralizado com Tratamento de Sessão e Toasts | S1 (Lote 1) | ✅ Concluído |
| `FE-011` | Desenvolver Tela de Login Responsiva com Feedback de Validação | S2 (Lote 2) | ✅ Concluído |
| `FE-012` | Implementar Contexto Global de Autenticação (AuthContext) com Persistência | S2 (Lote 2) | ✅ Concluído |
| `FE-013` | Criar Tela de Visualização e Edição de Perfil do Usuário | S2 (Lote 2) | ✅ Concluído |
| `FE-014` | Desenvolver Painel Administrativo de Listagem e Gestão de Usuários | S2 (Lote 2) | ✅ Concluído |
| `FE-015` | Criar Modal de Criação e Edição de Usuários com Definição de Papéis | S2 (Lote 2) | ✅ Concluído |
| `FE-016` | Desenvolver Tela de Gerenciamento de Turmas e Períodos Letivos | S2 (Lote 2) | ✅ Concluído |
| `FE-017` | Criar Tela de Gerenciamento de Disciplinas e Matriz Curricular | S2 (Lote 2) | ✅ Concluído |
| `FE-018` | Desenvolver Interface de Módulos Práticos SENAI (Metrologia, Usinagem) | S2 (Lote 2) | ✅ Concluído |
| `FE-019` | Criar Tela de Gestão de Matrículas e Vínculo de Estudantes à Turma | S2 (Lote 2) | ✅ Concluído |
| `FE-020` | Criar Tela de Associação de Professores às Turmas e Oficinas | S2 (Lote 2) | ✅ Concluído |
| `FE-021` | Desenvolver Diário de Classe: Visão Geral de Aulas da Disciplina | S3 (Lote 3) | ✅ Concluído |
| `FE-022` | Criar Interface de Chamada Rápida de Frequência em 1 Clique (Matriz da Turma) | S3 (Lote 3) | ✅ Concluído |
| `FE-023` | Implementar Indicador Visual de Presença/Faltas com Alerta de Limite 75% | S3 (Lote 3) | ✅ Concluído |
| `FE-024` | Criar Painel de Cadastro e Listagem de Atividades Práticas de Oficina | S3 (Lote 3) | ✅ Concluído |
| `FE-025` | Desenvolver Componente de Registro Rápido de Conclusão Prática pelo Docente | S3 (Lote 3) | ✅ Concluído |
| `FE-026` | Criar Modal de Avaliação por Rubricas de Habilidade Técnica (Tolerâncias/Acabamento) | S3 (Lote 3) | ✅ Concluído |
| `FE-027` | Desenvolver Tela de Lançamento de Notas de Avaliações e Provas | S3 (Lote 3) | ✅ Concluído |
| `FE-028` | Criar Visualizador de Médias e Histórico Parcial por Aluno e Turma | S3 (Lote 3) | ✅ Concluído |
| `FE-029` | Implementar Filtros Avançados por Disciplina, Módulo e Período nas Tabelas | S3 (Lote 3) | ✅ Concluído |
| `FE-030` | Testes Unitários de Componentes de Lançamento de Notas e Frequência | S3 (Lote 3) | ✅ Concluído |
| `FE-031` | Desenvolver Dashboard do Professor: Visão Geral e Indicadores-Chave (KPIs) | S4 (Lote 4) | ✅ Concluído |
| `FE-032` | Criar Card de Aluno em Risco Acadêmico com Motivo Explicável e Ação Rápida | S4 (Lote 4) | ✅ Concluído |
| `FE-033` | Criar Gráfico de Evolução de Habilidades e Desempenho da Turma | S4 (Lote 4) | ✅ Concluído |
| `FE-034` | Desenvolver Visão 360° do Aluno (Ficha Completa: Notas, Faltas e Habilidades) | S4 (Lote 4) | ✅ Concluído |
| `FE-035` | Desenvolver Portal de Autonomia do Aluno (Visão Inicial do Estudante) | S4 (Lote 4) | ✅ Concluído |
| `FE-036` | Criar Painel de Tarefas Pendentes, Concluídas e Atrasadas do Estudante | S4 (Lote 4) | ✅ Concluído |
| `FE-037` | Desenvolver Visualização de Notas e Frequência do Próprio Aluno | S4 (Lote 4) | ✅ Concluído |
| `FE-038` | Criar Gráfico Radar de Competências Técnicas do Aluno (Ex: Tornearia, Fresamento) | S4 (Lote 4) | ✅ Concluído |
| `FE-039` | Desenvolver Linha do Tempo de Conquistas e Marcos Acadêmicos | S4 (Lote 4) | ✅ Concluído |
| `FE-040` | Implementar Responsividade Mobile do Dashboard e Portal do Aluno | S4 (Lote 4) | ✅ Concluído |
| `FE-041` | Desenvolver Interface de Autoavaliação de Domínio de Habilidades Práticas | S5 (Lote 5) | ✅ Concluído |
| `FE-042` | Criar Componente Comparativo Visual: Autoavaliação vs Avaliação do Professor | S5 (Lote 5) | ✅ Concluído |
| `FE-043` | Desenvolver Mural de Avisos da Turma com Filtro por Disciplina | S5 (Lote 5) | ✅ Concluído |
| `FE-044` | Criar Interface para Aluno Solicitar Ajuda Pedagógica Confidencial | S5 (Lote 5) | ✅ Concluído |
| `FE-045` | Criar Painel do Professor para Gerenciar e Responder Pedidos de Ajuda | S5 (Lote 5) | ✅ Concluído |
| `FE-046` | Criar Interface Segura para Registro de Observações Pedagógicas Restritas | S5 (Lote 5) | ✅ Concluído |
| `FE-047` | Desenvolver Painel de Gamificação e Conquistas (Badges) do Aluno | S5 (Lote 5) | ✅ Concluído |
| `FE-048` | Desenvolver Central de Exportação de Relatórios da Turma (PDF / CSV) | S5 (Lote 5) | ✅ Concluído |
| `FE-049` | Implementar Tratamento de Acessibilidade (Atalhos de Teclado e Leitor de Tela) | S5 (Lote 5) | ✅ Concluído |
| `FE-050` | Implementar Suíte de Testes End-to-End (E2E) dos Fluxos Críticos com Playwright | S5 (Lote 5) | ✅ Concluído |

### 5.4. Squad Documentação (`DOC-001` a `DOC-020`) — 20 Cards
> Camada / Artefatos: Engenharia, Arquitetura, Manuais & Governança (`docs/`)

| ID | Título do Card | Sprint / Lote | Situação |
|---|---|---|:---:|
| `DOC-001` | Elaborar Documento de Visão do Produto e Justificativa de Negócio | S1 (Lote 1) | ✅ Concluído |
| `DOC-002` | Mapear Especificação de Requisitos Funcionais (RF) e Não-Funcionais (RNF) | S1 (Lote 1) | ✅ Concluído |
| `DOC-003` | Definir Personas, Matriz de Perfis de Usuário e Jornadas de Uso | S1 (Lote 1) | ✅ Concluído |
| `DOC-004` | Detalhar Histórias de Usuário Globais e Critérios de Aceitação | S1 (Lote 1) | ✅ Concluído |
| `DOC-005` | Atualizar Diagrama de Casos de Uso Completo em Mermaid | S1 (Lote 1) | ✅ Concluído |
| `DOC-006` | Elaborar Diagrama de Atividades dos Fluxos Críticos (Chamada e Avaliação) | S2 (Lote 2) | ✅ Concluído |
| `DOC-007` | Elaborar Diagrama de Arquitetura em Camadas e Visão de Containers C4 | S2 (Lote 2) | ✅ Concluído |
| `DOC-008` | Elaborar Diagrama Entidade-Relacionamento (DER) Oficial do Banco de Dados | S2 (Lote 2) | ✅ Concluído |
| `DOC-009` | Construir Dicionário de Dados Completo com Tipos, Chaves e Restrições | S2 (Lote 2) | ✅ Concluído |
| `DOC-010` | Elaborar Manual de Instalação, Configuração Local e Docker | S2 (Lote 2) | ✅ Concluído |
| `DOC-011` | Elaborar README.md Principal do Repositório com Badges e Guia Rápido | S3 (Lote 3) | ✅ Concluído |
| `DOC-012` | Criar Guia de Variáveis de Ambiente e Segurança (.env.example) | S3 (Lote 3) | ✅ Concluído |
| `DOC-013` | Documentar Especificação de API REST com OpenAPI / Swagger | S3 (Lote 3) | ✅ Concluído |
| `DOC-014` | Elaborar Manual de Usabilidade do Professor e Diário Eletrônico | S4 (Lote 4) | ✅ Concluído |
| `DOC-015` | Elaborar Manual de Usabilidade do Aluno (Portal e Autoavaliação) | S4 (Lote 4) | ✅ Concluído |
| `DOC-016` | Elaborar Plano Estratégico de Testes e Relatório de Qualidade | S4 (Lote 4) | ✅ Concluído |
| `DOC-017` | Elaborar Relatório de Conformidade LGPD, Segurança e Plano de Backup | S5 (Lote 5) | ✅ Concluído |
| `DOC-018` | Documentar Registro de Decisões de Arquitetura (ADRs) e Guia de Deploy | S5 (Lote 5) | ✅ Concluído |
| `DOC-019` | Preparar Slides, Roteiro de Demonstração e Pitch da Banca Final SENAI | S5 (Lote 5) | ✅ Concluído |
| `DOC-020` | Redigir Relatório Final Consolidado do Projeto de Conclusão de Semestre | S5 (Lote 5) | ✅ Concluído |

> **Total Consolidado na Matriz**: **170 / 170 cards** mapeados e integrados.

---

## 6. Qualidade, Segurança LGPD e Governança

- **Qualidade Multi-camada (`DOC-016`)**: `44` arquivos Pytest (`316` funções de teste), `50` scripts `validate-db-*.js`, `7/7` verificações de integridade referencial/RLS (`DB-050`) e `5` fluxos críticos E2E Playwright (`FE-050`).
- **Segurança & LGPD (`DOC-017`)**: Hash Bcrypt (`rounds=12`), JWT `15 min` + Refresh Token `7 dias` em cookie `HttpOnly`, dupla cifragem `AES-256-GCM + Fernet` em `pedagogical_notes`, RLS em `4` tabelas sensíveis, `audit_logs` imutável, retenção `5 anos` (`DB-049`) e backup/restore `SHA-256` (`DB-048`).
- **Decisões Arquiteturais (`DOC-018`)**: 5 ADRs formalizados (`ADR-001` a `ADR-005`) documentando a stack validada e o guia completo de deploy em produção com HTTPS/CORS.

---

## 7. Checklist Final de Entrega e Conclusão Semestral

- [x] **Backlog de Documentação (`DOC-001` a `DOC-020`)**: 20/20 entregáveis redigidos, revisados e sincronizados com o código real.
- [x] **Backlog de Engenharia (`DB-001`..`050`, `BE-001`..`050`, `FE-001`..`050`)**: 150/150 cards implementados no repositório.
- [x] **Contratos Sincronizados**: `docs/api/openapi.json` e `docs/api/openapi-spec.json` com 69 operações; `docs/banco/dicionario-dados.md` com 33 tabelas e 300 colunas.
- [x] **Apresentação da Banca Final (`DOC-019`)**: `NEXA_Apresentacao.pptx`, `Roteiro_Apresentacao_NEXA.md` e `docs/apresentacao/roteiro-banca-final.md` alinhados.

### Conclusão
O **Sistema NEXA** atende integralmente aos objetivos acadêmicos e técnicos propostos para o Projeto de Conclusão de Semestre do curso de **Tecnologia em Análise e Desenvolvimento de Sistemas — SENAI Gaspar Ricardo Junior (2026)**, entregando uma solução coesa, auditável, aderente à LGPD e centrada no desenvolvimento formativo por competências do estudante técnico.

---

*Documento elaborado pela Squad de Documentação — Projeto Integrador SENAI.*  
*Referência: DOC-020 | Marco Final 170/170 | Epic: EPIC-10 | Sprint S5 | Issue #171*