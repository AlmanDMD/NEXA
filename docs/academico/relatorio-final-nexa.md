# Relatório final consolidado — Projeto NEXA

> **DOC-020 · Versão de trabalho.** Este documento consolida a documentação técnica disponível no repositório. Não declara o projeto 100% validado: os resultados de testes, a matriz individual dos 170 cards e a aprovação final precisam ser confirmados pelos responsáveis das squads.

## 1. Resumo executivo

O NEXA é uma plataforma de monitoramento e acompanhamento acadêmico voltada à educação profissional. Seu objetivo é centralizar informações de estudantes, cursos, turmas, disciplinas, frequência, avaliações e atividades práticas, oferecendo visões adequadas a estudantes, professores e coordenação.

A solução busca apoiar o acompanhamento contínuo do desenvolvimento acadêmico e de competências práticas. Seus recursos incluem diário eletrônico, portal do estudante, indicadores de desempenho, diagnóstico explicável, comunicação e governança de dados.

## 2. Objetivos e público-alvo

- **Estudantes:** consultar notas, frequência, tarefas, autoavaliação e solicitar apoio.
- **Professores:** registrar aulas, frequência e avaliações; acompanhar turmas e estudantes.
- **Coordenação:** acompanhar indicadores acadêmicos e apoiar a gestão.
- **Administração:** gerenciar acessos, configurações e auditoria.

## 3. Arquitetura e tecnologias identificadas

| Camada | Tecnologias | Responsabilidade |
|---|---|---|
| Front-end | React 19, JavaScript/JSX, Vite 8, Tailwind CSS 4 | Interface e navegação por perfil. |
| Back-end | Python 3.12+, FastAPI, Uvicorn, Pydantic 2, SQLAlchemy 2 | API REST, validação, autenticação e regras de negócio. |
| Banco | PostgreSQL 16, SQL, Prisma e migrations | Persistência, integridade e consultas analíticas. |
| Qualidade | Pytest, HTTPX, Oxlint, scripts de validação | Testes e verificações por camada. |
| Infraestrutura | Docker Compose | Execução local do banco. |

**Nota de consistência:** algumas issues antigas descrevem Node.js/Fastify/Zod como back-end. O código atual documentado em `backend/app/main.py` utiliza Python/FastAPI. A stack deste relatório prioriza os arquivos efetivamente presentes no repositório.

## 4. Módulos funcionais

1. Gestão acadêmica: cursos, turmas, disciplinas, módulos, competências e matrículas.
2. Diário eletrônico: aulas, frequência, avaliações e notas.
3. Atividades práticas: tarefas, rubricas, entregas e avaliações.
4. Acompanhamento: dashboard, indicadores, alertas e ficha 360°.
5. Portal do estudante: desempenho, pendências, autoavaliação e conquistas.
6. Comunicação: avisos, pedidos de apoio e observações pedagógicas restritas.
7. Governança: autenticação, RBAC, auditoria, retenção e anonimização.

## 5. Documentos de referência DOC-001 a DOC-019

| ID | Entregável | Documento / referência |
|---|---|---|
| DOC-001 | Visão do produto | [visao-produto.md](./visao-produto.md) |
| DOC-002 | Requisitos funcionais e não funcionais | [requisitos.md](./requisitos.md) |
| DOC-003 | Personas e jornadas | [personas-jornadas.md](../design/personas-jornadas.md) |
| DOC-004 | Histórias de usuário | [historias-usuario.md](./historias-usuario.md) |
| DOC-005 | Casos de uso | [diagrama-caso-de-uso.md](../../Diagrama_caso_de_uso/diagrama-caso-de-uso.md) |
| DOC-006 | Diagramas de atividades | [atividades.md](../diagramas/atividades.md) |
| DOC-007 | Arquitetura C4 | [arquitetura-c4.md](../diagramas/arquitetura-c4.md) |
| DOC-008 | DER | [der-oficial.md](../banco/der-oficial.md) |
| DOC-009 | Dicionário de dados | [dicionario-dados.md](../banco/dicionario-dados.md) |
| DOC-010 | Instalação e configuração local | [setup-local.md](../infra/setup-local.md) |
| DOC-011 | README principal | [README.md](../../README.md) |
| DOC-012 | Variáveis de ambiente | [guia-variaveis-ambiente.md](../infra/guia-variaveis-ambiente.md) |
| DOC-013 | API REST / OpenAPI | [especificacao-api-openapi.md](../api/especificacao-api-openapi.md) |
| DOC-014 | Manual do professor | [manual-professor.md](../manuais/manual-professor.md) |
| DOC-015 | Manual do aluno | [manual-aluno.md](../manuais/manual-aluno.md) |
| DOC-016 | Plano e relatório de testes | [plano-e-relatorio-testes.md](../qualidade/plano-e-relatorio-testes.md) |
| DOC-017 | Segurança, LGPD e backup | [seguranca-lgpd-backup.md](../governanca/seguranca-lgpd-backup.md) |
| DOC-018 | ADRs e deploy | [adrs-e-deploy.md](../arquitetura/adrs-e-deploy.md) |
| DOC-019 | Roteiro da banca | [roteiro-banca-final.md](../apresentacao/roteiro-banca-final.md) |

## 6. Rastreabilidade do backlog de 170 cards

O backlog global é dividido em quatro grupos:

