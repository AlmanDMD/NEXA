# 📚 Dicionário de Dados Completo — Sistema NEXA

> **ID do Card**: `DOC-009` | **Epic**: `EPIC-01: Autenticação, Perfis (RBAC) & Segurança`  
> **Sprint / Lote**: `Lote 2 (S2)` | **Prioridade**: `P0` | **Estimativa**: `3 SP`  
> **Rastreabilidade**: ⬅️ Anterior: [`DOC-008` — DER Oficial](./der-oficial.md) | ➡️ Próximo: [`DOC-010` — Setup Local](../infra/setup-local.md)  
> **Fonte Sincronizada**: `prisma/schema.prisma` + `BancoNexa/types/data-dictionary.json` (`DB-050`)  
> **Última Revisão**: Novembro/2026

---

## 1. Resumo Estrutural do Banco de Dados (PostgreSQL 16)

- **Tabelas Relacionais (3FN)**: **33** tabelas físicas mapeadas 1:1 com **33** modelos Prisma.
- **Colunas Totais**: **300** colunas documentadas (`snake_case` no PostgreSQL ↔ `camelCase` no Prisma).
- **Enumerações Nativas**: **18** tipos `ENUM`.
- **Views Analíticas**: **3** views (`vw_student_360_performance`, `vw_module_attendance_risk`, `vw_self_eval_discrepancy`).
- **Índices / Triggers / Migrations**: **121** índices, **40** triggers e **41** migrations SQL versionadas.
- **Row-Level Security (RLS)**: ativo nas 4 tabelas sensíveis: `student_self_assessments`, `help_requests`, `pedagogical_notes`, `chat_messages`.

---

## 2. Catálogo de Enumerações Globais (18 Enums)

| Enum Prisma | Tipo PostgreSQL 16 | Valores Permitidos |
|---|---|---|
| `Role` | `user_role_enum` | `ADMIN`, `COORDINATOR`, `TEACHER`, `STUDENT` |
| `EnrollmentStatus` | `enrollment_status_enum` | `ACTIVE`, `COMPLETED`, `DROPPED`, `SUSPENDED` |
| `RiskLevel` | `risk_level_enum` | `LOW`, `MODERATE`, `HIGH`, `CRITICAL` |
| `SubmissionStatus` | `submission_status_enum` | `PENDING`, `SUBMITTED`, `EVALUATED`, `LATE` |
| `HelpRequestStatus` | `help_request_status_enum` | `OPEN`, `IN_PROGRESS`, `RESOLVED`, `CLOSED` |
| `Shift` | `shift_enum` | `MORNING`, `AFTERNOON`, `NIGHT` |
| `ClassStatus` | `class_status_enum` | `PLANNING`, `ACTIVE`, `COMPLETED`, `ARCHIVED` |
| `CompetencyCategory` | `competency_category_enum` | `TECHNICAL`, `SAFETY`, `PROCEDURAL` |
| `AttendanceStatus` | `attendance_status_enum` | `PRESENT`, `ABSENT`, `LATE`, `JUSTIFIED` |
| `AssessmentType` | `assessment_type_enum` | `EXAM`, `MICRO_EVALUATION`, `PROJECT` |
| `AlertCategory` | `alert_category_enum` | `ATTENDANCE`, `GRADE_DROP`, `PENDING_TASKS`, `SELF_EVAL_GAP` |
| `AlertStatus` | `alert_status_enum` | `ACTIVE`, `ACKNOWLEDGED`, `RESOLVED` |
| `DiagnosticType` | `diagnostic_type_enum` | `ALIGNED`, `OVERCONFIDENCE_RISK`, `UNDERCONFIDENCE_SUPPORT`, `INSUFFICIENT_EVIDENCE` |
| `MilestoneType` | `milestone_type_enum` | `MODULE_COMPLETED`, `SKILL_LEVEL_UP`, `PERFECT_ATTENDANCE`, `RECOVERY_ACHIEVED` |
| `AnnouncementPriority` | `announcement_priority_enum` | `NORMAL`, `IMPORTANT`, `URGENT` |
| `HelpRequestCategory` | `help_request_category_enum` | `TECHNICAL_DOUBT`, `PRACTICAL_DIFFICULTY`, `PERSONAL_PEDAGOGICAL` |
| `NoteVisibilityScope` | `note_visibility_scope_enum` | `PRIVATE_AUTHOR`, `TEACHERS_AND_COORD`, `COORDINATION_ONLY` |
| `NoteCategory` | `note_category_enum` | `INTERVENTION`, `MENTORING`, `BEHAVIORAL`, `ACCOMMODATION` |

---

## 3. Views Analíticas Consolidadas (3 Views)

| View PostgreSQL | Finalidade Analítica |
|---|---|
| `vw_student_360_performance` | Visão 360° unificando notas formativas, frequência acumulada, entregas práticas e alertas ativos por matrícula. |
| `vw_module_attendance_risk` | Cálculo seguro de assiduidade por módulo com sinalização preventiva `< 78%` e limite legal `< 75%`. |
| `vw_self_eval_discrepancy` | Cruzamento entre `student_self_assessments` e `skill_evidences` gerando discrepância explicável por competência. |

---

## 4. Especificação Completa das 33 Tabelas (300 Colunas)

### 4.1. `schema_migrations` (Modelo Prisma: `SchemaMigration` | Padrão)

> Controle interno de migrations SQL aplicadas com hash SHA-256.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `version` | `version` | `VARCHAR(100)` | NOT NULL | UNIQUE | `—` | Campo `version` da entidade `schema_migrations` (tipo `String`). |
| `migration_name` | `migrationName` | `VARCHAR(255)` | NOT NULL | — | `—` | Campo `migration_name` da entidade `schema_migrations` (tipo `String`). |
| `checksum_sha256` | `checksumSha256` | `VARCHAR(64)` | NOT NULL | — | `—` | Campo `checksum_sha256` da entidade `schema_migrations` (tipo `String`). |
| `execution_time_ms` | `executionTimeMs` | `INTEGER` | NOT NULL | — | `0` | Campo `execution_time_ms` da entidade `schema_migrations` (tipo `Int`). |
| `applied_by` | `appliedBy` | `VARCHAR(100)` | NOT NULL | — | `"docker-sql-runner"` | Campo `applied_by` da entidade `schema_migrations` (tipo `String`). |
| `applied_at` | `appliedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Campo `applied_at` da entidade `schema_migrations` (tipo `DateTime`). |

**Constraints, Índices e Triggers:**
- **CHECK Constraints**: `chk_schema_migrations_exec_time`
- **Índices**: `idx_schema_migrations_applied_at`

### 4.2. `users` (Modelo Prisma: `User` | Padrão)

> Credenciais centrais de acesso e papel RBAC global.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `email` | `email` | `VARCHAR(255)` | NOT NULL | UNIQUE | `—` | E-mail institucional único em minúsculas para autenticação. |
| `password_hash` | `passwordHash` | `VARCHAR(255)` | NOT NULL | — | `—` | Hash criptográfico Bcrypt da senha (nunca armazenado em texto claro). |
| `role` | `role` | `ENUM (Role)` | NOT NULL | — | `STUDENT` | Papel RBAC global do usuário (ADMIN, COORDINATOR, TEACHER, STUDENT). |
| `is_active` | `isActive` | `BOOLEAN` | NOT NULL | — | `true` | Indica se o registro está ativo para operação no sistema. |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |
| `updated_at` | `updatedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC da última atualização. |

**Constraints, Índices e Triggers:**
- **CHECK Constraints**: `chk_users_email_lowercase`; `chk_users_password_hash_not_plaintext`
- **Índices**: `idx_users_email`, `idx_users_email_lower`, `idx_users_role_is_active`, `idx_users_active_role`
- **Triggers**: `trg_users_normalize_and_touch`

### 4.3. `user_profiles` (Modelo Prisma: `UserProfile` | Padrão)

