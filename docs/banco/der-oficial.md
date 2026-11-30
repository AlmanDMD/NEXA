# 🗄️ Diagrama Entidade-Relacionamento (DER) Oficial — Sistema NEXA

> **ID do Card**: `DOC-008` | **Epic**: `EPIC-01: Autenticação, Perfis (RBAC) & Segurança`  
> **Sprint / Lote**: `Lote 2 (S2)` | **Prioridade**: `P0` | **Estimativa**: `3 SP`  
> **Rastreabilidade**: ⬅️ Anterior: [`DOC-007` — Arquitetura C4](../diagramas/arquitetura-c4.md) | ➡️ Próximo: [`DOC-009` — Dicionário de Dados](./dicionario-dados.md)  
> **Desbloqueia**: `DOC-009`, `DOC-020`  
> **Última Revisão**: Novembro/2026

---

## 📌 Sumário

1. [Visão Geral do Modelo Relacional 3FN (33 Tabelas)](#1-visão-geral-do-modelo-relacional-3fn-33-tabelas)
2. [DER Domínio 1 — Identidade, RBAC, Sessões e Auditoria](#2-der-domínio-1--identidade-rbac-sessões-e-auditoria)
3. [DER Domínio 2 — Estrutura Curricular SENAI e Matrículas](#3-der-domínio-2--estrutura-curricular-senai-e-matrículas)
4. [DER Domínio 3 — Diário de Classe, Frequência, Oficina Prática e Notas](#4-der-domínio-3--diário-de-classe-frequência-oficina-prática-e-notas)
5. [DER Domínio 4 — Autoavaliação, Diagnósticos, Comunicação, Gamificação e Views](#5-der-domínio-4--autoavaliação-diagnósticos-comunicação-gamificação-e-views)
6. [Matriz Completa de Relacionamentos e Chaves Estrangeiras (`FKs`)](#6-matriz-completa-de-relacionamentos-e-chaves-estrangeiras-fks)

---

## 1. Visão Geral do Modelo Relacional 3FN (33 Tabelas)

O banco de dados do NEXA roda em **PostgreSQL 16** (orquestrado por Docker e sincronizado 1:1 com `prisma/schema.prisma`), utilizando chaves primárias **`UUID v4`**, **18 tipos enumerados nativos**, **3 views analíticas** e **Row-Level Security (RLS)** nas 4 tabelas sensíveis (`student_self_assessments`, `help_requests`, `pedagogical_notes`, `chat_messages`).

> Para detalhamento completo de colunas, tipos SQL, CHECK constraints e índices de todas as 33 tabelas, consulte [`DOC-009` — Dicionário de Dados Completo](./dicionario-dados.md).

---

## 2. DER Domínio 1 — Identidade, RBAC, Sessões e Auditoria

```mermaid
erDiagram
    users ||--|| user_profiles : "1:1 isola PII (LGPD)"
    users ||--o{ auth_sessions : "1:N mantém sessões JWT"
    users ||--o{ audit_logs : "1:N gera trilha"

    users {
        uuid id PK
        varchar email UK
        varchar password_hash
        user_role_enum role
        boolean is_active
    }
    user_profiles {
        uuid id PK
        uuid user_id FK,UK
        varchar full_name
        varchar registration_number UK
        varchar phone
    }
    auth_sessions {
        uuid id PK
        uuid user_id FK
        varchar refresh_token_hash UK
        timestamptz expires_at
        boolean is_revoked
    }
    audit_logs {
        uuid id PK
        uuid user_id FK
        varchar action
        varchar entity
        jsonb old_values
        jsonb new_values
    }
    schema_migrations {
        varchar version PK
        varchar checksum_sha256
        timestamptz applied_at
    }
```

---

## 3. DER Domínio 2 — Estrutura Curricular SENAI e Matrículas

```mermaid
erDiagram
    courses ||--o{ classes : "1:N possui"
    courses ||--o{ subjects : "1:N compõe matriz"
    subjects ||--o{ learning_modules : "1:N divide em módulos"
    learning_modules ||--o{ module_competencies : "N:M requer"
    competencies ||--o{ module_competencies : "N:M vincula"
    users ||--o{ enrollments : "1:N matricula-se"
    classes ||--o{ enrollments : "1:N recebe alunos"
    users ||--o{ teacher_assignments : "1:N leciona"
    classes ||--o{ teacher_assignments : "1:N turma"
    subjects ||--o{ teacher_assignments : "1:N disciplina"

    courses {
        uuid id PK
        varchar code UK
        varchar name
        int total_hours
    }
    classes {
        uuid id PK
        uuid course_id FK
        varchar code
        varchar period
        shift_enum shift
        class_status_enum status
    }
    subjects {
        uuid id PK
        uuid course_id FK
        varchar code
        varchar name
        int workload_hours
    }
    learning_modules {
        uuid id PK
        uuid subject_id FK
        varchar title
        int order_index
        decimal passing_score
    }
    competencies {
        uuid id PK
        varchar code UK
        varchar title
        competency_category_enum category
    }
    module_competencies {
        uuid module_id PK,FK
        uuid competency_id PK,FK
        decimal weight
        int required_level
    }
    enrollments {
        uuid id PK
        uuid student_id FK
        uuid class_id FK
        enrollment_status_enum status
        decimal final_grade
        decimal attendance_rate
    }
    teacher_assignments {
        uuid id PK
        uuid teacher_id FK
        uuid class_id FK
        uuid subject_id FK
        boolean is_main_teacher
    }
```

---

## 4. DER Domínio 3 — Diário de Classe, Frequência, Oficina Prática e Notas

```mermaid
erDiagram
    classes ||--o{ class_lessons : "1:N realiza"
    subjects ||--o{ class_lessons : "1:N disciplina"
    learning_modules ||--o{ class_lessons : "0..N módulo"
    class_lessons ||--o{ attendance_records : "1:N registra chamada"
    enrollments ||--o{ attendance_records : "1:N presença"
    classes ||--o{ practical_tasks : "1:N aplica oficina"
    learning_modules ||--o{ practical_tasks : "1:N módulo"
    practical_tasks ||--o{ task_criteria : "1:N rubricas"
    competencies ||--o{ task_criteria : "1:N avalia competência"
    practical_tasks ||--o{ task_submissions : "1:N entregas"
    enrollments ||--o{ task_submissions : "1:N aluno entrega"
    task_submissions ||--o{ submission_evaluations : "1:N avaliada por rubrica"
    task_criteria ||--o{ submission_evaluations : "1:N critério"
    classes ||--o{ academic_assessments : "1:N avaliações"
    academic_assessments ||--o{ student_grades : "1:N notas"
    enrollments ||--o{ student_grades : "1:N notas matricula"

    class_lessons {
        uuid id PK
        uuid class_id FK
        uuid subject_id FK
        uuid module_id FK
        uuid teacher_id FK
        date lesson_date
        int workload_hours
    }
    attendance_records {
        uuid id PK
        uuid lesson_id FK
        uuid enrollment_id FK
        uuid student_id FK
        attendance_status_enum status
        int absent_hours
    }
    practical_tasks {
        uuid id PK
        uuid module_id FK
        uuid class_id FK
        varchar title
        decimal max_score
    }
    task_criteria {
        uuid id PK
        uuid task_id FK
        uuid competency_id FK
        varchar criterion_name
        decimal weight
    }
    task_submissions {
        uuid id PK
        uuid task_id FK
        uuid student_id FK
        uuid enrollment_id FK
        submission_status_enum status
        decimal final_task_score
    }
    submission_evaluations {
        uuid id PK
        uuid submission_id FK
        uuid criterion_id FK
        uuid evaluator_id FK
        int achieved_level
    }
    academic_assessments {
        uuid id PK
        uuid class_id FK
        uuid subject_id FK
        assessment_type_enum assessment_type
        decimal weight
    }
    student_grades {
        uuid id PK
        uuid assessment_id FK
        uuid enrollment_id FK
        uuid student_id FK
        decimal grade_value
        decimal recovery_grade
    }
```

---

## 5. DER Domínio 4 — Autoavaliação, Diagnósticos, Comunicação, Gamificação e Views

```mermaid
erDiagram
    learning_modules ||--o{ self_assessment_forms : "1:N abre janela"
    classes ||--o{ self_assessment_forms : "1:N turma"
    self_assessment_forms ||--o{ student_self_assessments : "1:N respostas (RLS)"
    competencies ||--o{ student_self_assessments : "1:N competência"
    users ||--o{ skill_evidences : "1:N evidências"
    competencies ||--o{ skill_evidences : "1:N comprova"
    enrollments ||--o{ academic_alerts : "1:N alertas risco"
    enrollments ||--o{ explainable_diagnostics : "1:N diagnósticos"
    enrollments ||--o{ student_milestone_history : "1:N marcos"
    classes ||--o{ class_announcements : "1:N mural avisos"
    enrollments ||--o{ help_requests : "1:N chamados (RLS)"
    help_requests ||--o{ chat_messages : "1:N mensagens (RLS)"
    enrollments ||--o{ pedagogical_notes : "1:N notas AES-256 (RLS)"
    gamification_badges ||--o{ student_achievements : "1:N conquistadas"
    users ||--o{ student_achievements : "1:N aluno"

    self_assessment_forms {
        uuid id PK
        uuid module_id FK
        uuid class_id FK
        timestamptz opens_at
        timestamptz closes_at
    }
    student_self_assessments {
        uuid id PK
        uuid form_id FK
        uuid student_id FK
        uuid competency_id FK
        int perceived_level
    }
    skill_evidences {
        uuid id PK
        uuid student_id FK
        uuid competency_id FK
        decimal verified_level
    }
    academic_alerts {
        uuid id PK
        uuid enrollment_id FK
        risk_level_enum risk_level
        alert_category_enum alert_category
        text explainable_reason
    }
    explainable_diagnostics {
        uuid id PK
        uuid enrollment_id FK
        diagnostic_type_enum diagnostic_type
        decimal discrepancy_gap
    }
    student_milestone_history {
        uuid id PK
        uuid enrollment_id FK
        milestone_type_enum milestone_type
    }
    class_announcements {
        uuid id PK
        uuid class_id FK
        announcement_priority_enum priority
        boolean is_pinned
    }
    help_requests {
        uuid id PK
        uuid student_id FK
        help_request_status_enum status
        boolean is_confidential
    }
    chat_messages {
        uuid id PK
        uuid help_request_id FK
        uuid sender_id FK
    }
    pedagogical_notes {
        uuid id PK
        uuid student_id FK
        note_visibility_scope_enum visibility_scope
        text note_content
    }
    gamification_badges {
        uuid id PK
        varchar code UK
        int xp_reward
    }
    student_achievements {
        uuid id PK
        uuid student_id FK
        uuid badge_id FK
    }
```

### Views Analíticas Integradas ao Modelo
- **`vw_student_360_performance`**: Consolida `enrollments`, `attendance_records`, `task_submissions`, `student_grades` e `academic_alerts` em uma única visão por matrícula.
- **`vw_module_attendance_risk`**: Agrega carga horária ministrada e faltas por `learning_modules`, expondo bandeiras de atenção `< 78%` e `< 75%`.
- **`vw_self_eval_discrepancy`**: Cruza `student_self_assessments` com a média de `skill_evidences` por competência e estudante.

---

## 6. Matriz Completa de Relacionamentos e Chaves Estrangeiras (`FKs`)

| Tabela Origem | Coluna(s) FK | Destino (`Tabela.Coluna`) | Política `ON DELETE` |
|---|---|---|---|
| `user_profiles` | `user_id` | `users.id` | `CASCADE` |
| `auth_sessions` | `user_id` | `users.id` | `CASCADE` |
| `audit_logs` | `user_id` | `users.id` | `SETNULL` |
| `classes` | `course_id` | `courses.id` | `RESTRICT` |
| `subjects` | `course_id` | `courses.id` | `RESTRICT` |
| `learning_modules` | `subject_id` | `subjects.id` | `CASCADE` |
| `module_competencies` | `module_id` | `learning_modules.id` | `CASCADE` |
| `module_competencies` | `competency_id` | `competencies.id` | `RESTRICT` |
| `enrollments` | `student_id` | `users.id` | `RESTRICT` |
| `enrollments` | `class_id` | `classes.id` | `RESTRICT` |
| `teacher_assignments` | `teacher_id` | `users.id` | `RESTRICT` |
| `teacher_assignments` | `class_id` | `classes.id` | `RESTRICT` |
| `teacher_assignments` | `subject_id` | `subjects.id` | `RESTRICT` |
| `class_lessons` | `class_id` | `classes.id` | `RESTRICT` |
| `class_lessons` | `subject_id` | `subjects.id` | `RESTRICT` |
| `class_lessons` | `module_id` | `learning_modules.id` | `RESTRICT` |
| `class_lessons` | `teacher_id` | `users.id` | `RESTRICT` |
| `attendance_records` | `lesson_id` | `class_lessons.id` | `RESTRICT` |
| `attendance_records` | `enrollment_id` | `enrollments.id` | `RESTRICT` |
| `attendance_records` | `student_id` | `users.id` | `RESTRICT` |
| `practical_tasks` | `module_id` | `learning_modules.id` | `RESTRICT` |
| `practical_tasks` | `class_id` | `classes.id` | `RESTRICT` |
| `task_criteria` | `task_id` | `practical_tasks.id` | `CASCADE` |
| `task_criteria` | `competency_id` | `competencies.id` | `RESTRICT` |
| `task_submissions` | `task_id` | `practical_tasks.id` | `RESTRICT` |
| `task_submissions` | `student_id` | `users.id` | `RESTRICT` |
| `task_submissions` | `enrollment_id` | `enrollments.id` | `RESTRICT` |
| `submission_evaluations` | `submission_id` | `task_submissions.id` | `RESTRICT` |
| `submission_evaluations` | `criterion_id` | `task_criteria.id` | `RESTRICT` |
| `submission_evaluations` | `evaluator_id` | `users.id` | `RESTRICT` |
| `academic_assessments` | `class_id` | `classes.id` | `RESTRICT` |
| `academic_assessments` | `subject_id` | `subjects.id` | `RESTRICT` |
| `academic_assessments` | `module_id` | `learning_modules.id` | `RESTRICT` |
| `student_grades` | `assessment_id` | `academic_assessments.id` | `RESTRICT` |
| `student_grades` | `enrollment_id` | `enrollments.id` | `RESTRICT` |
| `student_grades` | `student_id` | `users.id` | `RESTRICT` |
| `student_grades` | `recorded_by` | `users.id` | `RESTRICT` |
| `self_assessment_forms` | `module_id` | `learning_modules.id` | `RESTRICT` |
| `self_assessment_forms` | `class_id` | `classes.id` | `RESTRICT` |
| `self_assessment_forms` | `created_by` | `users.id` | `RESTRICT` |
| `student_self_assessments` | `form_id` | `self_assessment_forms.id` | `RESTRICT` |
| `student_self_assessments` | `student_id` | `users.id` | `RESTRICT` |
| `student_self_assessments` | `competency_id` | `competencies.id` | `RESTRICT` |
| `skill_evidences` | `student_id` | `users.id` | `RESTRICT` |
| `skill_evidences` | `competency_id` | `competencies.id` | `RESTRICT` |
| `skill_evidences` | `source_submission_id` | `task_submissions.id` | `RESTRICT` |
| `skill_evidences` | `source_assessment_id` | `academic_assessments.id` | `RESTRICT` |
| `skill_evidences` | `verified_by` | `users.id` | `RESTRICT` |
| `academic_alerts` | `student_id` | `users.id` | `RESTRICT` |
| `academic_alerts` | `enrollment_id` | `enrollments.id` | `RESTRICT` |
| `academic_alerts` | `class_id` | `classes.id` | `RESTRICT` |
| `academic_alerts` | `module_id` | `learning_modules.id` | `RESTRICT` |
| `academic_alerts` | `resolved_by` | `users.id` | `SETNULL` |
| `explainable_diagnostics` | `student_id` | `users.id` | `RESTRICT` |
| `explainable_diagnostics` | `class_id` | `classes.id` | `RESTRICT` |
| `explainable_diagnostics` | `module_id` | `learning_modules.id` | `RESTRICT` |
| `explainable_diagnostics` | `competency_id` | `competencies.id` | `RESTRICT` |
| `student_milestone_history` | `student_id` | `users.id` | `RESTRICT` |
| `student_milestone_history` | `enrollment_id` | `enrollments.id` | `RESTRICT` |
| `student_milestone_history` | `module_id` | `learning_modules.id` | `RESTRICT` |
| `class_announcements` | `class_id` | `classes.id` | `RESTRICT` |
| `class_announcements` | `subject_id` | `subjects.id` | `RESTRICT` |
| `class_announcements` | `author_id` | `users.id` | `RESTRICT` |
| `help_requests` | `student_id` | `users.id` | `RESTRICT` |
| `help_requests` | `enrollment_id` | `enrollments.id` | `RESTRICT` |
| `help_requests` | `subject_id` | `subjects.id` | `RESTRICT` |
| `help_requests` | `module_id` | `learning_modules.id` | `RESTRICT` |
| `help_requests` | `assigned_teacher_id` | `users.id` | `SETNULL` |
| `pedagogical_notes` | `student_id` | `users.id` | `RESTRICT` |
| `pedagogical_notes` | `enrollment_id` | `enrollments.id` | `RESTRICT` |
| `pedagogical_notes` | `author_id` | `users.id` | `RESTRICT` |
| `chat_messages` | `help_request_id` | `help_requests.id` | `CASCADE` |
| `chat_messages` | `sender_id` | `users.id` | `RESTRICT` |
| `gamification_badges` | `competency_id` | `competencies.id` | `RESTRICT` |
| `student_achievements` | `student_id` | `users.id` | `RESTRICT` |
| `student_achievements` | `enrollment_id` | `enrollments.id` | `RESTRICT` |
| `student_achievements` | `badge_id` | `gamification_badges.id` | `RESTRICT` |

---

*Documento elaborado pela Squad de Documentação — Projeto Integrador SENAI.*  
*Referência: DOC-008 | Epic: EPIC-01 | Sprint S2 | Issue #69*