| Grupo | Faixa lógica | Quantidade | Fonte de rastreabilidade |
|---|---|---:|---|
| Front-end | FE-001 a FE-050 | 50 | [Backlog Front-end](../backlog/03-front-end.md) |
| Back-end | BE-001 a BE-050 | 50 | [Backlog Back-end](../backlog/02-back-end.md) |
| Banco de dados | DB-001 a DB-050 | 50 | [Backlog Banco de Dados](../backlog/01-banco-de-dados.md) |
| Documentação | DOC-001 a DOC-020 | 20 | [Backlog de Documentação](../backlog/04-documentacao.md) |
| **Total** |  | **170** |  |

A tabela acima representa a estrutura planejada do backlog, não a comprovação individual de conclusão. Para fechar a rastreabilidade, a equipe deve associar cada card ao commit/PR, evidência de teste e responsável, registrando o estado real.

### Matriz de rastreabilidade dos 170 cards

A tabela registra o estado atual da issue no GitHub em **30/11/2026**. "Fechada" significa apenas que a issue está fechada no GitHub; não substitui auditoria de código, teste, aceite de produto ou verificação do status no GitHub Projects.

| ID | Issue | Estado no GitHub | Entregável |
|---|---:|---|---|
| BE-001 | [#22](https://github.com/AlmanDMD/NEXA/issues/22) | Fechada | Configurar Boilerplate Python com FastAPI, Uvicorn e Arquitetura em Camadas |
| BE-002 | [#23](https://github.com/AlmanDMD/NEXA/issues/23) | Fechada | Implementar Exception Handlers Globais e Logs Estruturados com Loguru |
| BE-003 | [#24](https://github.com/AlmanDMD/NEXA/issues/24) | Fechada | Configurar Schemas de Validação e Serialização com Pydantic v2 |
| BE-004 | [#25](https://github.com/AlmanDMD/NEXA/issues/25) | Fechada | Implementar Serviço de Hash de Senhas e Verificação Criptográfica com Passlib / Bcrypt |
| BE-005 | [#26](https://github.com/AlmanDMD/NEXA/issues/26) | Fechada | Endpoint de Registro e Login com Emissão de Token JWT (PyJWT) e HttpOnly Cookie |
| BE-006 | [#27](https://github.com/AlmanDMD/NEXA/issues/27) | Fechada | Endpoint de Renovação de Sessão via Refresh Token Seguro |
| BE-007 | [#28](https://github.com/AlmanDMD/NEXA/issues/28) | Fechada | Endpoint de Logout com Invalidação de Sessão no Banco |
| BE-008 | [#29](https://github.com/AlmanDMD/NEXA/issues/29) | Fechada | Dependência FastAPI de Autenticação JWT e Extração de Usuário no Contexto |
| BE-009 | [#30](https://github.com/AlmanDMD/NEXA/issues/30) | Fechada | Dependência de Controle de Acesso por Papel (RBAC: Admin, Coord, Teacher, Student) |
| BE-010 | [#31](https://github.com/AlmanDMD/NEXA/issues/31) | Fechada | Endpoint de Consulta do Usuário Autenticado Atual (/api/v1/auth/me) |
| BE-011 | [#32](https://github.com/AlmanDMD/NEXA/issues/32) | Fechada | Endpoints CRUD de Cursos Técnicos SENAI com FastAPI e SQLAlchemy |
| BE-012 | [#33](https://github.com/AlmanDMD/NEXA/issues/33) | Fechada | Endpoints CRUD de Turmas Acadêmicas e Períodos Letivos |
| BE-013 | [#34](https://github.com/AlmanDMD/NEXA/issues/34) | Fechada | Endpoints CRUD de Disciplinas do Currículo Técnico |
| BE-014 | [#35](https://github.com/AlmanDMD/NEXA/issues/35) | Fechada | Endpoints para Módulos de Aprendizagem Prática (Tornearia, Metrologia) |
| BE-015 | [#36](https://github.com/AlmanDMD/NEXA/issues/36) | Fechada | Endpoints para Gestão de Competências e Habilidades Técnicas |
| BE-016 | [#37](https://github.com/AlmanDMD/NEXA/issues/37) | Fechada | Endpoint para Matrícula de Estudante em Turma com Validação de Vagas |
| BE-017 | [#38](https://github.com/AlmanDMD/NEXA/issues/38) | Fechada | Endpoint para Consulta de Alunos Matriculados por Turma |
| BE-018 | [#39](https://github.com/AlmanDMD/NEXA/issues/39) | Fechada | Endpoint para Alocação de Docente em Disciplina/Turma |
| BE-019 | [#40](https://github.com/AlmanDMD/NEXA/issues/40) | Fechada | Endpoint para Alteração de Status da Matrícula (Ativo, Trancado, Concluído) |
| BE-020 | [#41](https://github.com/AlmanDMD/NEXA/issues/41) | Fechada | Testes de Integração da Camada de Gestão Acadêmica com Pytest |
| BE-021 | [#102](https://github.com/AlmanDMD/NEXA/issues/102) | Fechada | Endpoint para Registro de Aula Ministrada e Conteúdo Prático |
| BE-022 | [#103](https://github.com/AlmanDMD/NEXA/issues/103) | Fechada | Endpoint de Chamada Rápida em Lote (Presença e Faltas) |
| BE-023 | [#104](https://github.com/AlmanDMD/NEXA/issues/104) | Fechada | Endpoint de Consulta de Frequência Consolidada do Aluno |
| BE-024 | [#105](https://github.com/AlmanDMD/NEXA/issues/105) | Fechada | Endpoint para Criação de Atividade Prática com Critérios de Tolerância |
| BE-025 | [#106](https://github.com/AlmanDMD/NEXA/issues/106) | Fechada | Endpoint para Registro de Conclusão de Tarefa Prática pelo Docente |
| BE-026 | [#107](https://github.com/AlmanDMD/NEXA/issues/107) | Fechada | Endpoint para Listagem de Tarefas Práticas Pendentes de um Aluno |
| BE-027 | [#108](https://github.com/AlmanDMD/NEXA/issues/108) | Fechada | Endpoint para Lançamento de Notas de Avaliações Formativas |
| BE-028 | [#109](https://github.com/AlmanDMD/NEXA/issues/109) | Fechada | Endpoint para Fechamento de Médias e Cálculo Ponderado Automático |
| BE-029 | [#110](https://github.com/AlmanDMD/NEXA/issues/110) | Fechada | Middleware / Dependência de Bloqueio de Alteração em Período Letivo Encerrado |
| BE-030 | [#111](https://github.com/AlmanDMD/NEXA/issues/111) | Fechada | Testes Automatizados com Pytest para Cálculos de Médias e Frequência |
| BE-031 | [#112](https://github.com/AlmanDMD/NEXA/issues/112) | Fechada | Endpoint de Dashboard do Professor com Métricas Consolidadas da Turma |
| BE-032 | [#113](https://github.com/AlmanDMD/NEXA/issues/113) | Fechada | Motor de Regras para Identificação Precoce de Risco Acadêmico (Alerta) |
| BE-033 | [#114](https://github.com/AlmanDMD/NEXA/issues/114) | Fechada | Endpoint para Listagem de Alunos em Risco com Justificativa Explicável |
| BE-034 | [#115](https://github.com/AlmanDMD/NEXA/issues/115) | Fechada | Endpoint do Portal do Aluno com Progresso e Linha do Tempo (/api/v1/dashboard/student/me) |
| BE-035 | [#116](https://github.com/AlmanDMD/NEXA/issues/116) | Fechada | Endpoint para Cadastro de Questionário de Autoavaliação de Competências |
| BE-036 | [#117](https://github.com/AlmanDMD/NEXA/issues/117) | Fechada | Endpoint para Submissão de Respostas de Autoavaliação pelo Aluno |
| BE-037 | [#118](https://github.com/AlmanDMD/NEXA/issues/118) | Fechada | Algoritmo em Python de Cruzamento: Autoavaliação vs Avaliação Prática do Docente |
| BE-038 | [#119](https://github.com/AlmanDMD/NEXA/issues/119) | Fechada | Endpoint de Consulta de Discrepâncias de Aprendizagem para Apoio Pedagógico |
| BE-039 | [#120](https://github.com/AlmanDMD/NEXA/issues/120) | Fechada | Endpoint para Resolução e Histórico de Alertas Acadêmicos |
| BE-040 | [#121](https://github.com/AlmanDMD/NEXA/issues/121) | Fechada | Testes de Carga e Performance nas Rotas de Dashboard com Pytest |
| BE-041 | [#122](https://github.com/AlmanDMD/NEXA/issues/122) | Fechada | Endpoint para Publicação de Avisos no Mural da Turma |
| BE-042 | [#123](https://github.com/AlmanDMD/NEXA/issues/123) | Fechada | Endpoint para Consulta de Mural com Filtro de Turma e Disciplina |
| BE-043 | [#124](https://github.com/AlmanDMD/NEXA/issues/124) | Fechada | Endpoint para Abertura de Solicitação de Apoio Confidencial pelo Aluno |
| BE-044 | [#125](https://github.com/AlmanDMD/NEXA/issues/125) | Fechada | Endpoint para Atendimento e Encerramento de Pedidos de Ajuda |
| BE-045 | [#126](https://github.com/AlmanDMD/NEXA/issues/126) | Fechada | Endpoint para Registro de Observações Pedagógicas com Acesso Restrito e Criptografia |
| BE-046 | [#127](https://github.com/AlmanDMD/NEXA/issues/127) | Fechada | Endpoint de Conquistas e Badges Desbloqueadas pelo Estudante |
| BE-047 | [#128](https://github.com/AlmanDMD/NEXA/issues/128) | Fechada | Serviço de Cálculo de Níveis de Habilidade Baseado em Entregas Práticas |
| BE-048 | [#129](https://github.com/AlmanDMD/NEXA/issues/129) | Fechada | Middleware / Serviço de Registro de Ações Sensíveis no Log de Auditoria |
| BE-049 | [#130](https://github.com/AlmanDMD/NEXA/issues/130) | Fechada | Exportação de Relatórios de Desempenho em Formato CSV / PDF com Python |
| BE-050 | [#131](https://github.com/AlmanDMD/NEXA/issues/131) | Fechada | Documentação OpenAPI/Swagger Nativa do FastAPI e Contrato Final Integrado |
| DB-001 | [#2](https://github.com/AlmanDMD/NEXA/issues/2) | Aberta | Mapear Modelo Conceitual e Entidades do Domínio Acadêmico SENAI |
| DB-002 | [#3](https://github.com/AlmanDMD/NEXA/issues/3) | Aberta | Elaborar Modelo Lógico Relacional Normalizado (3FN) |
| DB-003 | [#4](https://github.com/AlmanDMD/NEXA/issues/4) | Aberta | Configurar Instância PostgreSQL 16 e Ambiente Docker Compose |
| DB-004 | [#5](https://github.com/AlmanDMD/NEXA/issues/5) | Aberta | Inicializar Prisma ORM e Estrutura de Migrations Versionadas |
| DB-005 | [#6](https://github.com/AlmanDMD/NEXA/issues/6) | Aberta | Criar Enumerações Globais de Sistema (Roles, Status, Graus de Risco) |
| DB-006 | [#7](https://github.com/AlmanDMD/NEXA/issues/7) | Aberta | Implementar Tabela de Usuários (users) com Hash Seguro de Senha |
| DB-007 | [#8](https://github.com/AlmanDMD/NEXA/issues/8) | Aberta | Implementar Tabela de Perfis de Usuário (user_profiles) e Dados de Contato |
| DB-008 | [#9](https://github.com/AlmanDMD/NEXA/issues/9) | Aberta | Criar Tabela de Sessões e Refresh Tokens com Revogação (auth_sessions) |
| DB-009 | [#10](https://github.com/AlmanDMD/NEXA/issues/10) | Aberta | Implementar Tabela de Registro de Atividades e Auditoria (audit_logs) |
| DB-010 | [#11](https://github.com/AlmanDMD/NEXA/issues/11) | Aberta | Criar Script Base de Migração Inicial e Verificação de Conexão |
| DB-011 | [#12](https://github.com/AlmanDMD/NEXA/issues/12) | Aberta | Implementar Tabela de Cursos Técnicos (courses) |
| DB-012 | [#13](https://github.com/AlmanDMD/NEXA/issues/13) | Aberta | Implementar Tabela de Turmas Acadêmicas (classes) |
| DB-013 | [#14](https://github.com/AlmanDMD/NEXA/issues/14) | Aberta | Criar Tabela de Disciplinas Teórico-Práticas (subjects) |
| DB-014 | [#15](https://github.com/AlmanDMD/NEXA/issues/15) | Aberta | Implementar Tabela de Módulos de Aprendizagem Prática SENAI (learning_modules) |
| DB-015 | [#16](https://github.com/AlmanDMD/NEXA/issues/16) | Aberta | Criar Tabela de Competências e Habilidades Técnicas (competencies) |
| DB-016 | [#17](https://github.com/AlmanDMD/NEXA/issues/17) | Aberta | Modelar Relacionamento Módulo-Competência (module_competencies) |
| DB-017 | [#18](https://github.com/AlmanDMD/NEXA/issues/18) | Aberta | Implementar Tabela de Matrículas de Estudantes (enrollments) |
| DB-018 | [#19](https://github.com/AlmanDMD/NEXA/issues/19) | Aberta | Modelar Associação de Professores a Disciplinas e Turmas (teacher_assignments) |
| DB-019 | [#20](https://github.com/AlmanDMD/NEXA/issues/20) | Aberta | Configurar Constraints de Unicidade e Integridade Acadêmica em Matrículas |
| DB-020 | [#21](https://github.com/AlmanDMD/NEXA/issues/21) | Aberta | Criar Seed de Estrutura Curricular SENAI (Mecânica e Metrologia) |
| DB-021 | [#72](https://github.com/AlmanDMD/NEXA/issues/72) | Fechada | Implementar Tabela de Aulas Ministradas e Diário de Bordo (class_lessons) |
| DB-022 | [#73](https://github.com/AlmanDMD/NEXA/issues/73) | Fechada | Implementar Tabela de Registros de Presença e Faltas (attendance_records) |
| DB-023 | [#74](https://github.com/AlmanDMD/NEXA/issues/74) | Fechada | Implementar Tabela de Tarefas e Atividades Práticas (practical_tasks) |
| DB-024 | [#75](https://github.com/AlmanDMD/NEXA/issues/75) | Fechada | Criar Tabela de Critérios de Avaliação Prática / Rubricas (task_criteria) |
| DB-025 | [#76](https://github.com/AlmanDMD/NEXA/issues/76) | Fechada | Implementar Tabela de Submissões e Entregas Práticas (task_submissions) |
| DB-026 | [#77](https://github.com/AlmanDMD/NEXA/issues/77) | Fechada | Criar Tabela de Avaliações por Rubrica dos Professores (submission_evaluations) |
| DB-027 | [#78](https://github.com/AlmanDMD/NEXA/issues/78) | Fechada | Implementar Tabela de Avaliações Formativas e Provas (academic_assessments) |
| DB-028 | [#79](https://github.com/AlmanDMD/NEXA/issues/79) | Fechada | Implementar Tabela de Notas e Menções Finais (student_grades) |
| DB-029 | [#80](https://github.com/AlmanDMD/NEXA/issues/80) | Fechada | Configurar Triggers / Funções para Validação de Período Letivo Fechado |
| DB-030 | [#81](https://github.com/AlmanDMD/NEXA/issues/81) | Fechada | Criar Seed com Registro Realista de Frequências e Notas Parciais |
| DB-031 | [#82](https://github.com/AlmanDMD/NEXA/issues/82) | Fechada | Implementar Tabela de Formulários de Autoavaliação (self_assessment_forms) |
| DB-032 | [#83](https://github.com/AlmanDMD/NEXA/issues/83) | Fechada | Implementar Tabela de Respostas de Autoavaliação do Aluno (student_self_assessments) |
| DB-033 | [#84](https://github.com/AlmanDMD/NEXA/issues/84) | Fechada | Criar Tabela de Evidências Práticas de Habilidades (skill_evidences) |
| DB-034 | [#85](https://github.com/AlmanDMD/NEXA/issues/85) | Fechada | Implementar Tabela de Alertas e Indicadores de Risco (academic_alerts) |
| DB-035 | [#86](https://github.com/AlmanDMD/NEXA/issues/86) | Fechada | Implementar Tabela de Diagnósticos Explicáveis de Turma (explainable_diagnostics) |
| DB-036 | [#87](https://github.com/AlmanDMD/NEXA/issues/87) | Fechada | Criar View Analítica Consolidada de Desempenho do Aluno (vw_student_360_performance) |
| DB-037 | [#88](https://github.com/AlmanDMD/NEXA/issues/88) | Fechada | Criar View Analítica de Frequência e Evasão por Módulo (vw_module_attendance_risk) |
| DB-038 | [#89](https://github.com/AlmanDMD/NEXA/issues/89) | Fechada | Criar View de Discrepância: Autoavaliação vs Avaliação do Professor (vw_self_eval_discrepancy) |
| DB-039 | [#90](https://github.com/AlmanDMD/NEXA/issues/90) | Fechada | Implementar Tabela de Histórico e Linha do Tempo Acadêmica (student_milestone_history) |
| DB-040 | [#91](https://github.com/AlmanDMD/NEXA/issues/91) | Fechada | Criar Seed de Diagnósticos e Alertas Simulados para Validação de Dashboards |
| DB-041 | [#92](https://github.com/AlmanDMD/NEXA/issues/92) | Fechada | Implementar Tabela de Mural de Avisos da Turma (class_announcements) |
| DB-042 | [#93](https://github.com/AlmanDMD/NEXA/issues/93) | Fechada | Implementar Tabela de Solicitações de Apoio e Mentoria Confidenciais (help_requests) |
| DB-043 | [#94](https://github.com/AlmanDMD/NEXA/issues/94) | Fechada | Implementar Tabela de Observações Pedagógicas Restritas (pedagogical_notes) |
| DB-044 | [#95](https://github.com/AlmanDMD/NEXA/issues/95) | Fechada | Implementar Tabela de Conversações e Mensagens Internas (chat_messages) |
| DB-045 | [#96](https://github.com/AlmanDMD/NEXA/issues/96) | Fechada | Implementar Tabela de Conquistas e Níveis de Gamificação (gamification_badges) |
| DB-046 | [#97](https://github.com/AlmanDMD/NEXA/issues/97) | Fechada | Criar Tabela de Conquistas Desbloqueadas pelos Estudantes (student_achievements) |
| DB-047 | [#98](https://github.com/AlmanDMD/NEXA/issues/98) | Fechada | Otimizar Esquema com Índices B-Tree e Compostos para Consultas Frequentes |
| DB-048 | [#99](https://github.com/AlmanDMD/NEXA/issues/99) | Fechada | Implementar Rotina de Backup Automatizado e Script de Restauração (pg_dump/restore) |
| DB-049 | [#100](https://github.com/AlmanDMD/NEXA/issues/100) | Fechada | Implementar Políticas de Retenção de Dados e Anonimização LGPD |
| DB-050 | [#101](https://github.com/AlmanDMD/NEXA/issues/101) | Fechada | Gerar Dicionário de Dados Automatizado e Validação Final de Integridade |
| DOC-001 | [#62](https://github.com/AlmanDMD/NEXA/issues/62) | Fechada | Elaborar Documento de Visão do Produto e Justificativa de Negócio |
| DOC-002 | [#63](https://github.com/AlmanDMD/NEXA/issues/63) | Fechada | Mapear Especificação de Requisitos Funcionais (RF) e Não-Funcionais (RNF) |
| DOC-003 | [#64](https://github.com/AlmanDMD/NEXA/issues/64) | Fechada | Definir Personas, Matriz de Perfis de Usuário e Jornadas de Uso |
| DOC-004 | [#65](https://github.com/AlmanDMD/NEXA/issues/65) | Fechada | Detalhar Histórias de Usuário Globais e Critérios de Aceitação |
| DOC-005 | [#66](https://github.com/AlmanDMD/NEXA/issues/66) | Fechada | Atualizar Diagrama de Casos de Uso Completo em Mermaid |
| DOC-006 | [#67](https://github.com/AlmanDMD/NEXA/issues/67) | Fechada | Elaborar Diagrama de Atividades dos Fluxos Críticos (Chamada e Avaliação) |
| DOC-007 | [#68](https://github.com/AlmanDMD/NEXA/issues/68) | Fechada | Elaborar Diagrama de Arquitetura em Camadas e Visão de Containers C4 |
| DOC-008 | [#69](https://github.com/AlmanDMD/NEXA/issues/69) | Fechada | Elaborar Diagrama Entidade-Relacionamento (DER) Oficial do Banco de Dados |
| DOC-009 | [#70](https://github.com/AlmanDMD/NEXA/issues/70) | Fechada | Construir Dicionário de Dados Completo com Tipos, Chaves e Restrições |
| DOC-010 | [#71](https://github.com/AlmanDMD/NEXA/issues/71) | Aberta | Elaborar Manual de Instalação, Configuração Local e Docker |
| DOC-011 | [#162](https://github.com/AlmanDMD/NEXA/issues/162) | Aberta | Elaborar README.md Principal do Repositório com Badges e Guia Rápido |
| DOC-012 | [#163](https://github.com/AlmanDMD/NEXA/issues/163) | Fechada | Criar Guia de Variáveis de Ambiente e Segurança (.env.example) |
| DOC-013 | [#164](https://github.com/AlmanDMD/NEXA/issues/164) | Fechada | Documentar Especificação de API REST com OpenAPI / Swagger |
| DOC-014 | [#165](https://github.com/AlmanDMD/NEXA/issues/165) | Fechada | Elaborar Manual de Usabilidade do Professor e Diário Eletrônico |
| DOC-015 | [#166](https://github.com/AlmanDMD/NEXA/issues/166) | Fechada | Elaborar Manual de Usabilidade do Aluno (Portal e Autoavaliação) |
| DOC-016 | [#167](https://github.com/AlmanDMD/NEXA/issues/167) | Aberta | Elaborar Plano Estratégico de Testes e Relatório de Qualidade |
| DOC-017 | [#168](https://github.com/AlmanDMD/NEXA/issues/168) | Fechada | Elaborar Relatório de Conformidade LGPD, Segurança e Plano de Backup |
| DOC-018 | [#169](https://github.com/AlmanDMD/NEXA/issues/169) | Fechada | Documentar Registro de Decisões de Arquitetura (ADRs) e Guia de Deploy |
| DOC-019 | [#170](https://github.com/AlmanDMD/NEXA/issues/170) | Aberta | Preparar Slides, Roteiro de Demonstração e Pitch da Banca Final SENAI |
| DOC-020 | [#171](https://github.com/AlmanDMD/NEXA/issues/171) | Aberta | Redigir Relatório Final Consolidado do Projeto de Conclusão de Semestre |
| FE-001 | [#42](https://github.com/AlmanDMD/NEXA/issues/42) | Fechada | Configurar Design System Base e Tokens de Cores SENAI no Tailwind v4 |
| FE-002 | [#43](https://github.com/AlmanDMD/NEXA/issues/43) | Fechada | Criar Biblioteca de Componentes Primitivos: Botões, Badges e Tags |
| FE-003 | [#44](https://github.com/AlmanDMD/NEXA/issues/44) | Fechada | Criar Componentes de Formulário com Validação Visual e Acessibilidade |
| FE-004 | [#45](https://github.com/AlmanDMD/NEXA/issues/45) | Fechada | Criar Componente de Modal, Dialog e Confirmação com Foco Acessível |
| FE-005 | [#46](https://github.com/AlmanDMD/NEXA/issues/46) | Fechada | Criar Componentes de Tabela de Dados com Paginação, Ordenação e Busca |
| FE-006 | [#47](https://github.com/AlmanDMD/NEXA/issues/47) | Fechada | Implementar Estados Visuais Padrão: Skeleton Loading, Erro e Vazio (Empty State) |
| FE-007 | [#48](https://github.com/AlmanDMD/NEXA/issues/48) | Fechada | Desenvolver Layout Principal (Header com Notificações e Perfil do Usuário) |
| FE-008 | [#49](https://github.com/AlmanDMD/NEXA/issues/49) | Fechada | Desenvolver Sidebar Retrátil com Navegação Dinâmica Baseada em Papéis (RBAC) |
| FE-009 | [#50](https://github.com/AlmanDMD/NEXA/issues/50) | Fechada | Configurar React Router DOM com Rotas Públicas, Privadas e Guardas de Acesso |
| FE-010 | [#51](https://github.com/AlmanDMD/NEXA/issues/51) | Fechada | Criar Cliente HTTP Axios/Fetch Centralizado com Tratamento de Sessão e Toasts |
| FE-011 | [#52](https://github.com/AlmanDMD/NEXA/issues/52) | Fechada | Desenvolver Tela de Login Responsiva com Feedback de Validação |
| FE-012 | [#53](https://github.com/AlmanDMD/NEXA/issues/53) | Fechada | Implementar Contexto Global de Autenticação (AuthContext) com Persistência |
| FE-013 | [#54](https://github.com/AlmanDMD/NEXA/issues/54) | Fechada | Criar Tela de Visualização e Edição de Perfil do Usuário |
| FE-014 | [#55](https://github.com/AlmanDMD/NEXA/issues/55) | Fechada | Desenvolver Painel Administrativo de Listagem e Gestão de Usuários |
| FE-015 | [#56](https://github.com/AlmanDMD/NEXA/issues/56) | Fechada | Criar Modal de Criação e Edição de Usuários com Definição de Papéis |
| FE-016 | [#57](https://github.com/AlmanDMD/NEXA/issues/57) | Fechada | Desenvolver Tela de Gerenciamento de Turmas e Períodos Letivos |
| FE-017 | [#58](https://github.com/AlmanDMD/NEXA/issues/58) | Fechada | Criar Tela de Gerenciamento de Disciplinas e Matriz Curricular |
| FE-018 | [#59](https://github.com/AlmanDMD/NEXA/issues/59) | Fechada | Desenvolver Interface de Módulos Práticos SENAI (Metrologia, Usinagem) |
| FE-019 | [#60](https://github.com/AlmanDMD/NEXA/issues/60) | Fechada | Criar Tela de Gestão de Matrículas e Vínculo de Estudantes à Turma |
| FE-020 | [#61](https://github.com/AlmanDMD/NEXA/issues/61) | Fechada | Criar Tela de Associação de Professores às Turmas e Oficinas |
| FE-021 | [#132](https://github.com/AlmanDMD/NEXA/issues/132) | Fechada | Desenvolver Diário de Classe: Visão Geral de Aulas da Disciplina |
| FE-022 | [#133](https://github.com/AlmanDMD/NEXA/issues/133) | Fechada | Criar Interface de Chamada Rápida de Frequência em 1 Clique (Matriz da Turma) |
| FE-023 | [#134](https://github.com/AlmanDMD/NEXA/issues/134) | Fechada | Implementar Indicador Visual de Presença/Faltas com Alerta de Limite 75% |
| FE-024 | [#135](https://github.com/AlmanDMD/NEXA/issues/135) | Fechada | Criar Painel de Cadastro e Listagem de Atividades Práticas de Oficina |
| FE-025 | [#136](https://github.com/AlmanDMD/NEXA/issues/136) | Fechada | Desenvolver Componente de Registro Rápido de Conclusão Prática pelo Docente |
| FE-026 | [#137](https://github.com/AlmanDMD/NEXA/issues/137) | Fechada | Criar Modal de Avaliação por Rubricas de Habilidade Técnica (Tolerâncias/Acabamento) |
| FE-027 | [#138](https://github.com/AlmanDMD/NEXA/issues/138) | Fechada | Desenvolver Tela de Lançamento de Notas de Avaliações e Provas |
| FE-028 | [#139](https://github.com/AlmanDMD/NEXA/issues/139) | Fechada | Criar Visualizador de Médias e Histórico Parcial por Aluno e Turma |
| FE-029 | [#140](https://github.com/AlmanDMD/NEXA/issues/140) | Fechada | Implementar Filtros Avançados por Disciplina, Módulo e Período nas Tabelas |
| FE-030 | [#141](https://github.com/AlmanDMD/NEXA/issues/141) | Fechada | Testes Unitários de Componentes de Lançamento de Notas e Frequência |
| FE-031 | [#142](https://github.com/AlmanDMD/NEXA/issues/142) | Fechada | Desenvolver Dashboard do Professor: Visão Geral e Indicadores-Chave (KPIs) |
| FE-032 | [#143](https://github.com/AlmanDMD/NEXA/issues/143) | Fechada | Criar Card de Aluno em Risco Acadêmico com Motivo Explicável e Ação Rápida |
| FE-033 | [#144](https://github.com/AlmanDMD/NEXA/issues/144) | Fechada | Criar Gráfico de Evolução de Habilidades e Desempenho da Turma |
| FE-034 | [#145](https://github.com/AlmanDMD/NEXA/issues/145) | Fechada | Desenvolver Visão 360° do Aluno (Ficha Completa: Notas, Faltas e Habilidades) |
| FE-035 | [#146](https://github.com/AlmanDMD/NEXA/issues/146) | Fechada | Desenvolver Portal de Autonomia do Aluno (Visão Inicial do Estudante) |
| FE-036 | [#147](https://github.com/AlmanDMD/NEXA/issues/147) | Fechada | Criar Painel de Tarefas Pendentes, Concluídas e Atrasadas do Estudante |
| FE-037 | [#148](https://github.com/AlmanDMD/NEXA/issues/148) | Fechada | Desenvolver Visualização de Notas e Frequência do Próprio Aluno |
| FE-038 | [#149](https://github.com/AlmanDMD/NEXA/issues/149) | Fechada | Criar Gráfico Radar de Competências Técnicas do Aluno (Ex: Tornearia, Fresamento) |
| FE-039 | [#150](https://github.com/AlmanDMD/NEXA/issues/150) | Fechada | Desenvolver Linha do Tempo de Conquistas e Marcos Acadêmicos |
| FE-040 | [#151](https://github.com/AlmanDMD/NEXA/issues/151) | Fechada | Implementar Responsividade Mobile do Dashboard e Portal do Aluno |
| FE-041 | [#152](https://github.com/AlmanDMD/NEXA/issues/152) | Fechada | Desenvolver Interface de Autoavaliação de Domínio de Habilidades Práticas |
| FE-042 | [#153](https://github.com/AlmanDMD/NEXA/issues/153) | Fechada | Criar Componente Comparativo Visual: Autoavaliação vs Avaliação do Professor |
| FE-043 | [#154](https://github.com/AlmanDMD/NEXA/issues/154) | Fechada | Desenvolver Mural de Avisos da Turma com Filtro por Disciplina |
| FE-044 | [#155](https://github.com/AlmanDMD/NEXA/issues/155) | Fechada | Criar Interface para Aluno Solicitar Ajuda Pedagógica Confidencial |
| FE-045 | [#156](https://github.com/AlmanDMD/NEXA/issues/156) | Fechada | Criar Painel do Professor para Gerenciar e Responder Pedidos de Ajuda |
| FE-046 | [#157](https://github.com/AlmanDMD/NEXA/issues/157) | Fechada | Criar Interface Segura para Registro de Observações Pedagógicas Restritas |
| FE-047 | [#158](https://github.com/AlmanDMD/NEXA/issues/158) | Fechada | Desenvolver Painel de Gamificação e Conquistas (Badges) do Aluno |
| FE-048 | [#159](https://github.com/AlmanDMD/NEXA/issues/159) | Fechada | Desenvolver Central de Exportação de Relatórios da Turma (PDF / CSV) |
| FE-049 | [#160](https://github.com/AlmanDMD/NEXA/issues/160) | Fechada | Implementar Tratamento de Acessibilidade (Atalhos de Teclado e Leitor de Tela) |
| FE-050 | [#161](https://github.com/AlmanDMD/NEXA/issues/161) | Fechada | Implementar Suíte de Testes End-to-End (E2E) dos Fluxos Críticos com Playwright |

**Resumo por squad:** Front-end 50 fechadas / 0 abertas; Back-end 50 fechadas / 0 abertas; Banco de Dados 30 fechadas / 20 abertas; Documentação 15 fechadas / 5 abertas. Total: 145 fechadas e 25 abertas.

As issues abertas do Banco de Dados pertencem à squad responsável pela camada de persistência. As cinco issues abertas de Documentação ainda dependem de validação externa ou evidências de execução, conforme indicado no quadro de pendências.
### Pendências de documentação para encerramento

| Issue | Entrega já publicada | Evidência/ação ainda necessária |
|---|---|---|
| [DOC-010 — #71](https://github.com/AlmanDMD/NEXA/issues/71) | Guia de setup local em `docs/infra/setup-local.md`. | Outra pessoa deve executar o roteiro em máquina limpa e registrar o resultado. |
| [DOC-011 — #162](https://github.com/AlmanDMD/NEXA/issues/162) | README principal com badges, arquitetura, Quick Start, links documentais, branches e commits. | Inserir os cinco links diretos dos quadros GitHub Projects; atualmente o README aponta para a página geral da organização. |
| [DOC-016 — #167](https://github.com/AlmanDMD/NEXA/issues/167) | Plano de testes, matriz de cenários e comandos reproduzíveis. | Executar os testes e anexar logs/evidências reais por camada e integração. |
| [DOC-019 — #170](https://github.com/AlmanDMD/NEXA/issues/170) | Estrutura de slides, roteiro cronometrado, quatro pilares e FAQ técnico. | Montar/validar a apresentação final e ensaiar a demonstração com a equipe. |
| [DOC-020 — #171](https://github.com/AlmanDMD/NEXA/issues/171) | Relatório consolidado e matriz individual de 170 issues. | Confirmar evidências e aprovação final; 25 issues do backlog geral ainda aparecem abertas no GitHub. |

## 7. Qualidade e resultados

Os comandos de verificação documentados estão em [Plano estratégico de testes](../qualidade/plano-e-relatorio-testes.md). Até que as execuções sejam registradas com data, commit, ambiente, responsável e logs, não há base para declarar aprovação integral dos testes.

Campos obrigatórios para o fechamento:
- Resultado dos testes do back-end.
- Resultado de lint/build/testes do front-end.
- Resultado das validações do banco.
- Resultado de integração e cenários E2E.
- Falhas abertas, correções e evidências de reteste.

## 8. Segurança e privacidade

O projeto documenta autenticação JWT, refresh cookie HttpOnly, papéis de acesso, auditoria, anonimização e rotinas de backup. Consulte [DOC-017](../governanca/seguranca-lgpd-backup.md), [DB-048](../../BancoNexa/48-rotina-backup-restore-pg-dump.md) e [DB-049](../../BancoNexa/49-politicas-retencao-anonimizacao-lgpd.md).

A documentação técnica não substitui revisão jurídica nem comprova conformidade plena com a LGPD. Bases legais, avisos, papéis de controlador/operador, prazos de retenção e processo de incidentes precisam de aprovação institucional.

## 9. Limitações e melhorias futuras

- Validar integração completa entre front-end, API e banco em ambiente controlado.
- Automatizar e evidenciar testes de ponta a ponta reais.
- Revisar a sincronização entre SQLAlchemy, Prisma e migrations.
- Validar acessibilidade e usabilidade com usuários representativos.
- Aprovar e testar RPO/RTO e processo de recuperação.
- Consolidar matriz de rastreabilidade card a card com evidências.
- Realizar revisão de segurança e privacidade antes de uso com dados reais.

## 10. Checklist de encerramento

- [ ] Todos os documentos DOC-001 a DOC-019 revisados e aprovados.
- [ ] Os 170 cards vinculados a evidências individuais.
- [ ] Testes de banco, back-end, front-end e integração executados.
- [ ] Falhas críticas corrigidas ou formalmente aceitas.
- [ ] Backup restaurado em ambiente de teste.
- [ ] RPO/RTO aprovados e demonstrados.
- [ ] Segurança, privacidade e retenção aprovadas pela instituição.
- [ ] Apresentação ensaiada e demonstração validada.
- [ ] Relatório final revisado pela equipe e pelo orientador.

**Conclusão:** o NEXA possui uma estrutura documental e técnica organizada para apoiar o acompanhamento acadêmico. A conclusão formal do projeto depende da validação das funcionalidades, da execução dos testes e da aprovação das evidências pelas equipes responsáveis.