> Dados pessoais identificáveis (PII) isolados 1:1 para minimização e anonimização LGPD.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `user_id` | `userId` | `UUID` | NOT NULL | UNIQUE, FK → `users.id` (`ON DELETE CASCADE`) | `—` | Referência ao usuário proprietário do registro. |
| `full_name` | `fullName` | `VARCHAR(150)` | NOT NULL | — | `—` | Campo `full_name` da entidade `user_profiles` (tipo `String`). |
| `registration_number` | `registrationNumber` | `VARCHAR(50)` | NOT NULL | UNIQUE | `—` | Campo `registration_number` da entidade `user_profiles` (tipo `String`). |
| `phone` | `phone` | `VARCHAR(25)` | NULL | — | `—` | Campo `phone` da entidade `user_profiles` (tipo `String`). |
| `avatar_url` | `avatarUrl` | `VARCHAR(500)` | NULL | — | `—` | Campo `avatar_url` da entidade `user_profiles` (tipo `String`). |
| `bio` | `bio` | `TEXT` | NULL | — | `—` | Campo `bio` da entidade `user_profiles` (tipo `String`). |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |
| `updated_at` | `updatedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC da última atualização. |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_user_profiles_user`
- **CHECK Constraints**: `chk_user_profiles_full_name_not_empty`; `chk_user_profiles_registration_not_empty`
- **Índices**: `idx_user_profiles_registration_number`, `idx_user_profiles_full_name`
- **Triggers**: `trg_user_profiles_normalize_and_touch`

### 4.4. `auth_sessions` (Modelo Prisma: `AuthSession` | Padrão)

> Sessões ativas de Refresh Token JWT com suporte a rotação e revogação.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `user_id` | `userId` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE CASCADE`) | `—` | Referência ao usuário proprietário do registro. |
| `refresh_token_hash` | `refreshTokenHash` | `VARCHAR(255)` | NOT NULL | UNIQUE | `—` | Campo `refresh_token_hash` da entidade `auth_sessions` (tipo `String`). |
| `user_agent` | `userAgent` | `VARCHAR(500)` | NULL | — | `—` | Campo `user_agent` da entidade `auth_sessions` (tipo `String`). |
| `ip_address` | `ipAddress` | `VARCHAR(45)` | NULL | — | `—` | Endereço IP de origem registrado para rastreabilidade e segurança. |
| `expires_at` | `expiresAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `—` | Campo `expires_at` da entidade `auth_sessions` (tipo `DateTime`). |
| `is_revoked` | `isRevoked` | `BOOLEAN` | NOT NULL | — | `false` | Campo `is_revoked` da entidade `auth_sessions` (tipo `Boolean`). |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_auth_sessions_user`
- **CHECK Constraints**: `chk_auth_sessions_expiration`; `chk_auth_sessions_sha256_hash`
- **Índices**: `idx_auth_sessions_refresh_token_hash`, `idx_auth_sessions_is_revoked`, `idx_auth_sessions_user_revoked_expires`, `idx_auth_sessions_active_tokens`
- **Triggers**: `trg_auth_sessions_normalize_hash`

### 4.5. `audit_logs` (Modelo Prisma: `AuditLog` | Padrão)

> Trilha imutável de auditoria de operações sensíveis (LGPD).

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `user_id` | `userId` | `UUID` | NULL | FK → `users.id` (`ON DELETE SETNULL`) | `—` | Referência ao usuário proprietário do registro. |
| `action` | `action` | `VARCHAR(100)` | NOT NULL | — | `—` | Campo `action` da entidade `audit_logs` (tipo `String`). |
| `entity` | `entity` | `VARCHAR(100)` | NOT NULL | — | `—` | Campo `entity` da entidade `audit_logs` (tipo `String`). |
| `entity_id` | `entityId` | `VARCHAR(100)` | NOT NULL | — | `—` | Campo `entity_id` da entidade `audit_logs` (tipo `String`). |
| `old_values` | `oldValues` | `JSONB` | NULL | — | `—` | Campo `old_values` da entidade `audit_logs` (tipo `Json`). |
| `new_values` | `newValues` | `JSONB` | NULL | — | `—` | Campo `new_values` da entidade `audit_logs` (tipo `Json`). |
| `ip_address` | `ipAddress` | `VARCHAR(45)` | NULL | — | `—` | Endereço IP de origem registrado para rastreabilidade e segurança. |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_audit_logs_user`
- **CHECK Constraints**: `chk_audit_logs_action_not_empty`; `chk_audit_logs_entity_not_empty`; `chk_audit_logs_entity_id_not_empty`
- **Índices**: `idx_audit_logs_created_at`, `idx_audit_logs_entity_reference`, `idx_audit_logs_user_created_at`, `idx_audit_logs_old_values_gin`, `idx_audit_logs_new_values_gin`
- **Triggers**: `trg_audit_logs_prevent_delete`

### 4.6. `courses` (Modelo Prisma: `Course` | Padrão)

> Catálogo de cursos técnicos e profissionalizantes SENAI.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `code` | `code` | `VARCHAR(30)` | NOT NULL | UNIQUE | `—` | Código identificador único institucional. |
| `name` | `name` | `VARCHAR(150)` | NOT NULL | — | `—` | Campo `name` da entidade `courses` (tipo `String`). |
| `description` | `description` | `TEXT` | NULL | — | `—` | Descrição detalhada ou ementa técnica. |
| `total_hours` | `totalHours` | `INTEGER` | NOT NULL | — | `—` | Campo `total_hours` da entidade `courses` (tipo `Int`). |
| `is_active` | `isActive` | `BOOLEAN` | NOT NULL | — | `true` | Indica se o registro está ativo para operação no sistema. |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |
| `updated_at` | `updatedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC da última atualização. |

**Constraints, Índices e Triggers:**
- **CHECK Constraints**: `chk_courses_code_format`; `chk_courses_name_not_empty`; `chk_courses_total_hours_positive`
- **Índices**: `idx_courses_code`, `idx_courses_code_upper`, `idx_courses_name`, `idx_courses_is_active`
- **Triggers**: `trg_courses_normalize_and_touch`, `trg_courses_prevent_delete_with_classes`

### 4.7. `classes` (Modelo Prisma: `Class` | Padrão)

> Turmas acadêmicas vinculadas a cursos, turno e período letivo.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `course_id` | `courseId` | `UUID` | NOT NULL | FK → `courses.id` (`ON DELETE RESTRICT`) | `—` | Referência ao curso técnico (courses.id). |
| `code` | `code` | `VARCHAR(40)` | NOT NULL | — | `—` | Código identificador único institucional. |
| `period` | `period` | `VARCHAR(20)` | NOT NULL | — | `—` | Campo `period` da entidade `classes` (tipo `String`). |
| `shift` | `shift` | `ENUM (Shift)` | NOT NULL | — | `—` | Campo `shift` da entidade `classes` (tipo `Shift`). |
| `max_students` | `maxStudents` | `INTEGER` | NOT NULL | — | `40` | Campo `max_students` da entidade `classes` (tipo `Int`). |
| `status` | `status` | `ENUM (ClassStatus)` | NOT NULL | — | `PLANNING` | Estado atual do ciclo de vida do registro conforme enumeração SQL. |
| `start_date` | `startDate` | `DATE` | NOT NULL | — | `—` | Campo `start_date` da entidade `classes` (tipo `DateTime`). |
| `end_date` | `endDate` | `DATE` | NOT NULL | — | `—` | Campo `end_date` da entidade `classes` (tipo `DateTime`). |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |
| `updated_at` | `updatedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC da última atualização. |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_classes_course`
- **CHECK Constraints**: `chk_classes_code_format`; `chk_classes_period_not_empty`; `chk_classes_max_students`; `chk_classes_date_range`
- **Índices**: `idx_classes_course_period`, `idx_classes_code_period_upper`, `idx_classes_status_period`, `idx_classes_shift`
- **Triggers**: `trg_classes_normalize_and_touch`, `trg_classes_validate_max_students_reduction`

### 4.8. `subjects` (Modelo Prisma: `Subject` | Padrão)

> Disciplinas / Unidades Curriculares teórico-práticas do currículo.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `course_id` | `courseId` | `UUID` | NOT NULL | FK → `courses.id` (`ON DELETE RESTRICT`) | `—` | Referência ao curso técnico (courses.id). |
| `code` | `code` | `VARCHAR(50)` | NOT NULL | — | `—` | Código identificador único institucional. |
| `name` | `name` | `VARCHAR(150)` | NOT NULL | — | `—` | Campo `name` da entidade `subjects` (tipo `String`). |
| `workload_hours` | `workloadHours` | `INTEGER` | NOT NULL | — | `—` | Campo `workload_hours` da entidade `subjects` (tipo `Int`). |
| `syllabus` | `syllabus` | `TEXT` | NULL | — | `—` | Campo `syllabus` da entidade `subjects` (tipo `String`). |
| `is_active` | `isActive` | `BOOLEAN` | NOT NULL | — | `true` | Indica se o registro está ativo para operação no sistema. |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |
| `updated_at` | `updatedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC da última atualização. |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_subjects_course`
- **CHECK Constraints**: `chk_subjects_code_format`; `chk_subjects_name_not_empty`; `chk_subjects_workload_positive`
- **Índices**: `idx_subjects_name`, `idx_subjects_name_lower`, `idx_subjects_course_code_upper`, `idx_subjects_course_active`
- **Triggers**: `trg_subjects_normalize_and_touch`

### 4.9. `learning_modules` (Modelo Prisma: `LearningModule` | Padrão)

> Módulos sequenciais de aprendizagem prática de oficina.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `subject_id` | `subjectId` | `UUID` | NOT NULL | FK → `subjects.id` (`ON DELETE CASCADE`) | `—` | Referência à disciplina técnica (subjects.id). |
| `title` | `title` | `VARCHAR(120)` | NOT NULL | — | `—` | Título descritivo do item no domínio acadêmico. |
| `order_index` | `orderIndex` | `INTEGER` | NOT NULL | — | `—` | Campo `order_index` da entidade `learning_modules` (tipo `Int`). |
| `description` | `description` | `TEXT` | NULL | — | `—` | Descrição detalhada ou ementa técnica. |
| `practical_hours` | `practicalHours` | `INTEGER` | NOT NULL | — | `—` | Campo `practical_hours` da entidade `learning_modules` (tipo `Int`). |
| `module_weight` | `moduleWeight` | `DECIMAL(4, 2)` | NOT NULL | — | `1.00` | Campo `module_weight` da entidade `learning_modules` (tipo `Decimal`). |
| `passing_score` | `passingScore` | `DECIMAL(4, 2)` | NOT NULL | — | `6.00` | Campo `passing_score` da entidade `learning_modules` (tipo `Decimal`). |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |
| `updated_at` | `updatedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC da última atualização. |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_learning_modules_subject`
- **CHECK Constraints**: `chk_learning_modules_order_positive`; `chk_learning_modules_title_not_empty`; `chk_learning_modules_hours_non_negative`; `chk_learning_modules_weight_positive`; `chk_learning_modules_passing_score`
- **Índices**: `idx_learning_modules_subject_order`, `idx_learning_modules_title`, `idx_learning_modules_title_lower`
- **Triggers**: `trg_learning_modules_normalize_and_touch`

### 4.10. `competencies` (Modelo Prisma: `Competency` | Padrão)

> Catálogo oficial de competências técnicas, procedimentais e de segurança (MSEP).

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `code` | `code` | `VARCHAR(50)` | NOT NULL | UNIQUE | `—` | Código identificador único institucional. |
| `title` | `title` | `VARCHAR(150)` | NOT NULL | — | `—` | Título descritivo do item no domínio acadêmico. |
| `category` | `category` | `ENUM (CompetencyCategory)` | NOT NULL | — | `—` | Campo `category` da entidade `competencies` (tipo `CompetencyCategory`). |
| `description` | `description` | `TEXT` | NULL | — | `—` | Descrição detalhada ou ementa técnica. |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |
| `updated_at` | `updatedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC da última atualização. |

