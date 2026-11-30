# 🔌 Especificação Completa da API REST (OpenAPI / Swagger) — Sistema NEXA

> **ID do Card**: `DOC-013` | **Epic**: `EPIC-10: Relatórios, Governança de Dados & Qualidade`  
> **Sprint / Lote**: `Lote 3 (S3)` | **Prioridade**: `P0` | **Estimativa**: `3 SP`  
> **Rastreabilidade**: ⬅️ Anterior: [`DOC-012` — Variáveis de Ambiente](../infra/guia-variaveis-ambiente.md) | ➡️ Próximo: [`DOC-014` — Manual do Professor](../manuais/manual-professor.md)  
> **Contratos JSON Sincronizados**: [`docs/api/openapi.json`](./openapi.json) · [`docs/api/openapi-spec.json`](./openapi-spec.json) (`BE-050`)  
> **Última Revisão**: Novembro/2026

---

## 📌 Sumário

1. [Visão Geral, Autenticação e Swagger Interativo (`/docs`)](#1-visão-geral-autenticação-e-swagger-interativo-docs)
2. [Códigos de Erro HTTP Padronizados](#2-códigos-de-erro-http-padronizados)
3. [Catálogo Completo de Endpoints por Domínio (69 Operações OpenAPI)](#3-catálogo-completo-de-endpoints-por-domínio-69-operações-openapi)
4. [Matriz Consolidada de Permissões RBAC por Rota](#4-matriz-consolidada-de-permissões-rbac-por-rota)
5. [Exemplos de Requisição e Resposta](#5-exemplos-de-requisição-e-resposta)

---

## 1. Visão Geral, Autenticação e Swagger Interativo (`/docs`)

- **Título OpenAPI**: `NEXA — Plataforma de Gestão Pedagógica e Acompanhamento 360° (SENAI)`
- **Versão**: `0.1.0` (OpenAPI `3.1.0`)
- **Interfaces Interativas**:
  - **Swagger UI**: `GET /docs` (suporte nativo a OAuth2 Password em `/api/v1/auth/login` e Bearer JWT)
  - **ReDoc**: `GET /redoc`
  - **Schema OpenAPI Live**: `GET /openapi.json`
- **Mecanismo de Autenticação**:
  - Header `Authorization: Bearer <access_token>` (JWT HS256, validade de 15 minutos).
  - Cookie `HttpOnly` `refresh_token` (validade de 7 dias, com rotação automática em `/api/v1/auth/refresh`).

---

## 2. Códigos de Erro HTTP Padronizados

Todos os erros passam por `backend/app/core/exception_handlers.py`, retornando payload estruturado:

| Código HTTP | Significado | Causas Típicas no NEXA |
|:---:|---|---|
| **`400`** | Bad Request | Parâmetro de negócio inválido ou formato incorreto |
| **`401`** | Unauthorized | Token JWT ausente, expirado, assinatura inválida ou refresh token revogado |
| **`403`** | Forbidden | Papel RBAC sem permissão ou tentativa de acessar turma/aluno não autorizado |
| **`404`** | Not Found | Recurso (curso, turma, aluno, aula, alerta, chamado) inexistente |
| **`409`** | Conflict | Conflito de unicidade (e-mail, código, matrícula duplicada), lotação esgotada ou turma fechada (`DB-029`) |
| **`422`** | Unprocessable Entity | Falha de validação de schema Pydantic v2 (campos obrigatórios, faixa `1..5`, UUID inválido) |

---

## 3. Catálogo Completo de Endpoints por Domínio (69 Operações OpenAPI)

### Tag: `Auth` (5 operações)

| Método | Caminho | Objetivo | Request Body | Resposta (`HTTP`) | Autorização (`RBAC`) |
|:---:|---|---|---|---|---|
| `POST` | `/api/v1/auth/login` | Autenticar usuário e emitir JWT + Refresh Cookie | `LoginRequestSchema` | `200` (`TokenResponseSchema`) | Público / Sessão |
| `POST` | `/api/v1/auth/logout` | Encerrar sessão do usuário e invalidar refresh token | — | `200` (`LogoutResponseSchema`) | Público / Sessão |
| `GET` | `/api/v1/auth/me` | Consultar dados do usuário autenticado atual | — | `200` (`UserMeResponse`) | ADMIN, COORDINATOR, TEACHER, STUDENT |
| `POST` | `/api/v1/auth/refresh` | Renovar sessão e rotacionar Refresh Token | — | `200` (`RefreshTokenResponseSchema`) | Público / Sessão |
| `POST` | `/api/v1/auth/register` | Registrar novo usuário | `UserCreateSchema` | `201` (`UserResponseSchema`) | Público / Sessão |

### Tag: `Academic` (23 operações)

| Método | Caminho | Objetivo | Request Body | Resposta (`HTTP`) | Autorização (`RBAC`) |
|:---:|---|---|---|---|---|
| `GET` | `/api/v1/classes` | Listar turmas acadêmicas com filtros por curso, período letivo e turno | — | `200` (`AcademicClassPaginatedResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `POST` | `/api/v1/classes` | Criar nova turma acadêmica vinculada a curso técnico | `AcademicClassCreateSchema` | `201` (`AcademicClassResponseSchema`) | ADMIN, COORDINATOR |
| `GET` | `/api/v1/classes/{class_id}` | Consultar detalhes de turma acadêmica com curso e contagem de matriculados | — | `200` (`AcademicClassResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `PATCH` | `/api/v1/classes/{class_id}/status` | Atualizar status do ciclo de vida da turma acadêmica | `AcademicClassStatusUpdateSchema` | `200` (`AcademicClassResponseSchema`) | ADMIN, COORDINATOR |
| `GET` | `/api/v1/classes/{class_id}/students` | Consultar lista de estudantes matriculados na turma ordenada alfabeticamente | — | `200` (`ClassStudentsResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `GET` | `/api/v1/competencies` | Listar catálogo de competências técnicas com busca e filtro por categoria | — | `200` (`CompetencyPaginatedResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `POST` | `/api/v1/competencies` | Cadastrar nova competência ou habilidade técnica no catálogo SENAI | `CompetencyCreateSchema` | `201` (`CompetencyResponseSchema`) | ADMIN, COORDINATOR |
| `GET` | `/api/v1/courses` | Listar cursos técnicos com paginação e busca | — | `200` (`CoursePaginatedResponseSchema`) | ADMIN, COORDINATOR |
| `POST` | `/api/v1/courses` | Cadastrar novo curso técnico SENAI | `CourseCreateSchema` | `201` (`CourseResponseSchema`) | ADMIN, COORDINATOR |
| `GET` | `/api/v1/courses/{course_id}` | Consultar detalhes de curso técnico por ID | — | `200` (`CourseResponseSchema`) | ADMIN, COORDINATOR |
| `PUT` | `/api/v1/courses/{course_id}` | Atualizar dados de curso técnico | `CourseUpdateSchema` | `200` (`CourseResponseSchema`) | ADMIN, COORDINATOR |
| `DELETE` | `/api/v1/courses/{course_id}` | Desativar logicamente curso técnico (soft delete) | — | `200` (`CourseResponseSchema`) | ADMIN, COORDINATOR |
| `POST` | `/api/v1/enrollments` | Matricular estudante em turma acadêmica com validação atômica de vagas | `EnrollmentCreateSchema` | `201` (`EnrollmentResponseSchema`) | ADMIN, COORDINATOR |
| `PATCH` | `/api/v1/enrollments/{enrollment_id}/status` | Alterar status da matrícula do estudante com registro em log de auditoria | `EnrollmentStatusUpdateSchema` | `200` (`EnrollmentResponseSchema`) | ADMIN, COORDINATOR |
| `POST` | `/api/v1/modules` | Cadastrar novo módulo de aprendizagem prática vinculado a disciplina | `LearningModuleCreateSchema` | `201` (`LearningModuleResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `POST` | `/api/v1/modules/{module_id}/competencies` | Vincular competência técnica a módulo prático com peso e nível requerido | `ModuleCompetencyCreateSchema` | `201` (`ModuleCompetencyResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `GET` | `/api/v1/modules/{module_id}/competencies` | Consultar detalhes agregados de competências associadas a um módulo prático | — | `200` (`ModuleCompetenciesAggregatedResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `GET` | `/api/v1/subjects` | Listar disciplinas técnicas com filtro por curso e status ativo | — | `200` (`SubjectPaginatedResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `POST` | `/api/v1/subjects` | Cadastrar nova disciplina do currículo técnico | `SubjectCreateSchema` | `201` (`SubjectResponseSchema`) | ADMIN, COORDINATOR |
| `GET` | `/api/v1/subjects/{subject_id}` | Consultar detalhes de disciplina técnica por ID | — | `200` (`SubjectResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `PUT` | `/api/v1/subjects/{subject_id}` | Atualizar dados de disciplina técnica | `SubjectUpdateSchema` | `200` (`SubjectResponseSchema`) | ADMIN, COORDINATOR |
| `GET` | `/api/v1/subjects/{subject_id}/modules` | Listar módulos práticos de uma disciplina em ordem didática | — | `200` (`LearningModulePaginatedResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `POST` | `/api/v1/teacher-assignments` | Alocar docente em disciplina técnica e turma acadêmica | `TeacherAssignmentCreateSchema` | `201` (`TeacherAssignmentResponseSchema`) | ADMIN, COORDINATOR |

### Tag: `Diary` (9 operações)

| Método | Caminho | Objetivo | Request Body | Resposta (`HTTP`) | Autorização (`RBAC`) |
|:---:|---|---|---|---|---|
| `POST` | `/api/v1/assessments` | Cadastrar prova, microavaliação formativa ou projeto na turma e disciplina | `AcademicAssessmentCreateSchema` | `201` (`AcademicAssessmentResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `GET` | `/api/v1/assessments` | Listar avaliações formativas e provas ordenadas por data de aplicação | — | `200` (`AcademicAssessmentPaginatedResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `POST` | `/api/v1/assessments/{assessment_id}/grades` | Lançar notas e recuperações de avaliação formativa em lote com auditoria de retificações | `BatchStudentGradesRequestSchema` | `200` (`BatchStudentGradesResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `POST` | `/api/v1/classes/{class_id}/calculate-averages` | Calcular e consolidar médias ponderadas da turma atualizando final_grade em enrollments | — | `200` (`ClassGradesSummaryResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `GET` | `/api/v1/classes/{class_id}/grades-summary` | Consultar boletim consolidado de médias por aluno, disciplina e módulo da turma | — | `200` (`ClassGradesSummaryResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `GET` | `/api/v1/classes/{class_id}/lessons` | Consultar diário de bordo de aulas ministradas de uma turma | — | `200` (`ClassLessonPaginatedResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `POST` | `/api/v1/lessons` | Registrar aula ministrada no diário de classe e pré-inicializar chamada | `ClassLessonCreateSchema` | `201` (`ClassLessonResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `POST` | `/api/v1/lessons/{lesson_id}/attendance` | Registrar chamada rápida em lote e recalcular frequência na matrícula | `BatchAttendanceRequestSchema` | `200` (`BatchAttendanceResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `GET` | `/api/v1/students/{student_id}/attendance` | Consultar extrato consolidado de frequência do estudante por disciplina e módulo prático | — | `200` (`StudentConsolidatedAttendanceResponseSchema`) | ADMIN, COORDINATOR, TEACHER, STUDENT |

### Tag: `PracticalTasks` (4 operações)

| Método | Caminho | Objetivo | Request Body | Resposta (`HTTP`) | Autorização (`RBAC`) |
|:---:|---|---|---|---|---|
| `GET` | `/api/v1/modules/{module_id}/practical-tasks` | Listar atividades práticas e rubricas vinculadas a um módulo prático | — | `200` (`PracticalTaskPaginatedResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `POST` | `/api/v1/practical-tasks` | Cadastrar atividade prática de oficina com rubricas e gerar entregas pendentes | `PracticalTaskCreateSchema` | `201` (`PracticalTaskResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `GET` | `/api/v1/students/{student_id}/pending-tasks` | Listar tarefas práticas pendentes, em atraso e concluídas de um estudante | — | `200` (`StudentPendingTasksResponseSchema`) | ADMIN, COORDINATOR, TEACHER, STUDENT |
| `POST` | `/api/v1/tasks/{task_id}/evaluations` | Registrar conclusão e avaliação por rubricas de atividade prática pelo docente | `TaskEvaluationRequestSchema` | `200` (`TaskEvaluationResponseSchema`) | Autenticado |

### Tag: `Dashboard` (7 operações)

| Método | Caminho | Objetivo | Request Body | Resposta (`HTTP`) | Autorização (`RBAC`) |
|:---:|---|---|---|---|---|
| `GET` | `/api/v1/alerts/{id}/history` | Consultar histórico de intervenções pedagógicas de um alerta acadêmico | — | `200` (`Response Get Academic Alert History Api V1 Alerts  Id  History Get`) | ADMIN, COORDINATOR, TEACHER |
| `PATCH` | `/api/v1/alerts/{id}/resolve` | Assumir acompanhamento (ACKNOWLEDGED) ou encerrar (RESOLVED) alerta acadêmico com auditoria | `AcademicAlertResolveRequestSchema` | `200` (`AcademicAlertResolutionResponseSchema`) | Autenticado |
| `GET` | `/api/v1/dashboard/student/me` | Consultar Portal de Autonomia do Aluno com progresso, notas, frequência, radar e linha do tempo | — | `200` (`StudentPortalDashboardResponseSchema`) | STUDENT |
| `GET` | `/api/v1/dashboard/teacher/at-risk` | Listar alunos em risco acadêmico com justificativa explicável e ação pedagógica sugerida | — | `200` (`AtRiskStudentsPaginatedResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `GET` | `/api/v1/dashboard/teacher/classes/{class_id}` | Consultar Dashboard Híbrido do Professor com KPIs, evolução modular e lista da turma | — | `200` (`TeacherClassDashboardResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `POST` | `/api/v1/dashboard/teacher/classes/{class_id}/evaluate-risk` | Executar Motor Explicável de Identificação Precoce de Risco Acadêmico na turma | — | `200` (`ClassRiskEvaluationResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `GET` | `/api/v1/students/{student_id}/360` | Consultar Ficha 360° completa do estudante (notas, faltas, oficinas, competências e alertas) | — | `200` (`Student360OverviewResponseSchema`) | ADMIN, COORDINATOR, TEACHER |

### Tag: `Diagnostics` (6 operações)

| Método | Caminho | Objetivo | Request Body | Resposta (`HTTP`) | Autorização (`RBAC`) |
|:---:|---|---|---|---|---|
| `POST` | `/api/v1/classes/{class_id}/diagnostics/evaluate` | Executar motor de cruzamento diagnóstico (Autoavaliação vs. Avaliação Prática do Docente) para a turma | — | `200` (`DiagnosticEngineEvaluationResponseSchema`) | Autenticado |
| `GET` | `/api/v1/classes/{class_id}/self-assessments/forms` | Listar questionários de autoavaliação da turma com competências do módulo e escala de 1 a 5 | — | `200` (`ClassSelfAssessmentFormsListResponseSchema`) | ADMIN, COORDINATOR, TEACHER, STUDENT |
| `GET` | `/api/v1/diagnostics/discrepancies` | Consultar mapa comparativo de discrepâncias entre autoavaliação e avaliações práticas (BE-038) | — | `200` (`DiagnosticDiscrepanciesListResponseSchema`) | ADMIN, COORDINATOR, TEACHER, STUDENT |
| `POST` | `/api/v1/self-assessments/forms` | Cadastrar e ativar questionário de autoavaliação de competências de um módulo prático | `SelfAssessmentFormCreateSchema` | `201` (`SelfAssessmentFormResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `PATCH` | `/api/v1/self-assessments/forms/{form_id}` | Reabrir prazo ou atualizar janela e status de questionário de autoavaliação | `SelfAssessmentFormUpdateWindowSchema` | `200` (`SelfAssessmentFormResponseSchema`) | Autenticado |
| `POST` | `/api/v1/self-assessments/submit` | Submeter respostas de autoavaliação de habilidades práticas pelo estudante autenticado | `StudentSelfAssessmentSubmitRequestSchema` | `201` (`StudentSelfAssessmentSubmitResponseSchema`) | STUDENT |

### Tag: `Communication` (11 operações)

| Método | Caminho | Objetivo | Request Body | Resposta (`HTTP`) | Autorização (`RBAC`) |
|:---:|---|---|---|---|---|
| `GET` | `/api/v1/announcements` | Consultar mural de avisos das turmas com filtros e paginação | — | `200` (`ClassAnnouncementPaginatedResponseSchema`) | ADMIN, COORDINATOR, TEACHER, STUDENT |
| `POST` | `/api/v1/announcements` | Publicar aviso oficial no mural da turma ou disciplina | `ClassAnnouncementCreateSchema` | `201` (`ClassAnnouncementResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `PATCH` | `/api/v1/announcements/{id}` | Editar conteúdo, prioridade ou fixação de aviso oficial no mural | `ClassAnnouncementUpdateSchema` | `200` (`ClassAnnouncementResponseSchema`) | ADMIN, COORDINATOR, TEACHER |
| `DELETE` | `/api/v1/announcements/{id}` | Remover aviso oficial do mural da turma | — | `204` | ADMIN, COORDINATOR, TEACHER |
| `POST` | `/api/v1/help-requests` | Abrir solicitação confidencial de apoio pedagógico ou mentoria pelo estudante | `HelpRequestCreateSchema` | `201` (`HelpRequestResponseSchema`) | STUDENT |
| `GET` | `/api/v1/help-requests` | Listar solicitações de apoio com proteção estrita de confidencialidade | — | `200` (`HelpRequestPaginatedResponseSchema`) | ADMIN, COORDINATOR, TEACHER, STUDENT |
| `GET` | `/api/v1/help-requests/{id}` | Visualizar chamado confidencial de apoio e confirmar leitura das mensagens | — | `200` (`HelpRequestResponseSchema`) | ADMIN, COORDINATOR, TEACHER, STUDENT |
| `PATCH` | `/api/v1/help-requests/{id}` | Atualizar status de atendimento ou encerrar solicitação de apoio com resumo de resolução | `HelpRequestUpdateSchema` | `200` (`HelpRequestResponseSchema`) | ADMIN, COORDINATOR, TEACHER, STUDENT |
| `POST` | `/api/v1/help-requests/{id}/messages` | Enviar mensagem interna no chamado de apoio com atualização de leitura | `HelpRequestMessageCreateSchema` | `201` (`HelpRequestResponseSchema`) | ADMIN, COORDINATOR, TEACHER, STUDENT |
| `POST` | `/api/v1/pedagogical-notes` | Registrar observação pedagógica restrita e criptografada (Fernet / AES-256) | `PedagogicalNoteCreateSchema` | `201` (`PedagogicalNoteResponseSchema`) | ADMIN, COORDINATOR, TEACHER (escopo) |
| `GET` | `/api/v1/students/{id}/pedagogical-notes` | Consultar observações pedagógicas restritas de um estudante filtradas por visibility_scope | — | `200` (`PedagogicalNotePaginatedResponseSchema`) | ADMIN, COORDINATOR, TEACHER (escopo) |

### Tag: `Gamification` (1 operações)

| Método | Caminho | Objetivo | Request Body | Resposta (`HTTP`) | Autorização (`RBAC`) |
|:---:|---|---|---|---|---|
| `GET` | `/api/v1/gamification/badges` | Consultar insígnias conquistadas, próximas conquistas, nível atual de habilidade e critérios transparentes de XP | — | `200` (`StudentGamificationOverviewResponseSchema`) | STUDENT |

### Tag: `Reports` (2 operações)

| Método | Caminho | Objetivo | Request Body | Resposta (`HTTP`) | Autorização (`RBAC`) |
|:---:|---|---|---|---|---|
| `GET` | `/api/v1/admin/audit-logs` | Listar log de auditoria de ações sensíveis com paginação e filtros | — | `200` (`AuditLogPaginatedResponseSchema`) | ADMIN, COORDINATOR |
| `GET` | `/api/v1/reports/performance` | Exportar relatório consolidado de desempenho da turma (CSV ou JSON) | — | `200` | ADMIN, COORDINATOR, TEACHER |

### Tag: `Health` (1 operações)

| Método | Caminho | Objetivo | Request Body | Resposta (`HTTP`) | Autorização (`RBAC`) |
|:---:|---|---|---|---|---|
| `GET` | `/health` | Health Check | — | `200` (`HealthResponse`) | Público / Sessão |

---

## 4. Matriz Consolidada de Permissões RBAC por Rota

| Método | Rota | `ADMIN` | `COORDINATOR` | `TEACHER` | `STUDENT` |
|:---:|---|:---:|:---:|:---:|:---:|
| `GET` | `/api/v1/admin/audit-logs` | ✅ | ✅ | ❌ | ❌ |
| `GET` | `/api/v1/alerts/{id}/history` | ✅ | ✅ | ✅ | ❌ |
| `PATCH` | `/api/v1/alerts/{id}/resolve` | ✅ | ✅ | ✅ | ✅ |
| `GET` | `/api/v1/announcements` | ✅ | ✅ | ✅ | ✅ |
| `POST` | `/api/v1/announcements` | ✅ | ✅ | ✅ | ❌ |
| `PATCH` | `/api/v1/announcements/{id}` | ✅ | ✅ | ✅ | ❌ |
| `DELETE` | `/api/v1/announcements/{id}` | ✅ | ✅ | ✅ | ❌ |
| `POST` | `/api/v1/assessments` | ✅ | ✅ | ✅ | ❌ |
| `GET` | `/api/v1/assessments` | ✅ | ✅ | ✅ | ❌ |
| `POST` | `/api/v1/assessments/{assessment_id}/grades` | ✅ | ✅ | ✅ | ❌ |
| `POST` | `/api/v1/auth/login` | 🌐 Público | 🌐 Público | 🌐 Público | 🌐 Público |
| `POST` | `/api/v1/auth/logout` | 🌐 Público | 🌐 Público | 🌐 Público | 🌐 Público |
| `GET` | `/api/v1/auth/me` | ✅ | ✅ | ✅ | ✅ |
| `POST` | `/api/v1/auth/refresh` | 🌐 Público | 🌐 Público | 🌐 Público | 🌐 Público |
| `POST` | `/api/v1/auth/register` | 🌐 Público | 🌐 Público | 🌐 Público | 🌐 Público |
| `GET` | `/api/v1/classes` | ✅ | ✅ | ✅ | ❌ |
| `POST` | `/api/v1/classes` | ✅ | ✅ | ❌ | ❌ |
| `GET` | `/api/v1/classes/{class_id}` | ✅ | ✅ | ✅ | ❌ |
| `POST` | `/api/v1/classes/{class_id}/calculate-averages` | ✅ | ✅ | ✅ | ❌ |
| `POST` | `/api/v1/classes/{class_id}/diagnostics/evaluate` | ✅ | ✅ | ✅ | ✅ |
| `GET` | `/api/v1/classes/{class_id}/grades-summary` | ✅ | ✅ | ✅ | ❌ |
| `GET` | `/api/v1/classes/{class_id}/lessons` | ✅ | ✅ | ✅ | ❌ |
| `GET` | `/api/v1/classes/{class_id}/self-assessments/forms` | ✅ | ✅ | ✅ | ✅ |
| `PATCH` | `/api/v1/classes/{class_id}/status` | ✅ | ✅ | ❌ | ❌ |
| `GET` | `/api/v1/classes/{class_id}/students` | ✅ | ✅ | ✅ | ❌ |
| `GET` | `/api/v1/competencies` | ✅ | ✅ | ✅ | ❌ |
| `POST` | `/api/v1/competencies` | ✅ | ✅ | ❌ | ❌ |
| `GET` | `/api/v1/courses` | ✅ | ✅ | ❌ | ❌ |
| `POST` | `/api/v1/courses` | ✅ | ✅ | ❌ | ❌ |
| `GET` | `/api/v1/courses/{course_id}` | ✅ | ✅ | ❌ | ❌ |
| `PUT` | `/api/v1/courses/{course_id}` | ✅ | ✅ | ❌ | ❌ |
| `DELETE` | `/api/v1/courses/{course_id}` | ✅ | ✅ | ❌ | ❌ |
| `GET` | `/api/v1/dashboard/student/me` | ❌ | ❌ | ❌ | ✅ |
| `GET` | `/api/v1/dashboard/teacher/at-risk` | ✅ | ✅ | ✅ | ❌ |
| `GET` | `/api/v1/dashboard/teacher/classes/{class_id}` | ✅ | ✅ | ✅ | ❌ |
| `POST` | `/api/v1/dashboard/teacher/classes/{class_id}/evaluate-risk` | ✅ | ✅ | ✅ | ❌ |
| `GET` | `/api/v1/diagnostics/discrepancies` | ✅ | ✅ | ✅ | ✅ |
| `POST` | `/api/v1/enrollments` | ✅ | ✅ | ❌ | ❌ |
| `PATCH` | `/api/v1/enrollments/{enrollment_id}/status` | ✅ | ✅ | ❌ | ❌ |
| `GET` | `/api/v1/gamification/badges` | ❌ | ❌ | ❌ | ✅ |
| `POST` | `/api/v1/help-requests` | ❌ | ❌ | ❌ | ✅ |
| `GET` | `/api/v1/help-requests` | ✅ | ✅ | ✅ | ✅ |
| `GET` | `/api/v1/help-requests/{id}` | ✅ | ✅ | ✅ | ✅ |
| `PATCH` | `/api/v1/help-requests/{id}` | ✅ | ✅ | ✅ | ✅ |
| `POST` | `/api/v1/help-requests/{id}/messages` | ✅ | ✅ | ✅ | ✅ |
| `POST` | `/api/v1/lessons` | ✅ | ✅ | ✅ | ❌ |
| `POST` | `/api/v1/lessons/{lesson_id}/attendance` | ✅ | ✅ | ✅ | ❌ |
| `POST` | `/api/v1/modules` | ✅ | ✅ | ✅ | ❌ |
| `POST` | `/api/v1/modules/{module_id}/competencies` | ✅ | ✅ | ✅ | ❌ |
| `GET` | `/api/v1/modules/{module_id}/competencies` | ✅ | ✅ | ✅ | ❌ |
| `GET` | `/api/v1/modules/{module_id}/practical-tasks` | ✅ | ✅ | ✅ | ❌ |
| `POST` | `/api/v1/pedagogical-notes` | ✅ | ✅ | ✅ | ❌ |
| `POST` | `/api/v1/practical-tasks` | ✅ | ✅ | ✅ | ❌ |
| `GET` | `/api/v1/reports/performance` | ✅ | ✅ | ✅ | ❌ |
| `POST` | `/api/v1/self-assessments/forms` | ✅ | ✅ | ✅ | ❌ |
| `PATCH` | `/api/v1/self-assessments/forms/{form_id}` | ✅ | ✅ | ✅ | ✅ |
| `POST` | `/api/v1/self-assessments/submit` | ❌ | ❌ | ❌ | ✅ |
| `GET` | `/api/v1/students/{id}/pedagogical-notes` | ✅ | ✅ | ✅ | ❌ |
| `GET` | `/api/v1/students/{student_id}/360` | ✅ | ✅ | ✅ | ❌ |
| `GET` | `/api/v1/students/{student_id}/attendance` | ✅ | ✅ | ✅ | ✅ |
| `GET` | `/api/v1/students/{student_id}/pending-tasks` | ✅ | ✅ | ✅ | ✅ |
| `GET` | `/api/v1/subjects` | ✅ | ✅ | ✅ | ❌ |
| `POST` | `/api/v1/subjects` | ✅ | ✅ | ❌ | ❌ |
| `GET` | `/api/v1/subjects/{subject_id}` | ✅ | ✅ | ✅ | ❌ |
| `PUT` | `/api/v1/subjects/{subject_id}` | ✅ | ✅ | ❌ | ❌ |
| `GET` | `/api/v1/subjects/{subject_id}/modules` | ✅ | ✅ | ✅ | ❌ |
| `POST` | `/api/v1/tasks/{task_id}/evaluations` | ✅ | ✅ | ✅ | ✅ |
| `POST` | `/api/v1/teacher-assignments` | ✅ | ✅ | ❌ | ❌ |
| `GET` | `/health` | 🌐 Público | 🌐 Público | 🌐 Público | 🌐 Público |

---

## 5. Exemplos de Requisição e Resposta

### 5.1. Autenticação (`POST /api/v1/auth/login`)
```json
// Request
{
  "email": "professor@senai.br",
  "password": "SenhaSegura@2026"
}
```
```json
// Response 200 OK (+ Set-Cookie: refresh_token=...; HttpOnly; SameSite=lax)
{
  "access_token": "eyJhbGciOiJIUzI1NiIs...",
  "token_type": "bearer",
  "expires_in": 900,
  "user": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "email": "professor@senai.br",
    "role": "TEACHER",
    "full_name": "Carlos Eduardo"
  }
}
```

### 5.2. Motor de Risco Explicável (`POST /api/v1/dashboard/teacher/classes/{class_id}/evaluate-risk`)
```json
// Response 200 OK (trecho representativo)
{
  "class_id": "550e8400-e29b-41d4-a716-446655440111",
  "students_evaluated": 28,
  "alerts_created": 3,
  "ethical_disclaimer": "Indicador de atenção pedagógica (não constitui reprovação automática)."
}
```

### 5.3. Resposta de Erro Padronizada (`403 Forbidden`)
```json
{
  "detail": "Acesso restrito: estudantes não possuem permissão para consultar observações pedagógicas."
}
```

---

*Documento elaborado pela Squad de Documentação — Projeto Integrador SENAI.*  
*Referência: DOC-013 | Epic: EPIC-10 | Sprint S3 | Issue #164*