**Constraints, Índices e Triggers:**
- **CHECK Constraints**: `chk_competencies_code_format`; `chk_competencies_title_not_empty`
- **Índices**: `idx_competencies_code`, `idx_competencies_code_upper`, `idx_competencies_category`, `idx_competencies_title`, `idx_competencies_title_lower`
- **Triggers**: `trg_competencies_normalize_and_touch`

### 4.11. `module_competencies` (Modelo Prisma: `ModuleCompetency` | Padrão)

> Relacionamento N:M entre módulos práticos e competências com peso e nível requerido.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `module_id` | `moduleId` | `UUID` | NOT NULL | FK → `learning_modules.id` (`ON DELETE CASCADE`) | `—` | Referência ao módulo de aprendizagem prática (learning_modules.id). |
| `competency_id` | `competencyId` | `UUID` | NOT NULL | FK → `competencies.id` (`ON DELETE RESTRICT`) | `—` | Referência à competência técnica avaliada (competencies.id). |
| `weight` | `weight` | `DECIMAL(3, 2)` | NOT NULL | — | `1.00` | Peso ponderado aplicado nos cálculos de média ou competência. |
| `required_level` | `requiredLevel` | `INTEGER` | NOT NULL | — | `3` | Campo `required_level` da entidade `module_competencies` (tipo `Int`). |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |
| `updated_at` | `updatedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC da última atualização. |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_module_competencies_module`, `fk_module_competencies_competency`
- **CHECK Constraints**: `chk_module_competencies_weight`; `chk_module_competencies_level`
- **Índices**: `idx_module_competencies_competency`, `idx_module_competencies_module_level`
- **Triggers**: `trg_module_competencies_touch`

### 4.12. `enrollments` (Modelo Prisma: `Enrollment` | Padrão)

> Matrículas de estudantes em turmas com taxa de frequência e média final.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `student_id` | `studentId` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Referência ao estudante titular (users.id). |
| `class_id` | `classId` | `UUID` | NOT NULL | FK → `classes.id` (`ON DELETE RESTRICT`) | `—` | Referência à turma acadêmica (classes.id). |
| `enrollment_date` | `enrollmentDate` | `DATE` | NOT NULL | — | `dbgenerated("CURRENT_DATE"` | Campo `enrollment_date` da entidade `enrollments` (tipo `DateTime`). |
| `status` | `status` | `ENUM (EnrollmentStatus)` | NOT NULL | — | `ACTIVE` | Estado atual do ciclo de vida do registro conforme enumeração SQL. |
| `final_grade` | `finalGrade` | `DECIMAL(4, 2)` | NULL | — | `—` | Campo `final_grade` da entidade `enrollments` (tipo `Decimal`). |
| `attendance_rate` | `attendanceRate` | `DECIMAL(5, 2)` | NULL | — | `—` | Campo `attendance_rate` da entidade `enrollments` (tipo `Decimal`). |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |
| `updated_at` | `updatedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC da última atualização. |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_enrollments_student`, `fk_enrollments_class`
- **CHECK Constraints**: `chk_enrollments_final_grade`; `chk_enrollments_attendance_rate`
- **Índices**: `idx_enrollments_attendance_rate`, `idx_enrollments_class_status_attendance`, `idx_enrollments_class_status`, `idx_enrollments_student_status`, `idx_enrollments_active_class_student`
- **Triggers**: `trg_enrollments_validate_student_role_and_touch`, `trg_enrollments_enforce_class_capacity`

### 4.13. `teacher_assignments` (Modelo Prisma: `TeacherAssignment` | Padrão)

> Alocação de professores em pares turma + disciplina para RBAC contextual.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `teacher_id` | `teacherId` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Referência ao docente responsável (users.id). |
| `class_id` | `classId` | `UUID` | NOT NULL | FK → `classes.id` (`ON DELETE RESTRICT`) | `—` | Referência à turma acadêmica (classes.id). |
| `subject_id` | `subjectId` | `UUID` | NOT NULL | FK → `subjects.id` (`ON DELETE RESTRICT`) | `—` | Referência à disciplina técnica (subjects.id). |
| `assigned_at` | `assignedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Campo `assigned_at` da entidade `teacher_assignments` (tipo `DateTime`). |
| `is_main_teacher` | `isMainTeacher` | `BOOLEAN` | NOT NULL | — | `true` | Campo `is_main_teacher` da entidade `teacher_assignments` (tipo `Boolean`). |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_teacher_assignments_teacher`, `fk_teacher_assignments_class`, `fk_teacher_assignments_subject`
- **Índices**: `idx_teacher_assignments_teacher_class`, `idx_teacher_assignments_class_subject`, `idx_teacher_assignments_subject`
- **Triggers**: `trg_teacher_assignments_validate_teacher_role`

### 4.14. `class_lessons` (Modelo Prisma: `ClassLesson` | Padrão)

> Diário de bordo das aulas ministradas com carga horária e oficina.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `class_id` | `classId` | `UUID` | NOT NULL | FK → `classes.id` (`ON DELETE RESTRICT`) | `—` | Referência à turma acadêmica (classes.id). |
| `subject_id` | `subjectId` | `UUID` | NOT NULL | FK → `subjects.id` (`ON DELETE RESTRICT`) | `—` | Referência à disciplina técnica (subjects.id). |
| `module_id` | `moduleId` | `UUID` | NULL | FK → `learning_modules.id` (`ON DELETE RESTRICT`) | `—` | Referência ao módulo de aprendizagem prática (learning_modules.id). |
| `teacher_id` | `teacherId` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Referência ao docente responsável (users.id). |
| `lesson_date` | `lessonDate` | `DATE` | NOT NULL | — | `—` | Campo `lesson_date` da entidade `class_lessons` (tipo `DateTime`). |
| `workload_hours` | `workloadHours` | `INTEGER` | NOT NULL | — | `4` | Campo `workload_hours` da entidade `class_lessons` (tipo `Int`). |
| `topic_summary` | `topicSummary` | `TEXT` | NOT NULL | — | `—` | Campo `topic_summary` da entidade `class_lessons` (tipo `String`). |
| `lab_environment` | `labEnvironment` | `VARCHAR(100)` | NULL | — | `—` | Campo `lab_environment` da entidade `class_lessons` (tipo `String`). |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_class_lessons_class`, `fk_class_lessons_subject`, `fk_class_lessons_module`, `fk_class_lessons_teacher`
- **CHECK Constraints**: `chk_class_lessons_workload`; `chk_class_lessons_topic_summary_not_blank`
- **Índices**: `idx_class_lessons_class_subject_date`, `idx_class_lessons_module`, `idx_class_lessons_teacher`
- **Triggers**: `trg_class_lessons_validate_integrity`

### 4.15. `attendance_records` (Modelo Prisma: `AttendanceRecord` | Padrão)

> Registros individuais de presença por aula (P/F/A/J) e horas ausentes.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `lesson_id` | `lessonId` | `UUID` | NOT NULL | FK → `class_lessons.id` (`ON DELETE RESTRICT`) | `—` | Campo `lesson_id` da entidade `attendance_records` (tipo `String`). |
| `enrollment_id` | `enrollmentId` | `UUID` | NOT NULL | FK → `enrollments.id` (`ON DELETE RESTRICT`) | `—` | Referência à matrícula do estudante na turma (enrollments.id). |
| `student_id` | `studentId` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Referência ao estudante titular (users.id). |
| `status` | `status` | `ENUM (AttendanceStatus)` | NOT NULL | — | `PRESENT` | Estado atual do ciclo de vida do registro conforme enumeração SQL. |
| `absent_hours` | `absentHours` | `INTEGER` | NOT NULL | — | `0` | Campo `absent_hours` da entidade `attendance_records` (tipo `Int`). |
| `justification_note` | `justificationNote` | `TEXT` | NULL | — | `—` | Campo `justification_note` da entidade `attendance_records` (tipo `String`). |
| `recorded_at` | `recordedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Campo `recorded_at` da entidade `attendance_records` (tipo `DateTime`). |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_attendance_lesson`, `fk_attendance_enrollment`, `fk_attendance_student`
- **CHECK Constraints**: `chk_attendance_absent_hours`; `chk_attendance_present_zero_absent`
- **Índices**: `idx_attendance_student_status`, `idx_attendance_lesson`, `idx_attendance_enrollment_status`, `idx_attendance_records_enrollment_status`, `idx_attendance_records_absences`
- **Triggers**: `trg_attendance_records_validate_integrity`, `trg_attendance_records_prevent_closed_class`

### 4.16. `practical_tasks` (Modelo Prisma: `PracticalTask` | Padrão)

> Atividades práticas de bancada/oficina vinculadas a módulos e turmas.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `module_id` | `moduleId` | `UUID` | NOT NULL | FK → `learning_modules.id` (`ON DELETE RESTRICT`) | `—` | Referência ao módulo de aprendizagem prática (learning_modules.id). |
| `class_id` | `classId` | `UUID` | NOT NULL | FK → `classes.id` (`ON DELETE RESTRICT`) | `—` | Referência à turma acadêmica (classes.id). |
| `title` | `title` | `VARCHAR(150)` | NOT NULL | — | `—` | Título descritivo do item no domínio acadêmico. |
| `description` | `description` | `TEXT` | NULL | — | `—` | Descrição detalhada ou ementa técnica. |
| `blueprint_url` | `blueprintUrl` | `VARCHAR(500)` | NULL | — | `—` | Campo `blueprint_url` da entidade `practical_tasks` (tipo `String`). |
| `due_date` | `dueDate` | `TIMESTAMPTZ(6)` | NOT NULL | — | `—` | Campo `due_date` da entidade `practical_tasks` (tipo `DateTime`). |
| `max_score` | `maxScore` | `DECIMAL(4, 2)` | NOT NULL | — | `10.00` | Campo `max_score` da entidade `practical_tasks` (tipo `Decimal`). |
| `is_mandatory` | `isMandatory` | `BOOLEAN` | NOT NULL | — | `true` | Campo `is_mandatory` da entidade `practical_tasks` (tipo `Boolean`). |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |
| `updated_at` | `updatedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC da última atualização. |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_practical_tasks_module`, `fk_practical_tasks_class`
- **CHECK Constraints**: `chk_practical_tasks_max_score`; `chk_practical_tasks_title_not_blank`; `chk_practical_tasks_blueprint_url`
- **Índices**: `idx_practical_tasks_class_due_date`, `idx_practical_tasks_module`, `idx_practical_tasks_class_mandatory_due`
- **Triggers**: `trg_practical_tasks_validate_and_touch`

### 4.17. `task_criteria` (Modelo Prisma: `TaskCriterion` | Padrão)

> Critérios objetivos de rubrica técnica (tolerâncias, acabamento, EPI) por tarefa.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `task_id` | `taskId` | `UUID` | NOT NULL | FK → `practical_tasks.id` (`ON DELETE CASCADE`) | `—` | Campo `task_id` da entidade `task_criteria` (tipo `String`). |
| `competency_id` | `competencyId` | `UUID` | NOT NULL | FK → `competencies.id` (`ON DELETE RESTRICT`) | `—` | Referência à competência técnica avaliada (competencies.id). |
| `criterion_name` | `criterionName` | `VARCHAR(180)` | NOT NULL | — | `—` | Campo `criterion_name` da entidade `task_criteria` (tipo `String`). |
| `weight` | `weight` | `DECIMAL(3, 2)` | NOT NULL | — | `1.00` | Peso ponderado aplicado nos cálculos de média ou competência. |
| `min_acceptable_level` | `minAcceptableLevel` | `INTEGER` | NOT NULL | — | `3` | Campo `min_acceptable_level` da entidade `task_criteria` (tipo `Int`). |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_task_criteria_task`, `fk_task_criteria_competency`
- **CHECK Constraints**: `chk_task_criteria_weight`; `chk_task_criteria_level`; `chk_task_criteria_name_not_blank`
- **Índices**: `idx_task_criteria_task`, `idx_task_criteria_competency`

### 4.18. `task_submissions` (Modelo Prisma: `TaskSubmission` | Padrão)

> Submissões e acompanhamento de entregas práticas por estudante.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `task_id` | `taskId` | `UUID` | NOT NULL | FK → `practical_tasks.id` (`ON DELETE RESTRICT`) | `—` | Campo `task_id` da entidade `task_submissions` (tipo `String`). |
| `student_id` | `studentId` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Referência ao estudante titular (users.id). |
| `enrollment_id` | `enrollmentId` | `UUID` | NOT NULL | FK → `enrollments.id` (`ON DELETE RESTRICT`) | `—` | Referência à matrícula do estudante na turma (enrollments.id). |
| `status` | `status` | `ENUM (SubmissionStatus)` | NOT NULL | — | `PENDING` | Estado atual do ciclo de vida do registro conforme enumeração SQL. |
| `completed_at` | `completedAt` | `TIMESTAMPTZ(6)` | NULL | — | `—` | Campo `completed_at` da entidade `task_submissions` (tipo `DateTime`). |
| `evidence_url` | `evidenceUrl` | `VARCHAR(500)` | NULL | — | `—` | Campo `evidence_url` da entidade `task_submissions` (tipo `String`). |
| `student_notes` | `studentNotes` | `TEXT` | NULL | — | `—` | Campo `student_notes` da entidade `task_submissions` (tipo `String`). |
| `final_task_score` | `finalTaskScore` | `DECIMAL(4, 2)` | NULL | — | `—` | Campo `final_task_score` da entidade `task_submissions` (tipo `Decimal`). |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |
| `updated_at` | `updatedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC da última atualização. |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_task_submissions_task`, `fk_task_submissions_student`, `fk_task_submissions_enrollment`
- **CHECK Constraints**: `chk_task_submissions_score`; `chk_task_submissions_evidence_url`
- **Índices**: `idx_task_submissions_student_status`, `idx_task_submissions_task_status`, `idx_task_submissions_enrollment_status`, `idx_task_submissions_pending_late`
- **Triggers**: `trg_task_submissions_validate_and_touch`, `trg_task_submissions_prevent_closed_class`

### 4.19. `submission_evaluations` (Modelo Prisma: `SubmissionEvaluation` | Padrão)

> Notas e níveis (1 a 5) atribuídos pelo docente por critério de rubrica.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `submission_id` | `submissionId` | `UUID` | NOT NULL | FK → `task_submissions.id` (`ON DELETE RESTRICT`) | `—` | Campo `submission_id` da entidade `submission_evaluations` (tipo `String`). |
| `criterion_id` | `criterionId` | `UUID` | NOT NULL | FK → `task_criteria.id` (`ON DELETE RESTRICT`) | `—` | Campo `criterion_id` da entidade `submission_evaluations` (tipo `String`). |
| `evaluator_id` | `evaluatorId` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Campo `evaluator_id` da entidade `submission_evaluations` (tipo `String`). |
| `achieved_level` | `achievedLevel` | `INTEGER` | NOT NULL | — | `—` | Campo `achieved_level` da entidade `submission_evaluations` (tipo `Int`). |
| `score_awarded` | `scoreAwarded` | `DECIMAL(4, 2)` | NOT NULL | — | `—` | Campo `score_awarded` da entidade `submission_evaluations` (tipo `Decimal`). |
| `technical_feedback` | `technicalFeedback` | `TEXT` | NULL | — | `—` | Campo `technical_feedback` da entidade `submission_evaluations` (tipo `String`). |
| `evaluated_at` | `evaluatedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Campo `evaluated_at` da entidade `submission_evaluations` (tipo `DateTime`). |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_submission_evaluations_submission`, `fk_submission_evaluations_criterion`, `fk_submission_evaluations_evaluator`
- **CHECK Constraints**: `chk_submission_evaluations_level`; `chk_submission_evaluations_score`
- **Índices**: `idx_submission_evaluations_submission`, `idx_submission_evaluations_criterion`, `idx_submission_evaluations_evaluator`
- **Triggers**: `trg_submission_evaluations_validate_integrity`, `trg_submission_evaluations_sync_final_score`, `trg_submission_evaluations_prevent_closed_class`

### 4.20. `academic_assessments` (Modelo Prisma: `AcademicAssessment` | Padrão)

> Provas teóricas, microavaliações formativas e projetos.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `class_id` | `classId` | `UUID` | NOT NULL | FK → `classes.id` (`ON DELETE RESTRICT`) | `—` | Referência à turma acadêmica (classes.id). |
| `subject_id` | `subjectId` | `UUID` | NOT NULL | FK → `subjects.id` (`ON DELETE RESTRICT`) | `—` | Referência à disciplina técnica (subjects.id). |
| `module_id` | `moduleId` | `UUID` | NULL | FK → `learning_modules.id` (`ON DELETE RESTRICT`) | `—` | Referência ao módulo de aprendizagem prática (learning_modules.id). |
| `title` | `title` | `VARCHAR(150)` | NOT NULL | — | `—` | Título descritivo do item no domínio acadêmico. |
| `assessment_type` | `assessmentType` | `ENUM (AssessmentType)` | NOT NULL | — | `—` | Campo `assessment_type` da entidade `academic_assessments` (tipo `AssessmentType`). |
| `weight` | `weight` | `DECIMAL(3, 2)` | NOT NULL | — | `1.00` | Peso ponderado aplicado nos cálculos de média ou competência. |
| `application_date` | `applicationDate` | `DATE` | NOT NULL | — | `—` | Campo `application_date` da entidade `academic_assessments` (tipo `DateTime`). |
| `max_grade` | `maxGrade` | `DECIMAL(4, 2)` | NOT NULL | — | `10.00` | Campo `max_grade` da entidade `academic_assessments` (tipo `Decimal`). |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_assessments_class`, `fk_assessments_subject`, `fk_assessments_module`
- **CHECK Constraints**: `chk_assessments_weight_positive`; `chk_assessments_max_grade`; `chk_assessments_title_not_blank`
- **Índices**: `idx_academic_assessments_class_subject_date`, `idx_academic_assessments_application_date`, `idx_academic_assessments_module`, `idx_academic_assessments_type`
- **Triggers**: `trg_academic_assessments_validate_integrity`

### 4.21. `student_grades` (Modelo Prisma: `StudentGrade` | Padrão)

> Notas individuais e recuperações obtidas pelos estudantes em avaliações.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `assessment_id` | `assessmentId` | `UUID` | NOT NULL | FK → `academic_assessments.id` (`ON DELETE RESTRICT`) | `—` | Campo `assessment_id` da entidade `student_grades` (tipo `String`). |
| `enrollment_id` | `enrollmentId` | `UUID` | NOT NULL | FK → `enrollments.id` (`ON DELETE RESTRICT`) | `—` | Referência à matrícula do estudante na turma (enrollments.id). |
| `student_id` | `studentId` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Referência ao estudante titular (users.id). |
| `recorded_by` | `recordedBy` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Campo `recorded_by` da entidade `student_grades` (tipo `String`). |
| `grade_value` | `gradeValue` | `DECIMAL(4, 2)` | NOT NULL | — | `—` | Campo `grade_value` da entidade `student_grades` (tipo `Decimal`). |
| `recovery_grade` | `recoveryGrade` | `DECIMAL(4, 2)` | NULL | — | `—` | Campo `recovery_grade` da entidade `student_grades` (tipo `Decimal`). |
| `comments` | `comments` | `TEXT` | NULL | — | `—` | Campo `comments` da entidade `student_grades` (tipo `String`). |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |
| `updated_at` | `updatedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC da última atualização. |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_student_grades_assessment`, `fk_student_grades_enrollment`, `fk_student_grades_student`, `fk_student_grades_recorded_by`
- **CHECK Constraints**: `chk_student_grades_value`; `chk_student_grades_recovery`
- **Índices**: `idx_student_grades_assessment`, `idx_student_grades_student`, `idx_student_grades_enrollment`, `idx_student_grades_recorded_by`, `idx_student_grades_assessment_score`, `idx_student_grades_enrollment_assessment`
- **Triggers**: `trg_student_grades_validate_and_touch`, `trg_student_grades_audit_update`, `trg_student_grades_prevent_closed_class`

### 4.22. `self_assessment_forms` (Modelo Prisma: `SelfAssessmentForm` | Padrão)

> Formulários temporais de autoavaliação reflexiva de competências por módulo.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `module_id` | `moduleId` | `UUID` | NOT NULL | FK → `learning_modules.id` (`ON DELETE RESTRICT`) | `—` | Referência ao módulo de aprendizagem prática (learning_modules.id). |
| `class_id` | `classId` | `UUID` | NOT NULL | FK → `classes.id` (`ON DELETE RESTRICT`) | `—` | Referência à turma acadêmica (classes.id). |
| `title` | `title` | `VARCHAR(150)` | NOT NULL | — | `—` | Título descritivo do item no domínio acadêmico. |
| `instructions` | `instructions` | `TEXT` | NULL | — | `—` | Campo `instructions` da entidade `self_assessment_forms` (tipo `String`). |
| `opens_at` | `opensAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `—` | Campo `opens_at` da entidade `self_assessment_forms` (tipo `DateTime`). |
| `closes_at` | `closesAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `—` | Campo `closes_at` da entidade `self_assessment_forms` (tipo `DateTime`). |
| `is_active` | `isActive` | `BOOLEAN` | NOT NULL | — | `true` | Indica se o registro está ativo para operação no sistema. |
| `created_by` | `createdBy` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Campo `created_by` da entidade `self_assessment_forms` (tipo `String`). |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_self_assessment_forms_module`, `fk_self_assessment_forms_class`, `fk_self_assessment_forms_creator`
- **CHECK Constraints**: `chk_self_assessment_forms_dates`; `chk_self_assessment_forms_title_not_blank`
- **Índices**: `idx_self_assessment_forms_class_active`, `idx_self_assessment_forms_window`, `idx_self_assessment_forms_module`, `idx_self_assessment_forms_creator`
- **Triggers**: `trg_self_assessment_forms_validate_integrity`

### 4.23. `student_self_assessments` (Modelo Prisma: `StudentSelfAssessment` | 🔒 RLS Ativo)

> Respostas individuais de autoavaliação (nível percebido e confiança 1..5, isoladas por RLS).

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `form_id` | `formId` | `UUID` | NOT NULL | FK → `self_assessment_forms.id` (`ON DELETE RESTRICT`) | `—` | Campo `form_id` da entidade `student_self_assessments` (tipo `String`). |
| `student_id` | `studentId` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Referência ao estudante titular (users.id). |
| `competency_id` | `competencyId` | `UUID` | NOT NULL | FK → `competencies.id` (`ON DELETE RESTRICT`) | `—` | Referência à competência técnica avaliada (competencies.id). |
| `perceived_level` | `perceivedLevel` | `INTEGER` | NOT NULL | — | `—` | Campo `perceived_level` da entidade `student_self_assessments` (tipo `Int`). |
| `confidence_score` | `confidenceScore` | `INTEGER` | NOT NULL | — | `—` | Campo `confidence_score` da entidade `student_self_assessments` (tipo `Int`). |
| `difficulty_notes` | `difficultyNotes` | `TEXT` | NULL | — | `—` | Campo `difficulty_notes` da entidade `student_self_assessments` (tipo `String`). |
| `submitted_at` | `submittedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Campo `submitted_at` da entidade `student_self_assessments` (tipo `DateTime`). |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_student_self_assessments_form`, `fk_student_self_assessments_student`, `fk_student_self_assessments_competency`
- **CHECK Constraints**: `chk_self_assessments_perceived`; `chk_self_assessments_confidence`
- **Índices**: `idx_student_self_assessments_student_competency`, `idx_student_self_assessments_form_student`, `idx_student_self_assessments_competency`
- **Triggers**: `trg_student_self_assessments_validate_integrity`

### 4.24. `skill_evidences` (Modelo Prisma: `SkillEvidence` | Padrão)

> Evidências práticas verificadas pelo docente na escala 1..5 por competência.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `student_id` | `studentId` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Referência ao estudante titular (users.id). |
| `competency_id` | `competencyId` | `UUID` | NOT NULL | FK → `competencies.id` (`ON DELETE RESTRICT`) | `—` | Referência à competência técnica avaliada (competencies.id). |
| `source_submission_id` | `sourceSubmissionId` | `UUID` | NULL | FK → `task_submissions.id` (`ON DELETE RESTRICT`) | `—` | Campo `source_submission_id` da entidade `skill_evidences` (tipo `String`). |
| `source_assessment_id` | `sourceAssessmentId` | `UUID` | NULL | FK → `academic_assessments.id` (`ON DELETE RESTRICT`) | `—` | Campo `source_assessment_id` da entidade `skill_evidences` (tipo `String`). |
| `verified_level` | `verifiedLevel` | `DECIMAL(3, 2)` | NOT NULL | — | `—` | Campo `verified_level` da entidade `skill_evidences` (tipo `Decimal`). |
| `verified_by` | `verifiedBy` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Campo `verified_by` da entidade `skill_evidences` (tipo `String`). |
| `recorded_at` | `recordedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Campo `recorded_at` da entidade `skill_evidences` (tipo `DateTime`). |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_skill_evidences_student`, `fk_skill_evidences_competency`, `fk_skill_evidences_submission`, `fk_skill_evidences_assessment`, `fk_skill_evidences_verifier`
- **CHECK Constraints**: `chk_skill_evidences_level`; `chk_skill_evidences_source`
- **Índices**: `idx_skill_evidences_student_competency`, `idx_skill_evidences_student_recorded`, `idx_skill_evidences_source_submission`, `idx_skill_evidences_source_assessment`, `idx_skill_evidences_verified_by`
- **Triggers**: `trg_skill_evidences_validate_integrity`

### 4.25. `academic_alerts` (Modelo Prisma: `AcademicAlert` | Padrão)

> Alertas precoces explicáveis de risco acadêmico com snapshot de métricas.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `student_id` | `studentId` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Referência ao estudante titular (users.id). |
| `enrollment_id` | `enrollmentId` | `UUID` | NOT NULL | FK → `enrollments.id` (`ON DELETE RESTRICT`) | `—` | Referência à matrícula do estudante na turma (enrollments.id). |
| `class_id` | `classId` | `UUID` | NOT NULL | FK → `classes.id` (`ON DELETE RESTRICT`) | `—` | Referência à turma acadêmica (classes.id). |
| `module_id` | `moduleId` | `UUID` | NULL | FK → `learning_modules.id` (`ON DELETE RESTRICT`) | `—` | Referência ao módulo de aprendizagem prática (learning_modules.id). |
| `risk_level` | `riskLevel` | `ENUM (RiskLevel)` | NOT NULL | — | `—` | Campo `risk_level` da entidade `academic_alerts` (tipo `RiskLevel`). |
| `alert_category` | `alertCategory` | `ENUM (AlertCategory)` | NOT NULL | — | `—` | Campo `alert_category` da entidade `academic_alerts` (tipo `AlertCategory`). |
| `explainable_reason` | `explainableReason` | `TEXT` | NOT NULL | — | `—` | Campo `explainable_reason` da entidade `academic_alerts` (tipo `String`). |
| `metric_snapshot` | `metricSnapshot` | `JSONB` | NOT NULL | — | `—` | Campo `metric_snapshot` da entidade `academic_alerts` (tipo `Json`). |
| `status` | `status` | `ENUM (AlertStatus)` | NOT NULL | — | `ACTIVE` | Estado atual do ciclo de vida do registro conforme enumeração SQL. |
| `resolved_by` | `resolvedBy` | `UUID` | NULL | FK → `users.id` (`ON DELETE SETNULL`) | `—` | Campo `resolved_by` da entidade `academic_alerts` (tipo `String`). |
| `resolution_notes` | `resolutionNotes` | `TEXT` | NULL | — | `—` | Campo `resolution_notes` da entidade `academic_alerts` (tipo `String`). |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_academic_alerts_student`, `fk_academic_alerts_enrollment`, `fk_academic_alerts_class`, `fk_academic_alerts_module`, `fk_academic_alerts_resolver`
- **CHECK Constraints**: `chk_academic_alerts_reason_not_empty`; `chk_academic_alerts_metric_snapshot_object`
- **Índices**: `idx_academic_alerts_class_status_risk`, `idx_academic_alerts_student_status`, `idx_academic_alerts_enrollment_status`, `idx_academic_alerts_module`, `idx_academic_alerts_metric_snapshot_gin`, `idx_academic_alerts_class_risk_level`, `idx_academic_alerts_active_priority`
- **Triggers**: `trg_academic_alerts_validate_integrity`

### 4.26. `explainable_diagnostics` (Modelo Prisma: `ExplainableDiagnostic` | Padrão)

> Diagnósticos comparativos entre autoavaliação e evidência prática docente.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `student_id` | `studentId` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Referência ao estudante titular (users.id). |
| `class_id` | `classId` | `UUID` | NOT NULL | FK → `classes.id` (`ON DELETE RESTRICT`) | `—` | Referência à turma acadêmica (classes.id). |
| `module_id` | `moduleId` | `UUID` | NOT NULL | FK → `learning_modules.id` (`ON DELETE RESTRICT`) | `—` | Referência ao módulo de aprendizagem prática (learning_modules.id). |
| `competency_id` | `competencyId` | `UUID` | NULL | FK → `competencies.id` (`ON DELETE RESTRICT`) | `—` | Referência à competência técnica avaliada (competencies.id). |
| `self_perceived_level` | `selfPerceivedLevel` | `DECIMAL(3, 2)` | NOT NULL | — | `—` | Campo `self_perceived_level` da entidade `explainable_diagnostics` (tipo `Decimal`). |
| `teacher_verified_level` | `teacherVerifiedLevel` | `DECIMAL(3, 2)` | NOT NULL | — | `—` | Campo `teacher_verified_level` da entidade `explainable_diagnostics` (tipo `Decimal`). |
| `discrepancy_gap` | `discrepancyGap` | `DECIMAL(3, 2)` | NOT NULL | — | `—` | Campo `discrepancy_gap` da entidade `explainable_diagnostics` (tipo `Decimal`). |
| `diagnostic_type` | `diagnosticType` | `ENUM (DiagnosticType)` | NOT NULL | — | `—` | Campo `diagnostic_type` da entidade `explainable_diagnostics` (tipo `DiagnosticType`). |
| `explanation_text` | `explanationText` | `TEXT` | NOT NULL | — | `—` | Campo `explanation_text` da entidade `explainable_diagnostics` (tipo `String`). |
| `limitations_note` | `limitationsNote` | `TEXT` | NOT NULL | — | `—` | Campo `limitations_note` da entidade `explainable_diagnostics` (tipo `String`). |
| `recommended_action` | `recommendedAction` | `TEXT` | NOT NULL | — | `—` | Campo `recommended_action` da entidade `explainable_diagnostics` (tipo `String`). |
| `generated_at` | `generatedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Campo `generated_at` da entidade `explainable_diagnostics` (tipo `DateTime`). |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_diagnostics_student`, `fk_diagnostics_class`, `fk_diagnostics_module`, `fk_diagnostics_competency`
- **CHECK Constraints**: `chk_diagnostics_self_level`; `chk_diagnostics_teacher_level`; `chk_diagnostics_gap_range`; `chk_diagnostics_explanation_not_empty`; `chk_diagnostics_limitations_not_empty`; `chk_diagnostics_action_not_empty`
- **Índices**: `idx_explainable_diagnostics_class_type`, `idx_explainable_diagnostics_student_module`, `idx_explainable_diagnostics_competency`
- **Triggers**: `trg_explainable_diagnostics_compute_and_validate`

### 4.27. `student_milestone_history` (Modelo Prisma: `StudentMilestoneHistory` | Padrão)

> Linha do tempo de marcos acadêmicos e evolução do estudante.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `student_id` | `studentId` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Referência ao estudante titular (users.id). |
| `enrollment_id` | `enrollmentId` | `UUID` | NOT NULL | FK → `enrollments.id` (`ON DELETE RESTRICT`) | `—` | Referência à matrícula do estudante na turma (enrollments.id). |
| `module_id` | `moduleId` | `UUID` | NULL | FK → `learning_modules.id` (`ON DELETE RESTRICT`) | `—` | Referência ao módulo de aprendizagem prática (learning_modules.id). |
| `milestone_type` | `milestoneType` | `ENUM (MilestoneType)` | NOT NULL | — | `—` | Campo `milestone_type` da entidade `student_milestone_history` (tipo `MilestoneType`). |
| `title` | `title` | `VARCHAR(150)` | NOT NULL | — | `—` | Título descritivo do item no domínio acadêmico. |
| `description` | `description` | `TEXT` | NULL | — | `—` | Descrição detalhada ou ementa técnica. |
| `metadata` | `metadata` | `JSONB` | NULL | — | `—` | Campo `metadata` da entidade `student_milestone_history` (tipo `Json`). |
| `achieved_at` | `achievedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Campo `achieved_at` da entidade `student_milestone_history` (tipo `DateTime`). |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_milestone_history_student`, `fk_milestone_history_enrollment`, `fk_milestone_history_module`
- **CHECK Constraints**: `chk_milestone_history_title_not_empty`; `chk_milestone_history_metadata_object`
- **Índices**: `idx_milestone_history_student_achieved`, `idx_milestone_history_enrollment_achieved`, `idx_milestone_history_module`, `idx_milestone_history_type`
- **Triggers**: `trg_student_milestone_history_validate_integrity`

### 4.28. `class_announcements` (Modelo Prisma: `ClassAnnouncement` | Padrão)

> Mural oficial de comunicados e avisos da turma/disciplina.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `class_id` | `classId` | `UUID` | NOT NULL | FK → `classes.id` (`ON DELETE RESTRICT`) | `—` | Referência à turma acadêmica (classes.id). |
| `subject_id` | `subjectId` | `UUID` | NULL | FK → `subjects.id` (`ON DELETE RESTRICT`) | `—` | Referência à disciplina técnica (subjects.id). |
| `author_id` | `authorId` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Campo `author_id` da entidade `class_announcements` (tipo `String`). |
| `title` | `title` | `VARCHAR(150)` | NOT NULL | — | `—` | Título descritivo do item no domínio acadêmico. |
| `content` | `content` | `TEXT` | NOT NULL | — | `—` | Campo `content` da entidade `class_announcements` (tipo `String`). |
| `priority` | `priority` | `ENUM (AnnouncementPriority)` | NOT NULL | — | `NORMAL` | Campo `priority` da entidade `class_announcements` (tipo `AnnouncementPriority`). |
| `is_pinned` | `isPinned` | `BOOLEAN` | NOT NULL | — | `false` | Campo `is_pinned` da entidade `class_announcements` (tipo `Boolean`). |
| `published_at` | `publishedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Campo `published_at` da entidade `class_announcements` (tipo `DateTime`). |
| `expires_at` | `expiresAt` | `TIMESTAMPTZ(6)` | NULL | — | `—` | Campo `expires_at` da entidade `class_announcements` (tipo `DateTime`). |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_announcements_class`, `fk_announcements_subject`, `fk_announcements_author`
- **CHECK Constraints**: `chk_announcements_title_not_empty`; `chk_announcements_content_not_empty`; `chk_announcements_expiration`
- **Índices**: `idx_class_announcements_feed`, `idx_class_announcements_priority`, `idx_class_announcements_author`, `idx_class_announcements_pinned`
- **Triggers**: `trg_class_announcements_validate_integrity`

### 4.29. `help_requests` (Modelo Prisma: `HelpRequest` | 🔒 RLS Ativo)

> Chamados confidenciais de apoio técnico/pedagógico abertos por estudantes (RLS).

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `student_id` | `studentId` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Referência ao estudante titular (users.id). |
| `enrollment_id` | `enrollmentId` | `UUID` | NOT NULL | FK → `enrollments.id` (`ON DELETE RESTRICT`) | `—` | Referência à matrícula do estudante na turma (enrollments.id). |
| `subject_id` | `subjectId` | `UUID` | NOT NULL | FK → `subjects.id` (`ON DELETE RESTRICT`) | `—` | Referência à disciplina técnica (subjects.id). |
| `module_id` | `moduleId` | `UUID` | NULL | FK → `learning_modules.id` (`ON DELETE RESTRICT`) | `—` | Referência ao módulo de aprendizagem prática (learning_modules.id). |
| `assigned_teacher_id` | `assignedTeacherId` | `UUID` | NULL | FK → `users.id` (`ON DELETE SETNULL`) | `—` | Campo `assigned_teacher_id` da entidade `help_requests` (tipo `String`). |
| `category` | `category` | `ENUM (HelpRequestCategory)` | NOT NULL | — | `—` | Campo `category` da entidade `help_requests` (tipo `HelpRequestCategory`). |
| `subject_title` | `subjectTitle` | `VARCHAR(150)` | NOT NULL | — | `—` | Campo `subject_title` da entidade `help_requests` (tipo `String`). |
| `description` | `description` | `TEXT` | NOT NULL | — | `—` | Descrição detalhada ou ementa técnica. |
| `is_confidential` | `isConfidential` | `BOOLEAN` | NOT NULL | — | `true` | Campo `is_confidential` da entidade `help_requests` (tipo `Boolean`). |
| `status` | `status` | `ENUM (HelpRequestStatus)` | NOT NULL | — | `OPEN` | Estado atual do ciclo de vida do registro conforme enumeração SQL. |
| `resolution_summary` | `resolutionSummary` | `TEXT` | NULL | — | `—` | Campo `resolution_summary` da entidade `help_requests` (tipo `String`). |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |
| `updated_at` | `updatedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC da última atualização. |
| `closed_at` | `closedAt` | `TIMESTAMPTZ(6)` | NULL | — | `—` | Campo `closed_at` da entidade `help_requests` (tipo `DateTime`). |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_help_requests_student`, `fk_help_requests_enrollment`, `fk_help_requests_subject`, `fk_help_requests_module`, `fk_help_requests_teacher`
- **CHECK Constraints**: `chk_help_requests_title_not_empty`; `chk_help_requests_desc_not_empty`; `chk_help_requests_closed_at_consistency`
- **Índices**: `idx_help_requests_teacher_status`, `idx_help_requests_student_status`, `idx_help_requests_enrollment_status`, `idx_help_requests_open_queue`
- **Triggers**: `trg_help_requests_validate_integrity`

### 4.30. `pedagogical_notes` (Modelo Prisma: `PedagogicalNote` | 🔒 RLS Ativo)

> Observações pedagógicas restritas e criptografadas AES-256-GCM + Fernet (RLS).

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `student_id` | `studentId` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Referência ao estudante titular (users.id). |
| `enrollment_id` | `enrollmentId` | `UUID` | NOT NULL | FK → `enrollments.id` (`ON DELETE RESTRICT`) | `—` | Referência à matrícula do estudante na turma (enrollments.id). |
| `author_id` | `authorId` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Campo `author_id` da entidade `pedagogical_notes` (tipo `String`). |
| `visibility_scope` | `visibilityScope` | `ENUM (NoteVisibilityScope)` | NOT NULL | — | `PRIVATE_AUTHOR` | Campo `visibility_scope` da entidade `pedagogical_notes` (tipo `NoteVisibilityScope`). |
| `category` | `category` | `ENUM (NoteCategory)` | NOT NULL | — | `—` | Campo `category` da entidade `pedagogical_notes` (tipo `NoteCategory`). |
| `note_content` | `noteContent` | `TEXT` | NOT NULL | — | `—` | Campo `note_content` da entidade `pedagogical_notes` (tipo `String`). |
| `requires_followup` | `requiresFollowup` | `BOOLEAN` | NOT NULL | — | `false` | Campo `requires_followup` da entidade `pedagogical_notes` (tipo `Boolean`). |
| `followup_date` | `followupDate` | `DATE` | NULL | — | `—` | Campo `followup_date` da entidade `pedagogical_notes` (tipo `DateTime`). |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |
| `updated_at` | `updatedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC da última atualização. |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_pedagogical_notes_student`, `fk_pedagogical_notes_enrollment`, `fk_pedagogical_notes_author`
- **CHECK Constraints**: `chk_pedagogical_notes_content_not_empty`; `chk_pedagogical_notes_followup_consistency`
- **Índices**: `idx_pedagogical_notes_student_created`, `idx_pedagogical_notes_enrollment_scope`, `idx_pedagogical_notes_author_followup`
- **Triggers**: `trg_pedagogical_notes_validate_integrity`, `trg_pedagogical_notes_audit_trail`

### 4.31. `chat_messages` (Modelo Prisma: `ChatMessage` | 🔒 RLS Ativo)

> Mensagens internas trocadas dentro de um chamado confidencial de apoio (RLS).

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `help_request_id` | `helpRequestId` | `UUID` | NOT NULL | FK → `help_requests.id` (`ON DELETE CASCADE`) | `—` | Campo `help_request_id` da entidade `chat_messages` (tipo `String`). |
| `sender_id` | `senderId` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Campo `sender_id` da entidade `chat_messages` (tipo `String`). |
| `message_body` | `messageBody` | `TEXT` | NOT NULL | — | `—` | Campo `message_body` da entidade `chat_messages` (tipo `String`). |
| `is_read` | `isRead` | `BOOLEAN` | NOT NULL | — | `false` | Campo `is_read` da entidade `chat_messages` (tipo `Boolean`). |
| `read_at` | `readAt` | `TIMESTAMPTZ(6)` | NULL | — | `—` | Campo `read_at` da entidade `chat_messages` (tipo `DateTime`). |
| `sent_at` | `sentAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Campo `sent_at` da entidade `chat_messages` (tipo `DateTime`). |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_chat_messages_help_request`, `fk_chat_messages_sender`
- **CHECK Constraints**: `chk_chat_messages_body_not_empty`; `chk_chat_messages_read_consistency`; `chk_chat_messages_read_after_sent`
- **Índices**: `idx_chat_messages_request_sent`, `idx_chat_messages_unread`
- **Triggers**: `trg_chat_messages_validate_integrity`

### 4.32. `gamification_badges` (Modelo Prisma: `GamificationBadge` | Padrão)

> Catálogo de insígnias/conquistas pedagógicas transparentes.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `code` | `code` | `VARCHAR(60)` | NOT NULL | UNIQUE | `—` | Código identificador único institucional. |
| `title` | `title` | `VARCHAR(120)` | NOT NULL | — | `—` | Título descritivo do item no domínio acadêmico. |
| `description` | `description` | `TEXT` | NOT NULL | — | `—` | Descrição detalhada ou ementa técnica. |
| `criteria_explanation` | `criteriaExplanation` | `TEXT` | NOT NULL | — | `—` | Campo `criteria_explanation` da entidade `gamification_badges` (tipo `String`). |
| `icon_name` | `iconName` | `VARCHAR(80)` | NOT NULL | — | `—` | Campo `icon_name` da entidade `gamification_badges` (tipo `String`). |
| `xp_reward` | `xpReward` | `INTEGER` | NOT NULL | — | `50` | Campo `xp_reward` da entidade `gamification_badges` (tipo `Int`). |
| `competency_id` | `competencyId` | `UUID` | NULL | FK → `competencies.id` (`ON DELETE RESTRICT`) | `—` | Referência à competência técnica avaliada (competencies.id). |
| `is_active` | `isActive` | `BOOLEAN` | NOT NULL | — | `true` | Indica se o registro está ativo para operação no sistema. |
| `created_at` | `createdAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Carimbo temporal UTC de criação do registro. |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_gamification_badges_competency`
- **CHECK Constraints**: `chk_gamification_badges_code_format`; `chk_gamification_badges_title_not_empty`; `chk_gamification_badges_description_not_empty`; `chk_gamification_badges_criteria_not_empty`; `chk_gamification_badges_icon_not_empty`; `chk_gamification_badges_xp_positive`
- **Índices**: `idx_gamification_badges_active_competency`, `idx_gamification_badges_xp`, `idx_gamification_badges_active_code`

### 4.33. `student_achievements` (Modelo Prisma: `StudentAchievement` | Padrão)

> Insígnias desbloqueadas por cada estudante.

| Coluna (`PostgreSQL`) | Campo (`Prisma`) | Tipo SQL | Nulo? | Chave / Restrição | Default | Descrição Semântica |
|---|---|---|:---:|---|---|---|
| `id` | `id` | `UUID` | NOT NULL | PK | `dbgenerated("gen_random_uuid(` | Identificador único UUID v4 (chave primária). |
| `student_id` | `studentId` | `UUID` | NOT NULL | FK → `users.id` (`ON DELETE RESTRICT`) | `—` | Referência ao estudante titular (users.id). |
| `enrollment_id` | `enrollmentId` | `UUID` | NOT NULL | FK → `enrollments.id` (`ON DELETE RESTRICT`) | `—` | Referência à matrícula do estudante na turma (enrollments.id). |
| `badge_id` | `badgeId` | `UUID` | NOT NULL | FK → `gamification_badges.id` (`ON DELETE RESTRICT`) | `—` | Campo `badge_id` da entidade `student_achievements` (tipo `String`). |
| `unlocked_at` | `unlockedAt` | `TIMESTAMPTZ(6)` | NOT NULL | — | `now(` | Campo `unlocked_at` da entidade `student_achievements` (tipo `DateTime`). |
| `origin_reference` | `originReference` | `VARCHAR(150)` | NOT NULL | — | `—` | Campo `origin_reference` da entidade `student_achievements` (tipo `String`). |

**Constraints, Índices e Triggers:**
- **Chaves Estrangeiras (SQL)**: `fk_student_achievements_student`, `fk_student_achievements_enrollment`, `fk_student_achievements_badge`
- **CHECK Constraints**: `chk_student_achievements_origin_not_empty`
- **Índices**: `idx_student_achievements_student_unlocked`, `idx_student_achievements_enrollment`, `idx_student_achievements_badge`
- **Triggers**: `trg_student_achievements_validate_integrity`
