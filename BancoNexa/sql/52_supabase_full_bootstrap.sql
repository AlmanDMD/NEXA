-- =============================================================================
-- PROJETO NEXA — BOOTSTRAP COMPLETO PARA SUPABASE (POSTGRESQL 16)
-- Gerado a partir das 41 migrations oficiais em prisma/migrations/
-- + Seed de credenciais institucionais padrão + Hardening RLS para PostgREST
-- =============================================================================
-- Seguro para execução no Supabase SQL Editor (idempotente).
-- =============================================================================


-- >>> MIGRATION: 20261104000000_init_migration_control
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA INICIAL (DB-004)
-- Versão: 20261104000000_init_migration_control
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================

-- 1. Garantir extensão pgcrypto para geração de UUID v4 nativo (gen_random_uuid)
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Criar tabela de controle de versão de migrations SQL (snake_case)
CREATE TABLE IF NOT EXISTS schema_migrations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    version VARCHAR(100) NOT NULL,
    migration_name VARCHAR(255) NOT NULL,
    checksum_sha256 VARCHAR(64) NOT NULL,
    execution_time_ms INTEGER NOT NULL DEFAULT 0,
    applied_by VARCHAR(100) NOT NULL DEFAULT 'docker-sql-runner',
    applied_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_schema_migrations_version UNIQUE (version),
    CONSTRAINT chk_schema_migrations_exec_time CHECK (execution_time_ms >= 0)
);

CREATE INDEX IF NOT EXISTS idx_schema_migrations_applied_at
    ON schema_migrations (applied_at DESC);


-- >>> MIGRATION: 20261104010000_create_global_system_enums
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: ENUMERAÇÕES GLOBAIS (DB-005)
-- Versão: 20261104010000_create_global_system_enums
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Cria de forma idempotente os tipos ENUM nativos do PostgreSQL 16 garantindo
-- performance superior, armazenamento compacto (4 bytes por valor) e rejeição
-- imediata de valores inválidos no nível do motor SQL.
-- =============================================================================

-- 1. Role -> user_role_enum (ADMIN, COORDINATOR, TEACHER, STUDENT)
DO $$ BEGIN
    CREATE TYPE user_role_enum AS ENUM ('ADMIN', 'COORDINATOR', 'TEACHER', 'STUDENT');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 2. EnrollmentStatus -> enrollment_status_enum (ACTIVE, COMPLETED, DROPPED, SUSPENDED)
DO $$ BEGIN
    CREATE TYPE enrollment_status_enum AS ENUM ('ACTIVE', 'COMPLETED', 'DROPPED', 'SUSPENDED');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 3. RiskLevel -> risk_level_enum (LOW, MODERATE, HIGH, CRITICAL)
DO $$ BEGIN
    CREATE TYPE risk_level_enum AS ENUM ('LOW', 'MODERATE', 'HIGH', 'CRITICAL');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 4. SubmissionStatus -> submission_status_enum (PENDING, SUBMITTED, EVALUATED, LATE)
DO $$ BEGIN
    CREATE TYPE submission_status_enum AS ENUM ('PENDING', 'SUBMITTED', 'EVALUATED', 'LATE');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 5. HelpRequestStatus -> help_request_status_enum (OPEN, IN_PROGRESS, RESOLVED, CLOSED)
DO $$ BEGIN
    CREATE TYPE help_request_status_enum AS ENUM ('OPEN', 'IN_PROGRESS', 'RESOLVED', 'CLOSED');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 6. Shift -> shift_enum (MORNING, AFTERNOON, NIGHT)
DO $$ BEGIN
    CREATE TYPE shift_enum AS ENUM ('MORNING', 'AFTERNOON', 'NIGHT');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 7. ClassStatus -> class_status_enum (PLANNING, ACTIVE, COMPLETED, ARCHIVED)
DO $$ BEGIN
    CREATE TYPE class_status_enum AS ENUM ('PLANNING', 'ACTIVE', 'COMPLETED', 'ARCHIVED');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 8. CompetencyCategory -> competency_category_enum (TECHNICAL, SAFETY, PROCEDURAL)
DO $$ BEGIN
    CREATE TYPE competency_category_enum AS ENUM ('TECHNICAL', 'SAFETY', 'PROCEDURAL');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 9. AttendanceStatus -> attendance_status_enum (PRESENT, ABSENT, LATE, JUSTIFIED)
DO $$ BEGIN
    CREATE TYPE attendance_status_enum AS ENUM ('PRESENT', 'ABSENT', 'LATE', 'JUSTIFIED');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 10. AssessmentType -> assessment_type_enum (EXAM, MICRO_EVALUATION, PROJECT)
DO $$ BEGIN
    CREATE TYPE assessment_type_enum AS ENUM ('EXAM', 'MICRO_EVALUATION', 'PROJECT');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 11. AlertCategory -> alert_category_enum (ATTENDANCE, GRADE_DROP, PENDING_TASKS, SELF_EVAL_GAP)
DO $$ BEGIN
    CREATE TYPE alert_category_enum AS ENUM ('ATTENDANCE', 'GRADE_DROP', 'PENDING_TASKS', 'SELF_EVAL_GAP');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 12. AlertStatus -> alert_status_enum (ACTIVE, ACKNOWLEDGED, RESOLVED)
DO $$ BEGIN
    CREATE TYPE alert_status_enum AS ENUM ('ACTIVE', 'ACKNOWLEDGED', 'RESOLVED');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 13. DiagnosticType -> diagnostic_type_enum
DO $$ BEGIN
    CREATE TYPE diagnostic_type_enum AS ENUM ('ALIGNED', 'OVERCONFIDENCE_RISK', 'UNDERCONFIDENCE_SUPPORT', 'INSUFFICIENT_EVIDENCE');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 14. MilestoneType -> milestone_type_enum
DO $$ BEGIN
    CREATE TYPE milestone_type_enum AS ENUM ('MODULE_COMPLETED', 'SKILL_LEVEL_UP', 'PERFECT_ATTENDANCE', 'RECOVERY_ACHIEVED');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 15. AnnouncementPriority -> announcement_priority_enum (NORMAL, IMPORTANT, URGENT)
DO $$ BEGIN
    CREATE TYPE announcement_priority_enum AS ENUM ('NORMAL', 'IMPORTANT', 'URGENT');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 16. HelpRequestCategory -> help_request_category_enum
DO $$ BEGIN
    CREATE TYPE help_request_category_enum AS ENUM ('TECHNICAL_DOUBT', 'PRACTICAL_DIFFICULTY', 'PERSONAL_PEDAGOGICAL');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 17. NoteVisibilityScope -> note_visibility_scope_enum
DO $$ BEGIN
    CREATE TYPE note_visibility_scope_enum AS ENUM ('PRIVATE_AUTHOR', 'TEACHERS_AND_COORD', 'COORDINATION_ONLY');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 18. NoteCategory -> note_category_enum
DO $$ BEGIN
    CREATE TYPE note_category_enum AS ENUM ('INTERVENTION', 'MENTORING', 'BEHAVIORAL', 'ACCOMMODATION');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;


-- >>> MIGRATION: 20261105000000_create_users_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: TABELA DE USUÁRIOS (DB-006)
-- Versão: 20261105000000_create_users_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a entidade central de autenticação (`users`) com:
-- 1. Identificador universal UUID v4 nativo (`gen_random_uuid()`).
-- 2. E-mail único (`uq_users_email`), indexado (`idx_users_email`) e normalizado
--    obrigatoriamente em minúsculo (lowercased) via Trigger e CHECK constraint.
-- 3. Proteção contra senha em texto puro: `password_hash` NOT NULL validado por
--    expressão regular exigindo formato de hash criptográfico (Bcrypt / Argon2).
-- 4. Papel RBAC (`user_role_enum`) com padrão `'STUDENT'` e controle `is_active`.
-- =============================================================================

-- 1. Garantir extensão pgcrypto e tipo user_role_enum (pré-requisito DB-005)
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

DO $$ BEGIN
    CREATE TYPE user_role_enum AS ENUM ('ADMIN', 'COORDINATOR', 'TEACHER', 'STUDENT');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 2. Criar tabela central de autenticação `users`
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role user_role_enum NOT NULL DEFAULT 'STUDENT',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Unicidade estrita de e-mail (dispara SQLSTATE 23505 / Prisma P2002 em duplicatas)
    CONSTRAINT uq_users_email UNIQUE (email),

    -- Regra de negócio: e-mail obrigatoriamente em minúsculo (lowercased) e válido
    CONSTRAINT chk_users_email_lowercase CHECK (
        email = LOWER(BTRIM(email))
        AND POSITION('@' IN email) > 1
    ),

    -- Regra de segurança: rejeita armazenamento de senha em texto puro no banco
    -- Aceita apenas hashes criptográficos Bcrypt ($2a$, $2b$, $2y$), Argon2 ($argon2...) ou PBKDF2/Scrypt (>= 50 chars)
    CONSTRAINT chk_users_password_hash_not_plaintext CHECK (
        CHAR_LENGTH(BTRIM(password_hash)) >= 50
        AND password_hash ~ '^(\$2[aby]\$|\$argon2|\$pbkdf2|pbkdf2:|scrypt:)'
    )
);

-- 3. Criar índices B-Tree para busca rápida no login e filtros RBAC
CREATE INDEX IF NOT EXISTS idx_users_email
    ON users USING BTREE (email);

CREATE UNIQUE INDEX IF NOT EXISTS idx_users_email_lower
    ON users (LOWER(email));

CREATE INDEX IF NOT EXISTS idx_users_role_is_active
    ON users USING BTREE (role, is_active);

-- 4. Função e Trigger PL/pgSQL para normalizar e-mail (lowercased) e atualizar updated_at
CREATE OR REPLACE FUNCTION fn_users_normalize_and_touch()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.email IS NOT NULL THEN
        NEW.email := LOWER(BTRIM(NEW.email));
    END IF;

    IF TG_OP = 'UPDATE' THEN
        NEW.updated_at := CURRENT_TIMESTAMP;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_users_normalize_and_touch ON users;

CREATE TRIGGER trg_users_normalize_and_touch
    BEFORE INSERT OR UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION fn_users_normalize_and_touch();


-- >>> MIGRATION: 20261105010000_create_user_profiles_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: PERFIS DE USUÁRIO (DB-007)
-- Versão: 20261105010000_create_user_profiles_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `user_profiles` para separar dados pessoais identificáveis
-- (PII) das credenciais de login (`users`), atendendo ao princípio de minimização
-- e anonimização futura da LGPD (DB-049):
-- 1. Relacionamento estrito 1:1 com `users` (`uq_user_profiles_user_id`) e
--    exclusão em cascata (`ON DELETE CASCADE`).
-- 2. Matrícula / Registro Funcional SENAI único (`uq_user_profiles_registration_number`).
-- 3. Índices B-Tree em `registration_number` e `full_name` para buscas rápidas da secretaria.
-- =============================================================================

-- 1. Garantir extensão pgcrypto para geração de UUID v4 nativo
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Criar tabela de perfis de usuário (`user_profiles`)
CREATE TABLE IF NOT EXISTS user_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    full_name VARCHAR(150) NOT NULL,
    registration_number VARCHAR(50) NOT NULL,
    phone VARCHAR(25),
    avatar_url VARCHAR(500),
    bio TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Garante cardinalidade estrita 1:1 com a tabela `users`
    CONSTRAINT uq_user_profiles_user_id UNIQUE (user_id),

    -- Garante unicidade da matrícula / registro funcional SENAI no sistema
    CONSTRAINT uq_user_profiles_registration_number UNIQUE (registration_number),

    -- Validações de integridade de campos obrigatórios não vazios
    CONSTRAINT chk_user_profiles_full_name_not_empty CHECK (CHAR_LENGTH(BTRIM(full_name)) >= 2),
    CONSTRAINT chk_user_profiles_registration_not_empty CHECK (CHAR_LENGTH(BTRIM(registration_number)) >= 3),

    -- Chave estrangeira 1:1 com deleção em cascata (ON DELETE CASCADE)
    CONSTRAINT fk_user_profiles_user
        FOREIGN KEY (user_id) REFERENCES users (id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- 3. Criar índices B-Tree para agilizar buscas da secretaria acadêmica e coordenação
CREATE INDEX IF NOT EXISTS idx_user_profiles_registration_number
    ON user_profiles USING BTREE (registration_number);

CREATE INDEX IF NOT EXISTS idx_user_profiles_full_name
    ON user_profiles USING BTREE (full_name);

-- 4. Função e Trigger PL/pgSQL para padronizar registration_number (UPPER/TRIM) e atualizar updated_at
CREATE OR REPLACE FUNCTION fn_user_profiles_normalize_and_touch()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.registration_number IS NOT NULL THEN
        NEW.registration_number := UPPER(BTRIM(NEW.registration_number));
    END IF;

    IF NEW.full_name IS NOT NULL THEN
        NEW.full_name := BTRIM(NEW.full_name);
    END IF;

    IF TG_OP = 'UPDATE' THEN
        NEW.updated_at := CURRENT_TIMESTAMP;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_user_profiles_normalize_and_touch ON user_profiles;

CREATE TRIGGER trg_user_profiles_normalize_and_touch
    BEFORE INSERT OR UPDATE ON user_profiles
    FOR EACH ROW
    EXECUTE FUNCTION fn_user_profiles_normalize_and_touch();


-- >>> MIGRATION: 20261105020000_create_auth_sessions_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: SESSÕES E REFRESH TOKENS (DB-008)
-- Versão: 20261105020000_create_auth_sessions_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `auth_sessions` para renovação segura de sessões JWT,
-- rastreamento de dispositivos e revogação imediata (Logout / Anti-Theft):
-- 1. Chave estrangeira `user_id` para `users(id)` com `ON DELETE CASCADE`.
-- 2. Proteção estrita contra token em texto puro: `refresh_token_hash` validado
--    por regex exigindo exclusivamente hash SHA-256 hexadecimal de 64 caracteres.
-- 3. Constraint verificável de expiração (`chk_auth_sessions_expiration: expires_at > created_at`).
-- 4. Índices B-Tree de alta performance em `is_revoked`, `refresh_token_hash` e
--    índice parcial para sessões ativas (`WHERE is_revoked = FALSE`).
-- =============================================================================

-- 1. Garantir extensão pgcrypto para geração de UUID v4 e SHA-256
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Criar tabela de sessões e Refresh Tokens (`auth_sessions`)
CREATE TABLE IF NOT EXISTS auth_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    refresh_token_hash VARCHAR(255) NOT NULL,
    user_agent VARCHAR(500),
    ip_address VARCHAR(45),
    expires_at TIMESTAMPTZ NOT NULL,
    is_revoked BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Unicidade absoluta do hash SHA-256 do Refresh Token
    CONSTRAINT uq_auth_sessions_token_hash UNIQUE (refresh_token_hash),

    -- Critério de Aceitação 3: Constraint de expiração verificável
    CONSTRAINT chk_auth_sessions_expiration CHECK (expires_at > created_at),

    -- Observação Técnica: O token nunca é salvo puro, apenas o hash SHA-256 (64 hex chars)
    CONSTRAINT chk_auth_sessions_sha256_hash CHECK (
        refresh_token_hash ~ '^[a-f0-9]{64}$'
    ),

    -- Critério de Aceitação 1: Chave estrangeira para users(id)
    CONSTRAINT fk_auth_sessions_user
        FOREIGN KEY (user_id) REFERENCES users (id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- 3. Criar índices B-Tree e Índice Parcial para consulta ultra-rápida no middleware de Auth
CREATE INDEX IF NOT EXISTS idx_auth_sessions_refresh_token_hash
    ON auth_sessions USING BTREE (refresh_token_hash);

CREATE INDEX IF NOT EXISTS idx_auth_sessions_is_revoked
    ON auth_sessions USING BTREE (is_revoked);

CREATE INDEX IF NOT EXISTS idx_auth_sessions_user_revoked_expires
    ON auth_sessions USING BTREE (user_id, is_revoked, expires_at);

CREATE INDEX IF NOT EXISTS idx_auth_sessions_active_tokens
    ON auth_sessions USING BTREE (refresh_token_hash, expires_at)
    WHERE is_revoked = FALSE;

-- 4. Função e Trigger PL/pgSQL para normalizar hash SHA-256 em minúsculo
CREATE OR REPLACE FUNCTION fn_auth_sessions_normalize_hash()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.refresh_token_hash IS NOT NULL THEN
        NEW.refresh_token_hash := LOWER(BTRIM(NEW.refresh_token_hash));
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_auth_sessions_normalize_hash ON auth_sessions;

CREATE TRIGGER trg_auth_sessions_normalize_hash
    BEFORE INSERT OR UPDATE ON auth_sessions
    FOR EACH ROW
    EXECUTE FUNCTION fn_auth_sessions_normalize_hash();


-- >>> MIGRATION: 20261105030000_create_audit_logs_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: AUDITORIA E LOGS JSONB (DB-009)
-- Versão: 20261105030000_create_audit_logs_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `audit_logs` para governança acadêmica e conformidade LGPD:
-- 1. Campos `old_values` e `new_values` em tipo nativo `JSONB` com índices GIN
--    para buscas indexadas usando o operador de contenção `@>`.
-- 2. Chave estrangeira `user_id` opcional com `ON DELETE SET NULL` (sem deleção
--    em cascata, preservando 100% do histórico mesmo se um usuário for removido).
-- 3. Índice temporal `idx_audit_logs_created_at` (`created_at DESC`) para relatórios.
-- 4. Trigger de imutabilidade (`trg_audit_logs_prevent_delete`) impedindo exclusão
--    de registros de auditoria.
-- =============================================================================

-- 1. Garantir extensão pgcrypto para geração de UUID v4 nativo
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Criar tabela de auditoria (`audit_logs`)
CREATE TABLE IF NOT EXISTS audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID,
    action VARCHAR(100) NOT NULL,
    entity VARCHAR(100) NOT NULL,
    entity_id VARCHAR(100) NOT NULL,
    old_values JSONB,
    new_values JSONB,
    ip_address VARCHAR(45),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Validações de preenchimento mínimo dos identificadores do evento auditado
    CONSTRAINT chk_audit_logs_action_not_empty CHECK (CHAR_LENGTH(BTRIM(action)) >= 2),
    CONSTRAINT chk_audit_logs_entity_not_empty CHECK (CHAR_LENGTH(BTRIM(entity)) >= 2),
    CONSTRAINT chk_audit_logs_entity_id_not_empty CHECK (CHAR_LENGTH(BTRIM(entity_id)) >= 1),

    -- Critério de Aceitação 2: Sem deleção em cascata (ON DELETE SET NULL preserva o histórico)
    CONSTRAINT fk_audit_logs_user
        FOREIGN KEY (user_id) REFERENCES users (id)
        ON DELETE SET NULL ON UPDATE CASCADE
);

-- 3. Critério de Aceitação 3: Índice temporal em created_at e índices compostos de busca
CREATE INDEX IF NOT EXISTS idx_audit_logs_created_at
    ON audit_logs USING BTREE (created_at DESC);

CREATE INDEX IF NOT EXISTS idx_audit_logs_entity_reference
    ON audit_logs USING BTREE (entity, entity_id);

CREATE INDEX IF NOT EXISTS idx_audit_logs_user_created_at
    ON audit_logs USING BTREE (user_id, created_at DESC);

-- 4. Observação Técnica: Índices GIN nos campos JSONB para buscas indexadas com operador `@>`
CREATE INDEX IF NOT EXISTS idx_audit_logs_old_values_gin
    ON audit_logs USING GIN (old_values);

CREATE INDEX IF NOT EXISTS idx_audit_logs_new_values_gin
    ON audit_logs USING GIN (new_values);

-- 5. Função e Trigger PL/pgSQL para impedir exclusão física (DELETE) de logs de auditoria
CREATE OR REPLACE FUNCTION fn_audit_logs_prevent_delete()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE EXCEPTION 'Operacao bloqueada: registros da tabela audit_logs sao imutaveis e nao podem ser excluidos (Governanca/LGPD).'
        USING ERRCODE = '42501';
END;
$$;

DROP TRIGGER IF EXISTS trg_audit_logs_prevent_delete ON audit_logs;

CREATE TRIGGER trg_audit_logs_prevent_delete
    BEFORE DELETE ON audit_logs
    FOR EACH ROW
    EXECUTE FUNCTION fn_audit_logs_prevent_delete();


-- >>> MIGRATION: 20261118000000_create_courses_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: TABELA DE CURSOS TÉCNICOS (DB-011)
-- Versão: 20261118000000_create_courses_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `courses` para persistir os cursos técnicos oferecidos
-- pela unidade SENAI (ex.: Técnico em Mecânica, Eletromecânica, ADS):
-- 1. Identificador universal UUID v4 nativo (`gen_random_uuid()`).
-- 2. Código SENAI único (`uq_courses_code`, ex.: 'TEC-MEC-01'), normalizado em
--    caixa alta sem espaços extras e protegido por índice funcional único.
-- 3. Validação de carga horária estritamente positiva (`total_hours > 0`).
-- 4. Preservação de histórico via flag `is_active` (soft delete lógico).
-- 5. Proteção contra exclusão física caso existam turmas associadas em `classes`
--    (defesa em profundidade complementar ao `ON DELETE RESTRICT` de DB-012).
-- =============================================================================

-- 1. Garantir extensão pgcrypto para geração de UUID v4 nativo
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Criar tabela de cursos técnicos (`courses`)
CREATE TABLE IF NOT EXISTS courses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code VARCHAR(30) NOT NULL,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    total_hours INTEGER NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Critério de Aceitação 1: Código SENAI único (dispara SQLSTATE 23505 / Prisma P2002)
    CONSTRAINT uq_courses_code UNIQUE (code),

    -- Padronização de código SENAI (caixa alta, sem espaços extras, mínimo 3 caracteres)
    CONSTRAINT chk_courses_code_format CHECK (
        code = UPPER(BTRIM(code))
        AND CHAR_LENGTH(code) >= 3
    ),

    -- Validação de nome não vazio
    CONSTRAINT chk_courses_name_not_empty CHECK (
        CHAR_LENGTH(BTRIM(name)) >= 3
    ),

    -- Critério de Aceitação 2: Carga horária total estritamente maior que zero
    CONSTRAINT chk_courses_total_hours_positive CHECK (total_hours > 0)
);

-- 3. Criar índices B-Tree para busca por código, nome (autocompletar/paginação) e status ativo
CREATE INDEX IF NOT EXISTS idx_courses_code
    ON courses USING BTREE (code);

CREATE UNIQUE INDEX IF NOT EXISTS idx_courses_code_upper
    ON courses (UPPER(code));

CREATE INDEX IF NOT EXISTS idx_courses_name
    ON courses USING BTREE (name);

CREATE INDEX IF NOT EXISTS idx_courses_is_active
    ON courses USING BTREE (is_active);

-- 4. Função e Trigger PL/pgSQL para padronizar code (UPPER/TRIM), limpar textos e atualizar updated_at
CREATE OR REPLACE FUNCTION fn_courses_normalize_and_touch()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.code IS NOT NULL THEN
        NEW.code := UPPER(BTRIM(NEW.code));
    END IF;

    IF NEW.name IS NOT NULL THEN
        NEW.name := BTRIM(NEW.name);
    END IF;

    IF NEW.description IS NOT NULL THEN
        NEW.description := BTRIM(NEW.description);
    END IF;

    IF TG_OP = 'UPDATE' THEN
        NEW.updated_at := CURRENT_TIMESTAMP;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_courses_normalize_and_touch ON courses;

CREATE TRIGGER trg_courses_normalize_and_touch
    BEFORE INSERT OR UPDATE ON courses
    FOR EACH ROW
    EXECUTE FUNCTION fn_courses_normalize_and_touch();

-- 5. Observação Técnica: Impedir exclusão física de cursos com turmas associadas
-- Complementa a restrição ON DELETE RESTRICT definida em `classes.course_id` (DB-012)
CREATE OR REPLACE FUNCTION fn_courses_prevent_delete_with_classes()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_has_classes BOOLEAN := FALSE;
BEGIN
    IF to_regclass('public.classes') IS NOT NULL THEN
        EXECUTE 'SELECT EXISTS (SELECT 1 FROM public.classes WHERE course_id = $1)'
            INTO v_has_classes
            USING OLD.id;

        IF v_has_classes THEN
            RAISE EXCEPTION 'Operacao bloqueada: o curso "%" (%) possui turmas associadas e nao pode ser excluido fisicamente. Utilize desativacao logica (is_active = FALSE).', OLD.code, OLD.id
                USING ERRCODE = '23503';
        END IF;
    END IF;

    RETURN OLD;
END;
$$;

DROP TRIGGER IF EXISTS trg_courses_prevent_delete_with_classes ON courses;

CREATE TRIGGER trg_courses_prevent_delete_with_classes
    BEFORE DELETE ON courses
    FOR EACH ROW
    EXECUTE FUNCTION fn_courses_prevent_delete_with_classes();


-- >>> MIGRATION: 20261118010000_create_classes_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: TABELA DE TURMAS ACADÊMICAS (DB-012)
-- Versão: 20261118010000_create_classes_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `classes` para modelar as turmas letivas vinculadas a um
-- curso técnico (`courses`) e período letivo (ex.: '2026.1'):
-- 1. Chave estrangeira `course_id -> courses(id)` com `ON DELETE RESTRICT` e
--    `ON UPDATE CASCADE`, impedindo exclusão física de cursos com turmas.
-- 2. Restrição de unicidade composta `uq_classes_code_period` em `(code, period)`
--    + índice único funcional case-insensitive `idx_classes_code_period_upper`.
-- 3. Constraint temporal `chk_classes_date_range` exigindo `start_date < end_date`.
-- 4. Capacidade controlada (`max_students > 0 AND max_students <= 100`) e enums
--    nativos `shift_enum` (MORNING, AFTERNOON, NIGHT) e `class_status_enum`.
-- 5. Índice composto `idx_classes_course_period` em `(course_id, period)` para
--    consultas frequentes de turmas por curso e semestre letivo.
-- =============================================================================

-- 1. Garantir extensão pgcrypto e enums nativos (pré-requisito DB-005)
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

DO $$ BEGIN
    CREATE TYPE shift_enum AS ENUM ('MORNING', 'AFTERNOON', 'NIGHT');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
    CREATE TYPE class_status_enum AS ENUM ('PLANNING', 'ACTIVE', 'COMPLETED', 'ARCHIVED');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 2. Criar tabela de turmas acadêmicas (`classes`)
CREATE TABLE IF NOT EXISTS classes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    course_id UUID NOT NULL,
    code VARCHAR(40) NOT NULL,
    period VARCHAR(20) NOT NULL,
    shift shift_enum NOT NULL,
    max_students INTEGER NOT NULL DEFAULT 40,
    status class_status_enum NOT NULL DEFAULT 'PLANNING',
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Critério de Aceitação 2: Unicidade de código da turma por período letivo (SQLSTATE 23505 / P2002)
    CONSTRAINT uq_classes_code_period UNIQUE (code, period),

    -- Padronização de código da turma e período letivo não vazios
    CONSTRAINT chk_classes_code_format CHECK (
        code = UPPER(BTRIM(code))
        AND CHAR_LENGTH(code) >= 3
    ),
    CONSTRAINT chk_classes_period_not_empty CHECK (
        period = BTRIM(period)
        AND CHAR_LENGTH(period) >= 4
    ),

    -- Validação de capacidade de alunos na turma/oficina SENAI
    CONSTRAINT chk_classes_max_students CHECK (max_students > 0 AND max_students <= 100),

    -- Critério de Aceitação 3: Data de início estritamente anterior à data de término
    CONSTRAINT chk_classes_date_range CHECK (start_date < end_date),

    -- Critério de Aceitação 1: Chave estrangeira para courses com ON DELETE RESTRICT
    CONSTRAINT fk_classes_course
        FOREIGN KEY (course_id) REFERENCES courses (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 3. Observação Técnica: Índice composto em (course_id, period) e índices de suporte a filtros
CREATE INDEX IF NOT EXISTS idx_classes_course_period
    ON classes USING BTREE (course_id, period);

CREATE UNIQUE INDEX IF NOT EXISTS idx_classes_code_period_upper
    ON classes (UPPER(code), UPPER(period));

CREATE INDEX IF NOT EXISTS idx_classes_status_period
    ON classes USING BTREE (status, period);

CREATE INDEX IF NOT EXISTS idx_classes_shift
    ON classes USING BTREE (shift);

-- 4. Função e Trigger PL/pgSQL para padronizar code/period e atualizar updated_at
CREATE OR REPLACE FUNCTION fn_classes_normalize_and_touch()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.code IS NOT NULL THEN
        NEW.code := UPPER(BTRIM(NEW.code));
    END IF;

    IF NEW.period IS NOT NULL THEN
        NEW.period := BTRIM(NEW.period);
    END IF;

    IF TG_OP = 'UPDATE' THEN
        NEW.updated_at := CURRENT_TIMESTAMP;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_classes_normalize_and_touch ON classes;

CREATE TRIGGER trg_classes_normalize_and_touch
    BEFORE INSERT OR UPDATE ON classes
    FOR EACH ROW
    EXECUTE FUNCTION fn_classes_normalize_and_touch();


-- >>> MIGRATION: 20261118020000_create_subjects_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: TABELA DE DISCIPLINAS (DB-013)
-- Versão: 20261118020000_create_subjects_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `subjects` para estruturar as unidades curriculares
-- teórico-práticas que compõem a matriz dos cursos técnicos SENAI (ex.:
-- 'Metrologia Dimensional', 'Processos de Fabricação Mecânica'):
-- 1. Vínculo obrigatório a um curso (`course_id UUID NOT NULL`) com FK
--    `fk_subjects_course` (`ON DELETE RESTRICT ON UPDATE CASCADE`).
-- 2. Carga horária estritamente positiva (`chk_subjects_workload_positive`:
--    `workload_hours > 0`).
-- 3. Unicidade de código da disciplina por curso (`uq_subjects_course_code` +
--    índice funcional case-insensitive `idx_subjects_course_code_upper`).
-- 4. Índices em `name` (`idx_subjects_name` e `idx_subjects_name_lower` com
--    `text_pattern_ops`) para pesquisas autocompletar rápidas na secretaria/API.
-- 5. Suporte a ementa técnica (`syllabus TEXT`) e soft delete (`is_active`).
-- =============================================================================

-- 1. Garantir extensão pgcrypto para geração de UUID v4 nativo
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Criar tabela de disciplinas teórico-práticas (`subjects`)
CREATE TABLE IF NOT EXISTS subjects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    course_id UUID NOT NULL,
    code VARCHAR(50) NOT NULL,
    name VARCHAR(150) NOT NULL,
    workload_hours INTEGER NOT NULL,
    syllabus TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Unicidade de código de unidade curricular dentro de um mesmo curso
    CONSTRAINT uq_subjects_course_code UNIQUE (course_id, code),

    -- Padronização de código e nome não vazios
    CONSTRAINT chk_subjects_code_format CHECK (
        code = UPPER(BTRIM(code))
        AND CHAR_LENGTH(code) >= 2
    ),
    CONSTRAINT chk_subjects_name_not_empty CHECK (
        CHAR_LENGTH(BTRIM(name)) >= 3
    ),

    -- Critério de Aceitação 2: Carga horária estritamente positiva
    CONSTRAINT chk_subjects_workload_positive CHECK (workload_hours > 0),

    -- Critério de Aceitação 1: Disciplina vinculada obrigatoriamente a um curso
    CONSTRAINT fk_subjects_course
        FOREIGN KEY (course_id) REFERENCES courses (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 3. Critério de Aceitação 3: Índices em `name` para pesquisas autocompletar e filtros da API
CREATE INDEX IF NOT EXISTS idx_subjects_name
    ON subjects USING BTREE (name);

CREATE INDEX IF NOT EXISTS idx_subjects_name_lower
    ON subjects USING BTREE (LOWER(name) text_pattern_ops);

CREATE UNIQUE INDEX IF NOT EXISTS idx_subjects_course_code_upper
    ON subjects (course_id, UPPER(code));

CREATE INDEX IF NOT EXISTS idx_subjects_course_active
    ON subjects USING BTREE (course_id, is_active);

-- 4. Função e Trigger PL/pgSQL para padronizar code (UPPER/TRIM), limpar textos e atualizar updated_at
CREATE OR REPLACE FUNCTION fn_subjects_normalize_and_touch()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.code IS NOT NULL THEN
        NEW.code := UPPER(BTRIM(NEW.code));
    END IF;

    IF NEW.name IS NOT NULL THEN
        NEW.name := BTRIM(NEW.name);
    END IF;

    IF NEW.syllabus IS NOT NULL THEN
        NEW.syllabus := BTRIM(NEW.syllabus);
    END IF;

    IF TG_OP = 'UPDATE' THEN
        NEW.updated_at := CURRENT_TIMESTAMP;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_subjects_normalize_and_touch ON subjects;

CREATE TRIGGER trg_subjects_normalize_and_touch
    BEFORE INSERT OR UPDATE ON subjects
    FOR EACH ROW
    EXECUTE FUNCTION fn_subjects_normalize_and_touch();


-- >>> MIGRATION: 20261118030000_create_learning_modules_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: TABELA DE MÓDULOS PRÁTICOS (DB-014)
-- Versão: 20261118030000_create_learning_modules_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `learning_modules` para modelar a estrutura modular
-- prática característica do SENAI dentro de cada disciplina (ex.: 'Módulo de
-- Tornearia Cilíndrica', 'Metrologia com Micrômetro'):
-- 1. Vínculo obrigatório a uma disciplina (`subject_id UUID NOT NULL`) com FK
--    `fk_learning_modules_subject` (`ON DELETE CASCADE ON UPDATE CASCADE`).
-- 2. Sequência didática recomendada por disciplina (`order_index INTEGER > 0` +
--    unicidade composta `uq_learning_modules_subject_order (subject_id, order_index)`).
-- 3. Nota de corte (`passing_score NUMERIC(4,2) DEFAULT 6.00`) validada entre
--    `0.00` e `10.00` (`chk_learning_modules_passing_score`).
-- 4. Peso ponderado por módulo (`module_weight NUMERIC(4,2) DEFAULT 1.00`,
--    `chk_learning_modules_weight_positive`: `module_weight > 0.00`) para
--    composição ponderada da média final da disciplina (BE-028).
-- 5. Carga horária prática não negativa (`practical_hours >= 0`) e trigger
--    PL/pgSQL para higienização de textos e atualização automática de `updated_at`.
-- =============================================================================

-- 1. Garantir extensão pgcrypto para geração de UUID v4 nativo
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Criar tabela de módulos de aprendizagem prática SENAI (`learning_modules`)
CREATE TABLE IF NOT EXISTS learning_modules (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    subject_id UUID NOT NULL,
    title VARCHAR(120) NOT NULL,
    order_index INTEGER NOT NULL,
    description TEXT,
    practical_hours INTEGER NOT NULL,
    module_weight NUMERIC(4,2) NOT NULL DEFAULT 1.00,
    passing_score NUMERIC(4,2) NOT NULL DEFAULT 6.00,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Critério de Aceitação 2: Unicidade e ordem didática sequencial dentro da disciplina
    CONSTRAINT uq_learning_modules_subject_order UNIQUE (subject_id, order_index),
    CONSTRAINT chk_learning_modules_order_positive CHECK (order_index > 0),

    -- Validação de título não vazio e carga horária prática não negativa
    CONSTRAINT chk_learning_modules_title_not_empty CHECK (
        CHAR_LENGTH(BTRIM(title)) >= 3
    ),
    CONSTRAINT chk_learning_modules_hours_non_negative CHECK (practical_hours >= 0),

    -- Observação Técnica: Pesos ponderados diferentes na composição final da disciplina
    CONSTRAINT chk_learning_modules_weight_positive CHECK (module_weight > 0.00),

    -- Critério de Aceitação 3: Nota de corte válida entre 0.00 e 10.00 (padrão 6.00)
    CONSTRAINT chk_learning_modules_passing_score CHECK (
        passing_score >= 0.00 AND passing_score <= 10.00
    ),

    -- Critério de Aceitação 1: Módulo associado a uma disciplina (FK com cascade)
    CONSTRAINT fk_learning_modules_subject
        FOREIGN KEY (subject_id) REFERENCES subjects (id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- 3. Índices para listagem ordenada por sequência didática (BE-014) e busca por título
CREATE INDEX IF NOT EXISTS idx_learning_modules_subject_order
    ON learning_modules USING BTREE (subject_id, order_index ASC);

CREATE INDEX IF NOT EXISTS idx_learning_modules_title
    ON learning_modules USING BTREE (title);

CREATE INDEX IF NOT EXISTS idx_learning_modules_title_lower
    ON learning_modules USING BTREE (LOWER(title) text_pattern_ops);

-- 4. Função e Trigger PL/pgSQL para higienizar textos e atualizar updated_at automaticamente
CREATE OR REPLACE FUNCTION fn_learning_modules_normalize_and_touch()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.title IS NOT NULL THEN
        NEW.title := BTRIM(NEW.title);
    END IF;

    IF NEW.description IS NOT NULL THEN
        NEW.description := BTRIM(NEW.description);
    END IF;

    IF TG_OP = 'UPDATE' THEN
        NEW.updated_at := CURRENT_TIMESTAMP;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_learning_modules_normalize_and_touch ON learning_modules;

CREATE TRIGGER trg_learning_modules_normalize_and_touch
    BEFORE INSERT OR UPDATE ON learning_modules
    FOR EACH ROW
    EXECUTE FUNCTION fn_learning_modules_normalize_and_touch();


-- >>> MIGRATION: 20261118040000_create_competencies_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: TABELA DE COMPETÊNCIAS (DB-015)
-- Versão: 20261118040000_create_competencies_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `competencies` para cadastrar a taxonomia oficial de
-- competências e habilidades técnicas do perfil profissional SENAI (ex.:
-- 'COMP-MET-01' — 'Medição com Paquímetro e Tolerância H7'):
-- 1. Código único de competência (`uq_competencies_code` + índice único
--    funcional case-insensitive `idx_competencies_code_upper`), padronizado em
--    caixa alta via trigger.
-- 2. Categorias padronizadas pelo tipo nativo PostgreSQL
--    `competency_category_enum` (`TECHNICAL`, `SAFETY`, `PROCEDURAL` — DB-005).
-- 3. Campos informativos estruturados (`code`, `title`, `category`,
--    `description`) prontos para exibição nos dashboards de gráfico radar
--    (`FE-038`), rubricas práticas (`DB-024`), autoavaliação (`DB-032`),
--    evidências docentes (`DB-033`) e gamificação (`DB-045`).
-- =============================================================================

-- 1. Garantir extensão pgcrypto e enum nativo competency_category_enum (pré-requisito DB-005)
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

DO $$ BEGIN
    CREATE TYPE competency_category_enum AS ENUM ('TECHNICAL', 'SAFETY', 'PROCEDURAL');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 2. Criar tabela de competências e habilidades técnicas (`competencies`)
CREATE TABLE IF NOT EXISTS competencies (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code VARCHAR(50) NOT NULL,
    title VARCHAR(150) NOT NULL,
    category competency_category_enum NOT NULL,
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Critério de Aceitação 1: Código único da competência técnica
    CONSTRAINT uq_competencies_code UNIQUE (code),

    -- Padronização de código em caixa alta e título informativo não vazio para dashboards de radar
    CONSTRAINT chk_competencies_code_format CHECK (
        code = UPPER(BTRIM(code))
        AND CHAR_LENGTH(code) >= 3
    ),
    CONSTRAINT chk_competencies_title_not_empty CHECK (
        CHAR_LENGTH(BTRIM(title)) >= 3
    )
);

-- 3. Índices para unicidade case-insensitive, filtros por categoria (BE-015) e buscas textuais
CREATE INDEX IF NOT EXISTS idx_competencies_code
    ON competencies USING BTREE (code);

CREATE UNIQUE INDEX IF NOT EXISTS idx_competencies_code_upper
    ON competencies (UPPER(code));

CREATE INDEX IF NOT EXISTS idx_competencies_category
    ON competencies USING BTREE (category);

CREATE INDEX IF NOT EXISTS idx_competencies_title
    ON competencies USING BTREE (title);

CREATE INDEX IF NOT EXISTS idx_competencies_title_lower
    ON competencies USING BTREE (LOWER(title) text_pattern_ops);

-- 4. Função e Trigger PL/pgSQL para padronizar code (UPPER/TRIM), limpar textos e atualizar updated_at
CREATE OR REPLACE FUNCTION fn_competencies_normalize_and_touch()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.code IS NOT NULL THEN
        NEW.code := UPPER(BTRIM(NEW.code));
    END IF;

    IF NEW.title IS NOT NULL THEN
        NEW.title := BTRIM(NEW.title);
    END IF;

    IF NEW.description IS NOT NULL THEN
        NEW.description := BTRIM(NEW.description);
    END IF;

    IF TG_OP = 'UPDATE' THEN
        NEW.updated_at := CURRENT_TIMESTAMP;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_competencies_normalize_and_touch ON competencies;

CREATE TRIGGER trg_competencies_normalize_and_touch
    BEFORE INSERT OR UPDATE ON competencies
    FOR EACH ROW
    EXECUTE FUNCTION fn_competencies_normalize_and_touch();


-- >>> MIGRATION: 20261118050000_create_module_competencies_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: MÓDULO-COMPETÊNCIA (DB-016)
-- Versão: 20261118050000_create_module_competencies_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela associativa N:M `module_competencies` vinculando módulos
-- de aprendizagem prática SENAI (`learning_modules`) às competências técnicas
-- (`competencies`):
-- 1. Chave primária composta `pk_module_competencies (module_id, competency_id)`
--    impedindo duplicações de vínculo da mesma competência no mesmo módulo.
-- 2. Exclusão em cascata quando o módulo prático é removido
--    (`fk_module_competencies_module`: `ON DELETE CASCADE ON UPDATE CASCADE`) e
--    proteção referencial da taxonomia (`fk_module_competencies_competency`:
--    `ON DELETE RESTRICT ON UPDATE CASCADE`).
-- 3. Nível requerido delimitado entre 1 (Básico) e 5 (Avançado)
--    (`chk_module_competencies_level`: `required_level BETWEEN 1 AND 5`).
-- 4. Peso ponderado (`weight NUMERIC(3,2) DEFAULT 1.00`,
--    `chk_module_competencies_weight`: `weight > 0.00 AND weight <= 9.99`) para
--    ponderar quais habilidades têm maior impacto na nota do módulo.
-- =============================================================================

-- 1. Criar tabela associativa N:M (`module_competencies`)
CREATE TABLE IF NOT EXISTS module_competencies (
    module_id UUID NOT NULL,
    competency_id UUID NOT NULL,
    weight NUMERIC(3,2) NOT NULL DEFAULT 1.00,
    required_level INTEGER NOT NULL DEFAULT 3,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Critério de Aceitação 1: Chave primária composta impedindo duplicações
    CONSTRAINT pk_module_competencies PRIMARY KEY (module_id, competency_id),

    -- Observação Técnica: Ponderação de impacto da competência na nota do módulo
    CONSTRAINT chk_module_competencies_weight CHECK (
        weight > 0.00 AND weight <= 9.99
    ),

    -- Critério de Aceitação 3: Nível requerido delimitado entre 1 (Básico) e 5 (Avançado)
    CONSTRAINT chk_module_competencies_level CHECK (
        required_level BETWEEN 1 AND 5
    ),

    -- Critério de Aceitação 2: FK com exclusão em cascata se o módulo for removido
    CONSTRAINT fk_module_competencies_module
        FOREIGN KEY (module_id) REFERENCES learning_modules (id)
        ON DELETE CASCADE ON UPDATE CASCADE,

    CONSTRAINT fk_module_competencies_competency
        FOREIGN KEY (competency_id) REFERENCES competencies (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 2. Índices complementares para consultas reversas por competência e filtro por nível requerido
CREATE INDEX IF NOT EXISTS idx_module_competencies_competency
    ON module_competencies USING BTREE (competency_id);

CREATE INDEX IF NOT EXISTS idx_module_competencies_module_level
    ON module_competencies USING BTREE (module_id, required_level);

-- 3. Função e Trigger PL/pgSQL para atualizar updated_at em alterações de peso ou nível requerido
CREATE OR REPLACE FUNCTION fn_module_competencies_touch()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_module_competencies_touch ON module_competencies;

CREATE TRIGGER trg_module_competencies_touch
    BEFORE UPDATE ON module_competencies
    FOR EACH ROW
    EXECUTE FUNCTION fn_module_competencies_touch();


-- >>> MIGRATION: 20261118060000_create_enrollments_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: TABELA DE MATRÍCULAS (DB-017)
-- Versão: 20261118060000_create_enrollments_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `enrollments` para registrar formalmente o ingresso,
-- status e indicadores consolidados de um estudante em uma turma SENAI:
-- 1. Unicidade composta `uq_enrollments_student_class (student_id, class_id)`
--    impedindo múltiplas matrículas do mesmo estudante na mesma turma.
-- 2. FKs estritas (`fk_enrollments_student -> users(id)` e
--    `fk_enrollments_class -> classes(id)`) com `ON DELETE RESTRICT ON UPDATE CASCADE`
--    e trigger PL/pgSQL `trg_enrollments_validate_student_role_and_touch`
--    garantindo que apenas usuários com `role = 'STUDENT'` sejam matriculados.
-- 3. Status padrão `'ACTIVE'` tipado pelo enum nativo `enrollment_status_enum`
--    (`ACTIVE`, `COMPLETED`, `DROPPED`, `SUSPENDED` — DB-005).
-- 4. `final_grade` (`NUMERIC(4,2)` entre `0.00` e `10.00`) e `attendance_rate`
--    (`NUMERIC(5,2)` em porcentagem `0.00` a `100.00`) com índices dedicados
--    para filtros de risco acadêmico (`idx_enrollments_attendance_rate`,
--    `idx_enrollments_class_status_attendance`).
-- =============================================================================

-- 1. Garantir extensão pgcrypto e enum nativo enrollment_status_enum (pré-requisito DB-005)
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

DO $$ BEGIN
    CREATE TYPE enrollment_status_enum AS ENUM ('ACTIVE', 'COMPLETED', 'DROPPED', 'SUSPENDED');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 2. Criar tabela de matrículas de estudantes (`enrollments`)
CREATE TABLE IF NOT EXISTS enrollments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL,
    class_id UUID NOT NULL,
    enrollment_date DATE NOT NULL DEFAULT CURRENT_DATE,
    status enrollment_status_enum NOT NULL DEFAULT 'ACTIVE',
    final_grade NUMERIC(4,2),
    attendance_rate NUMERIC(5,2),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Critério de Aceitação 1: Apenas uma matrícula por estudante em cada turma
    CONSTRAINT uq_enrollments_student_class UNIQUE (student_id, class_id),

    -- Validações numéricas de nota final (0.00..10.00) e taxa de frequência (0.00..100.00%)
    CONSTRAINT chk_enrollments_final_grade CHECK (
        final_grade IS NULL OR (final_grade >= 0.00 AND final_grade <= 10.00)
    ),
    CONSTRAINT chk_enrollments_attendance_rate CHECK (
        attendance_rate IS NULL OR (attendance_rate >= 0.00 AND attendance_rate <= 100.00)
    ),

    -- Critério de Aceitação 2: Chaves estrangeiras com integridade histórica (ON DELETE RESTRICT)
    CONSTRAINT fk_enrollments_student
        FOREIGN KEY (student_id) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_enrollments_class
        FOREIGN KEY (class_id) REFERENCES classes (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 3. Observação Técnica: Índice em attendance_rate para filtros de risco e índices operacionais (BE-016/BE-017)
CREATE INDEX IF NOT EXISTS idx_enrollments_attendance_rate
    ON enrollments USING BTREE (attendance_rate);

CREATE INDEX IF NOT EXISTS idx_enrollments_class_status_attendance
    ON enrollments USING BTREE (class_id, status, attendance_rate);

CREATE INDEX IF NOT EXISTS idx_enrollments_class_status
    ON enrollments USING BTREE (class_id, status);

CREATE INDEX IF NOT EXISTS idx_enrollments_student_status
    ON enrollments USING BTREE (student_id, status);

-- 4. Função e Trigger PL/pgSQL para validar perfil role = 'STUDENT' (Critério 2) e atualizar updated_at
CREATE OR REPLACE FUNCTION fn_enrollments_validate_student_role_and_touch()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_user_role user_role_enum;
BEGIN
    IF TG_OP = 'INSERT' OR NEW.student_id IS DISTINCT FROM OLD.student_id THEN
        SELECT u.role INTO v_user_role
        FROM users u
        WHERE u.id = NEW.student_id;

        IF FOUND AND v_user_role <> 'STUDENT' THEN
            RAISE EXCEPTION
                'Integridade de perfil violada: o usuário % possui role "%" e apenas usuários com role "STUDENT" podem ser matriculados em enrollments.',
                NEW.student_id, v_user_role
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_enrollments_student_role';
        END IF;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        NEW.updated_at := CURRENT_TIMESTAMP;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_enrollments_validate_student_role_and_touch ON enrollments;

CREATE TRIGGER trg_enrollments_validate_student_role_and_touch
    BEFORE INSERT OR UPDATE ON enrollments
    FOR EACH ROW
    EXECUTE FUNCTION fn_enrollments_validate_student_role_and_touch();


-- >>> MIGRATION: 20261118070000_create_teacher_assignments_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: ALOCAÇÃO DE PROFESSORES (DB-018)
-- Versão: 20261118070000_create_teacher_assignments_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `teacher_assignments` para vincular instrutores/docentes
-- (`users` com `role = 'TEACHER'`) às turmas (`classes`) e disciplinas
-- (`subjects`), servindo como base do RBAC contextual para diário de classe,
-- chamada, atividades práticas e lançamento de notas:
-- 1. Chave única composta `uq_teacher_assignments_composite` em
--    `(teacher_id, class_id, subject_id)` impedindo duplicidade de alocação do
--    mesmo professor, mas permitindo múltiplos professores (titular + instrutor
--    de oficina) na mesma disciplina e turma.
-- 2. Chaves estrangeiras íntegras com `ON DELETE RESTRICT ON UPDATE CASCADE`
--    para `users`, `classes` e `subjects`.
-- 3. Trigger PL/pgSQL `trg_teacher_assignments_validate_teacher_role` exigindo
--    que o usuário alocado possua `role = 'TEACHER'`.
-- 4. Índices compostos eficientes para checagem rápida de autorização RBAC
--    (`idx_teacher_assignments_teacher_class`, `idx_teacher_assignments_class_subject`,
--    `idx_teacher_assignments_subject`).
-- =============================================================================

-- 1. Garantir extensão pgcrypto para geração de UUID v4 nativo
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Criar tabela de atribuição docente (`teacher_assignments`)
CREATE TABLE IF NOT EXISTS teacher_assignments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    teacher_id UUID NOT NULL,
    class_id UUID NOT NULL,
    subject_id UUID NOT NULL,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_main_teacher BOOLEAN NOT NULL DEFAULT TRUE,

    -- Critério de Aceitação 1: Chave única composta (permite múltiplos docentes na mesma turma/disciplina)
    CONSTRAINT uq_teacher_assignments_composite UNIQUE (teacher_id, class_id, subject_id),

    -- Critério de Aceitação 2: Foreign keys íntegras com ON DELETE RESTRICT
    CONSTRAINT fk_teacher_assignments_teacher
        FOREIGN KEY (teacher_id) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_teacher_assignments_class
        FOREIGN KEY (class_id) REFERENCES classes (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_teacher_assignments_subject
        FOREIGN KEY (subject_id) REFERENCES subjects (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 3. Critério de Aceitação 3 & DoD: Índices eficientes para checagem de autorização RBAC contextual
CREATE INDEX IF NOT EXISTS idx_teacher_assignments_teacher_class
    ON teacher_assignments USING BTREE (teacher_id, class_id);

CREATE INDEX IF NOT EXISTS idx_teacher_assignments_class_subject
    ON teacher_assignments USING BTREE (class_id, subject_id);

CREATE INDEX IF NOT EXISTS idx_teacher_assignments_subject
    ON teacher_assignments USING BTREE (subject_id);

-- 4. Função e Trigger PL/pgSQL para validar que teacher_id pertence a um usuário com role = 'TEACHER'
CREATE OR REPLACE FUNCTION fn_teacher_assignments_validate_teacher_role()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_user_role user_role_enum;
BEGIN
    IF TG_OP = 'INSERT' OR NEW.teacher_id IS DISTINCT FROM OLD.teacher_id THEN
        SELECT u.role INTO v_user_role
        FROM users u
        WHERE u.id = NEW.teacher_id;

        IF FOUND AND v_user_role <> 'TEACHER' THEN
            RAISE EXCEPTION
                'Integridade de perfil violada: o usuário % possui role "%" e apenas usuários com role "TEACHER" podem ser alocados em teacher_assignments.',
                NEW.teacher_id, v_user_role
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_teacher_assignments_teacher_role';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_teacher_assignments_validate_teacher_role ON teacher_assignments;

CREATE TRIGGER trg_teacher_assignments_validate_teacher_role
    BEFORE INSERT OR UPDATE ON teacher_assignments
    FOR EACH ROW
    EXECUTE FUNCTION fn_teacher_assignments_validate_teacher_role();


-- >>> MIGRATION: 20261118080000_enforce_academic_integrity_constraints
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: CONSTRAINTS ACADÊMICAS (DB-019)
-- Versão: 20261118080000_enforce_academic_integrity_constraints
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Consolida e reforça no nível do motor PostgreSQL 16 todas as constraints de
-- unicidade, CHECK e integridade transacional de matrículas (`enrollments`) e
-- turmas (`classes`), prevenindo violações por concorrência ou falhas da camada
-- de aplicação:
-- 1. Notas finais (`enrollments.final_grade`) estritamente entre `0.00` e `10.00`
--    (`chk_enrollments_final_grade`).
-- 2. Taxa de frequência (`enrollments.attendance_rate`) estritamente entre
--    `0.00` e `100.00` (`chk_enrollments_attendance_rate`).
-- 3. Datas letivas coerentes (`classes.start_date < classes.end_date`,
--    `chk_classes_date_range`) e limite de capacidade (`max_students BETWEEN 1 AND 100`,
--    `chk_classes_max_students`).
-- 4. Unicidade de matrícula por estudante e turma (`uq_enrollments_student_class`).
-- 5. Controle atômico de capacidade máxima de alunos ativos por turma com
--    bloqueio pessimista `SELECT ... FOR UPDATE` (`trg_enrollments_enforce_class_capacity`)
--    e proteção contra redução indevida de `classes.max_students` abaixo do total
--    de alunos ativos já matriculados (`trg_classes_validate_max_students_reduction`).
-- =============================================================================

-- 1. Garantir de forma idempotente as constraints CHECK e UNIQUE em `enrollments`
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'uq_enrollments_student_class'
          AND conrelid = 'enrollments'::regclass
    ) THEN
        ALTER TABLE enrollments
            ADD CONSTRAINT uq_enrollments_student_class
            UNIQUE (student_id, class_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'chk_enrollments_final_grade'
          AND conrelid = 'enrollments'::regclass
    ) THEN
        ALTER TABLE enrollments
            ADD CONSTRAINT chk_enrollments_final_grade
            CHECK (final_grade IS NULL OR (final_grade >= 0.00 AND final_grade <= 10.00));
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'chk_enrollments_attendance_rate'
          AND conrelid = 'enrollments'::regclass
    ) THEN
        ALTER TABLE enrollments
            ADD CONSTRAINT chk_enrollments_attendance_rate
            CHECK (attendance_rate IS NULL OR (attendance_rate >= 0.00 AND attendance_rate <= 100.00));
    END IF;
END
$$;

-- 2. Garantir de forma idempotente as constraints CHECK temporais e de capacidade em `classes`
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'chk_classes_date_range'
          AND conrelid = 'classes'::regclass
    ) THEN
        ALTER TABLE classes
            ADD CONSTRAINT chk_classes_date_range
            CHECK (start_date < end_date);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'chk_classes_max_students'
          AND conrelid = 'classes'::regclass
    ) THEN
        ALTER TABLE classes
            ADD CONSTRAINT chk_classes_max_students
            CHECK (max_students > 0 AND max_students <= 100);
    END IF;
END
$$;

-- 3. Trigger transacional com FOR UPDATE garantindo respeito à capacidade máxima da turma
CREATE OR REPLACE FUNCTION fn_enrollments_enforce_class_capacity()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_max_students INTEGER;
    v_active_count INTEGER;
    v_requires_check BOOLEAN := FALSE;
BEGIN
    IF NEW.status = 'ACTIVE' THEN
        IF TG_OP = 'INSERT' THEN
            v_requires_check := TRUE;
        ELSIF TG_OP = 'UPDATE' AND (
            OLD.status IS DISTINCT FROM 'ACTIVE'
            OR OLD.class_id IS DISTINCT FROM NEW.class_id
        ) THEN
            v_requires_check := TRUE;
        END IF;
    END IF;

    IF v_requires_check THEN
        -- Bloqueio pessimista na linha da turma para evitar race condition sob matrículas concorrentes
        SELECT c.max_students INTO v_max_students
        FROM classes c
        WHERE c.id = NEW.class_id
        FOR UPDATE;

        IF FOUND THEN
            SELECT COUNT(*) INTO v_active_count
            FROM enrollments e
            WHERE e.class_id = NEW.class_id
              AND e.status = 'ACTIVE'
              AND (TG_OP = 'INSERT' OR e.id <> NEW.id);

            IF v_active_count >= v_max_students THEN
                RAISE EXCEPTION
                    'Capacidade máxima da turma % excedida: já existem % matrícula(s) ACTIVE para o limite de % vaga(s).',
                    NEW.class_id, v_active_count, v_max_students
                    USING ERRCODE = '23514',
                          CONSTRAINT = 'chk_enrollments_class_capacity';
            END IF;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_enrollments_enforce_class_capacity ON enrollments;

CREATE TRIGGER trg_enrollments_enforce_class_capacity
    BEFORE INSERT OR UPDATE OF class_id, status ON enrollments
    FOR EACH ROW
    EXECUTE FUNCTION fn_enrollments_enforce_class_capacity();

-- 4. Trigger de proteção contra redução de `classes.max_students` abaixo do número de alunos ativos
CREATE OR REPLACE FUNCTION fn_classes_validate_max_students_reduction()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_active_count INTEGER;
BEGIN
    IF NEW.max_students < OLD.max_students THEN
        SELECT COUNT(*) INTO v_active_count
        FROM enrollments e
        WHERE e.class_id = NEW.id
          AND e.status = 'ACTIVE';

        IF NEW.max_students < v_active_count THEN
            RAISE EXCEPTION
                'Não é possível reduzir max_students da turma % para %: há % estudante(s) com matrícula ACTIVE.',
                NEW.id, NEW.max_students, v_active_count
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_classes_max_students_vs_active';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_classes_validate_max_students_reduction ON classes;

CREATE TRIGGER trg_classes_validate_max_students_reduction
    BEFORE UPDATE OF max_students ON classes
    FOR EACH ROW
    EXECUTE FUNCTION fn_classes_validate_max_students_reduction();

-- 5. Comentários de catálogo PostgreSQL (documentação viva das constraints no SGBD)
COMMENT ON CONSTRAINT chk_enrollments_final_grade ON enrollments IS
    '[DB-019] Garante que a nota final consolidada esteja sempre no intervalo de 0.00 a 10.00.';

COMMENT ON CONSTRAINT chk_enrollments_attendance_rate ON enrollments IS
    '[DB-019] Garante que a taxa de frequência percentual esteja sempre no intervalo de 0.00 a 100.00.';

COMMENT ON CONSTRAINT uq_enrollments_student_class ON enrollments IS
    '[DB-017/DB-019] Impede duplicidade de matrícula do mesmo estudante na mesma turma.';

COMMENT ON CONSTRAINT chk_classes_date_range ON classes IS
    '[DB-012/DB-019] Garante que a data de início letivo (start_date) seja estritamente anterior à data de término (end_date).';

COMMENT ON CONSTRAINT chk_classes_max_students ON classes IS
    '[DB-012/DB-019] Garante que a capacidade máxima da turma esteja entre 1 e 100 alunos.';


-- >>> MIGRATION: 20261123000000_create_class_lessons_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: AULAS MINISTRADAS E DIÁRIO DE BORDO (DB-021)
-- Versão: 20261123000000_create_class_lessons_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `class_lessons` (EPIC-03: Diário de Classe: Notas & Frequência)
-- para persistir os encontros letivos e aulas práticas ministradas em cada turma,
-- disciplina e módulo prático SENAI, servindo de âncora obrigatória para os
-- registros de presença (`attendance_records` — DB-022) e endpoint de diário (BE-021):
-- 1. Chaves estrangeiras íntegras com `ON DELETE RESTRICT ON UPDATE CASCADE` para
--    `classes`, `subjects`, `learning_modules` (opcional/NULL) e `users`.
-- 2. Índice composto `idx_class_lessons_class_subject_date` em
--    `(class_id, subject_id, lesson_date)` para listagem cronológica rápida do
--    diário de bordo, mais índices auxiliares em `(module_id)` e `(teacher_id)`.
-- 3. Validação de carga horária por turno `chk_class_lessons_workload` exigindo
--    `workload_hours BETWEEN 1 AND 8` (valor padrão `4`) e `topic_summary` não vazio.
-- 4. Trigger PL/pgSQL `trg_class_lessons_validate_integrity` garantindo:
--    - `teacher_id` não pertence a usuário com `role = 'STUDENT'`;
--    - `subject_id` pertence ao mesmo curso (`course_id`) da turma `class_id`;
--    - quando `module_id` for informado, o módulo pertence à disciplina `subject_id`.
-- =============================================================================

-- 1. Garantir extensão pgcrypto para geração de UUID v4 nativo
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Criar tabela de aulas ministradas e diário de bordo (`class_lessons`)
CREATE TABLE IF NOT EXISTS class_lessons (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    class_id UUID NOT NULL,
    subject_id UUID NOT NULL,
    module_id UUID,
    teacher_id UUID NOT NULL,
    lesson_date DATE NOT NULL,
    workload_hours INTEGER NOT NULL DEFAULT 4,
    topic_summary TEXT NOT NULL,
    lab_environment VARCHAR(100),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Critério de Aceitação 3: Carga horária por turno entre 1 e 8 horas
    CONSTRAINT chk_class_lessons_workload CHECK (workload_hours BETWEEN 1 AND 8),

    -- Higiene de domínio: resumo de conteúdo ministrado não pode ser apenas espaços
    CONSTRAINT chk_class_lessons_topic_summary_not_blank CHECK (length(btrim(topic_summary)) > 0),

    -- Critério de Aceitação 1: FKs íntegras para classes, subjects, learning_modules e users
    CONSTRAINT fk_class_lessons_class
        FOREIGN KEY (class_id) REFERENCES classes (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_class_lessons_subject
        FOREIGN KEY (subject_id) REFERENCES subjects (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_class_lessons_module
        FOREIGN KEY (module_id) REFERENCES learning_modules (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_class_lessons_teacher
        FOREIGN KEY (teacher_id) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 3. Critério de Aceitação 2: Índice composto para listagem cronológica rápida do diário
CREATE INDEX IF NOT EXISTS idx_class_lessons_class_subject_date
    ON class_lessons USING BTREE (class_id, subject_id, lesson_date);

-- Índices auxiliares para consultas por módulo prático (DB-037) e por docente (BE-021)
CREATE INDEX IF NOT EXISTS idx_class_lessons_module
    ON class_lessons USING BTREE (module_id);

CREATE INDEX IF NOT EXISTS idx_class_lessons_teacher
    ON class_lessons USING BTREE (teacher_id);

-- 4. Função e Trigger PL/pgSQL para coerência relacional do diário de bordo
CREATE OR REPLACE FUNCTION fn_class_lessons_validate_integrity()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_teacher_role user_role_enum;
    v_class_course_id UUID;
    v_subject_course_id UUID;
    v_module_subject_id UUID;
BEGIN
    -- 4.1. Impedir que um estudante (role = 'STUDENT') seja registrado como docente da aula
    IF TG_OP = 'INSERT' OR NEW.teacher_id IS DISTINCT FROM OLD.teacher_id THEN
        SELECT u.role INTO v_teacher_role
        FROM users u
        WHERE u.id = NEW.teacher_id;

        IF FOUND AND v_teacher_role = 'STUDENT' THEN
            RAISE EXCEPTION
                'Integridade de perfil violada: o usuário % possui role "STUDENT" e não pode ser registrado como docente em class_lessons.',
                NEW.teacher_id
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_class_lessons_teacher_role';
        END IF;
    END IF;

    -- 4.2. Garantir que a disciplina pertença ao mesmo curso da turma
    IF TG_OP = 'INSERT'
       OR NEW.class_id IS DISTINCT FROM OLD.class_id
       OR NEW.subject_id IS DISTINCT FROM OLD.subject_id THEN
        SELECT c.course_id INTO v_class_course_id
        FROM classes c
        WHERE c.id = NEW.class_id;

        SELECT s.course_id INTO v_subject_course_id
        FROM subjects s
        WHERE s.id = NEW.subject_id;

        IF v_class_course_id IS NOT NULL
           AND v_subject_course_id IS NOT NULL
           AND v_class_course_id <> v_subject_course_id THEN
            RAISE EXCEPTION
                'Integridade curricular violada: a disciplina % pertence ao curso % e não ao curso % da turma %.',
                NEW.subject_id, v_subject_course_id, v_class_course_id, NEW.class_id
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_class_lessons_subject_course';
        END IF;
    END IF;

    -- 4.3. Quando module_id for informado, garantir que o módulo pertença à disciplina informada
    IF NEW.module_id IS NOT NULL AND (
        TG_OP = 'INSERT'
        OR NEW.module_id IS DISTINCT FROM OLD.module_id
        OR NEW.subject_id IS DISTINCT FROM OLD.subject_id
    ) THEN
        SELECT lm.subject_id INTO v_module_subject_id
        FROM learning_modules lm
        WHERE lm.id = NEW.module_id;

        IF FOUND AND v_module_subject_id <> NEW.subject_id THEN
            RAISE EXCEPTION
                'Integridade modular violada: o módulo prático % pertence à disciplina % e não à disciplina %.',
                NEW.module_id, v_module_subject_id, NEW.subject_id
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_class_lessons_module_subject';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_class_lessons_validate_integrity ON class_lessons;

CREATE TRIGGER trg_class_lessons_validate_integrity
    BEFORE INSERT OR UPDATE ON class_lessons
    FOR EACH ROW
    EXECUTE FUNCTION fn_class_lessons_validate_integrity();

-- 5. Metadados de catálogo PostgreSQL (COMMENT ON)
COMMENT ON TABLE class_lessons IS
    'Aulas ministradas e diário de bordo por turma, disciplina e módulo prático SENAI (DB-021). Âncora obrigatória para attendance_records (DB-022).';

COMMENT ON CONSTRAINT chk_class_lessons_workload ON class_lessons IS
    'Regra DB-021: carga horária de cada encontro letivo/oficina deve estar entre 1 e 8 horas por turno.';


-- >>> MIGRATION: 20261123010000_create_attendance_records_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: REGISTROS DE PRESENÇA E FALTAS (DB-022)
-- Versão: 20261123010000_create_attendance_records_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `attendance_records` (EPIC-03: Diário de Classe: Notas & Frequência)
-- para armazenar a frequência individual de cada estudante por aula ministrada com
-- suporte a chamada rápida em 1 clique e upsert em lote (`BE-022` / `FE-022`),
-- automatizando o cálculo do limite legal de 75% de frequência SENAI:
-- 1. Constraint UNIQUE composta `uq_attendance_lesson_student (lesson_id, student_id)`
--    (e `uq_attendance_lesson_enrollment (lesson_id, enrollment_id)`) impedindo
--    chamada duplicada na mesma aula e habilitando `ON CONFLICT ... DO UPDATE`.
-- 2. Chaves estrangeiras íntegras com `ON DELETE RESTRICT ON UPDATE CASCADE` para
--    `class_lessons`, `enrollments` e `users`, garantindo que apenas estudantes
--    matriculados na turma recebam presença.
-- 3. Índice composto `idx_attendance_student_status (student_id, status)` para
--    agregação instantânea de faltas, complementado por `idx_attendance_lesson`
--    e `idx_attendance_enrollment_status`.
-- 4. Constraints CHECK e Trigger PL/pgSQL `trg_attendance_records_validate_integrity`
--    garantindo `absent_hours BETWEEN 0 AND 8`, `absent_hours <= lesson.workload_hours`,
--    `status = 'PRESENT' => absent_hours = 0`, coerência entre `enrollment_id` e
--    `student_id` e pertencimento da matrícula à mesma turma da aula.
-- =============================================================================

-- 1. Garantir extensão pgcrypto para geração de UUID v4 nativo
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Garantir existência do enum nativo attendance_status_enum (criado em DB-005)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'attendance_status_enum') THEN
        CREATE TYPE attendance_status_enum AS ENUM ('PRESENT', 'ABSENT', 'LATE', 'JUSTIFIED');
    END IF;
END
$$;

-- 3. Criar tabela de registros atômicos de presença e faltas (`attendance_records`)
CREATE TABLE IF NOT EXISTS attendance_records (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    lesson_id UUID NOT NULL,
    enrollment_id UUID NOT NULL,
    student_id UUID NOT NULL,
    status attendance_status_enum NOT NULL DEFAULT 'PRESENT',
    absent_hours INTEGER NOT NULL DEFAULT 0,
    justification_note TEXT,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Critério de Aceitação 1: Impede chamada duplicada do mesmo estudante na mesma aula (suporte a upsert em lote)
    CONSTRAINT uq_attendance_lesson_student UNIQUE (lesson_id, student_id),
    CONSTRAINT uq_attendance_lesson_enrollment UNIQUE (lesson_id, enrollment_id),

    -- Regras de domínio para horas ausentes por encontro letivo
    CONSTRAINT chk_attendance_absent_hours CHECK (absent_hours >= 0 AND absent_hours <= 8),
    CONSTRAINT chk_attendance_present_zero_absent CHECK (status <> 'PRESENT' OR absent_hours = 0),

    -- Critério de Aceitação 2: FKs íntegras para class_lessons, enrollments e users (ON DELETE RESTRICT)
    CONSTRAINT fk_attendance_lesson
        FOREIGN KEY (lesson_id) REFERENCES class_lessons (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_attendance_enrollment
        FOREIGN KEY (enrollment_id) REFERENCES enrollments (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_attendance_student
        FOREIGN KEY (student_id) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 4. Critério de Aceitação 3: Índice em (student_id, status) para agregação instantânea de faltas
CREATE INDEX IF NOT EXISTS idx_attendance_student_status
    ON attendance_records USING BTREE (student_id, status);

-- Índices auxiliares para matriz de chamada em lote (BE-022 / FE-022) e consolidação por matrícula (BE-023 / DB-036)
CREATE INDEX IF NOT EXISTS idx_attendance_lesson
    ON attendance_records USING BTREE (lesson_id);

CREATE INDEX IF NOT EXISTS idx_attendance_enrollment_status
    ON attendance_records USING BTREE (enrollment_id, status);

-- 5. Função e Trigger PL/pgSQL para integridade entre matrícula, turma da aula e horas ausentes
CREATE OR REPLACE FUNCTION fn_attendance_records_validate_integrity()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_lesson_class_id UUID;
    v_lesson_workload_hours INTEGER;
    v_enrollment_student_id UUID;
    v_enrollment_class_id UUID;
BEGIN
    SELECT cl.class_id, cl.workload_hours
      INTO v_lesson_class_id, v_lesson_workload_hours
      FROM class_lessons cl
     WHERE cl.id = NEW.lesson_id;

    SELECT e.student_id, e.class_id
      INTO v_enrollment_student_id, v_enrollment_class_id
      FROM enrollments e
     WHERE e.id = NEW.enrollment_id;

    -- 5.1. Garantir que enrollment_id pertence ao mesmo student_id informado
    IF v_enrollment_student_id IS NOT NULL AND v_enrollment_student_id <> NEW.student_id THEN
        RAISE EXCEPTION
            'Integridade de matrícula violada: a matrícula % pertence ao estudante % e não ao estudante %.',
            NEW.enrollment_id, v_enrollment_student_id, NEW.student_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_attendance_enrollment_student';
    END IF;

    -- 5.2. Garantir que o estudante está matriculado na mesma turma da aula ministrada
    IF v_enrollment_class_id IS NOT NULL
       AND v_lesson_class_id IS NOT NULL
       AND v_enrollment_class_id <> v_lesson_class_id THEN
        RAISE EXCEPTION
            'Integridade de turma violada: a matrícula % pertence à turma % e não à turma % da aula %.',
            NEW.enrollment_id, v_enrollment_class_id, v_lesson_class_id, NEW.lesson_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_attendance_enrollment_class';
    END IF;

    -- 5.3. Garantir que absent_hours nunca ultrapasse a carga horária da aula
    IF v_lesson_workload_hours IS NOT NULL AND NEW.absent_hours > v_lesson_workload_hours THEN
        RAISE EXCEPTION
            'Carga horária de falta inválida: absent_hours (%) excede workload_hours (%) da aula %.',
            NEW.absent_hours, v_lesson_workload_hours, NEW.lesson_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_attendance_absent_exceeds_workload';
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_attendance_records_validate_integrity ON attendance_records;

CREATE TRIGGER trg_attendance_records_validate_integrity
    BEFORE INSERT OR UPDATE ON attendance_records
    FOR EACH ROW
    EXECUTE FUNCTION fn_attendance_records_validate_integrity();

-- 6. Metadados de catálogo PostgreSQL (COMMENT ON)
COMMENT ON TABLE attendance_records IS
    'Registros atômicos de presença e faltas por estudante em cada aula ministrada (DB-022). Suporta chamada em lote via ON CONFLICT (lesson_id, student_id).';

COMMENT ON CONSTRAINT uq_attendance_lesson_student ON attendance_records IS
    'Regra DB-022: impede chamada duplicada do mesmo estudante na mesma aula e ancora o upsert em lote (BE-022).';

COMMENT ON CONSTRAINT chk_attendance_absent_hours ON attendance_records IS
    'Regra DB-022: absent_hours deve estar entre 0 e 8 horas por aula, nunca excedendo class_lessons.workload_hours.';


-- >>> MIGRATION: 20261123020000_create_practical_tasks_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: TAREFAS E ATIVIDADES PRÁTICAS (DB-023)
-- Versão: 20261123020000_create_practical_tasks_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `practical_tasks` (EPIC-04: Atividades Práticas de Oficina
-- & Competências) para modelar as peças, exercícios de bancada e atividades de
-- usinagem associadas aos módulos práticos SENAI (`learning_modules`) e turmas
-- (`classes`), servindo de base direta para rubricas (`task_criteria` — DB-024),
-- entregas (`task_submissions` — DB-025), endpoint `BE-024` e painel `FE-024`:
-- 1. Chaves estrangeiras íntegras com `ON DELETE RESTRICT ON UPDATE CASCADE` para
--    `learning_modules` e `classes`.
-- 2. Validação `chk_practical_tasks_max_score` exigindo `max_score` entre `1.00`
--    e `10.00` (padrão `10.00`), `title` não vazio e `blueprint_url` válida (`http/https`).
-- 3. Índice composto `idx_practical_tasks_class_due_date (class_id, due_date)`
--    para consulta rápida de pendências de oficina, complementado por
--    `idx_practical_tasks_module` e `idx_practical_tasks_class_mandatory_due`.
-- 4. Trigger PL/pgSQL `trg_practical_tasks_validate_and_touch` garantindo que o
--    módulo prático pertença a uma disciplina do mesmo curso da turma (`course_id`)
--    e atualizando `updated_at` automaticamente em operações `UPDATE`.
-- =============================================================================

-- 1. Garantir extensão pgcrypto para geração de UUID v4 nativo
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Criar tabela de tarefas e atividades práticas de oficina (`practical_tasks`)
CREATE TABLE IF NOT EXISTS practical_tasks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    module_id UUID NOT NULL,
    class_id UUID NOT NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    blueprint_url VARCHAR(500),
    due_date TIMESTAMPTZ NOT NULL,
    max_score NUMERIC(4,2) NOT NULL DEFAULT 10.00,
    is_mandatory BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Critério de Aceitação 2: Pontuação máxima validada entre 1.00 e 10.00
    CONSTRAINT chk_practical_tasks_max_score CHECK (max_score >= 1.00 AND max_score <= 10.00),

    -- Higiene de domínio: título não vazio e URL de desenho técnico válida (quando informada)
    CONSTRAINT chk_practical_tasks_title_not_blank CHECK (length(btrim(title)) > 0),
    CONSTRAINT chk_practical_tasks_blueprint_url CHECK (
        blueprint_url IS NULL OR blueprint_url ~* '^https?://'
    ),

    -- Critério de Aceitação 1: Tarefa vinculada a módulo prático (learning_modules) e turma (classes)
    CONSTRAINT fk_practical_tasks_module
        FOREIGN KEY (module_id) REFERENCES learning_modules (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_practical_tasks_class
        FOREIGN KEY (class_id) REFERENCES classes (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 3. Critério de Aceitação 3: Índice composto por (class_id, due_date) para consulta rápida de pendências
CREATE INDEX IF NOT EXISTS idx_practical_tasks_class_due_date
    ON practical_tasks USING BTREE (class_id, due_date);

-- Índices auxiliares para listagem por módulo (BE-024 / FE-024) e filtro de tarefas obrigatórias pendentes (BE-026)
CREATE INDEX IF NOT EXISTS idx_practical_tasks_module
    ON practical_tasks USING BTREE (module_id);

CREATE INDEX IF NOT EXISTS idx_practical_tasks_class_mandatory_due
    ON practical_tasks USING BTREE (class_id, is_mandatory, due_date);

-- 4. Função e Trigger PL/pgSQL para coerência curricular (curso do módulo = curso da turma) e updated_at
CREATE OR REPLACE FUNCTION fn_practical_tasks_validate_and_touch()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_module_course_id UUID;
    v_class_course_id UUID;
BEGIN
    IF TG_OP = 'INSERT'
       OR NEW.module_id IS DISTINCT FROM OLD.module_id
       OR NEW.class_id IS DISTINCT FROM OLD.class_id THEN
        SELECT s.course_id INTO v_module_course_id
        FROM learning_modules lm
        JOIN subjects s ON s.id = lm.subject_id
        WHERE lm.id = NEW.module_id;

        SELECT c.course_id INTO v_class_course_id
        FROM classes c
        WHERE c.id = NEW.class_id;

        IF v_module_course_id IS NOT NULL
           AND v_class_course_id IS NOT NULL
           AND v_module_course_id <> v_class_course_id THEN
            RAISE EXCEPTION
                'Integridade curricular violada: o módulo prático % pertence ao curso % e não ao curso % da turma %.',
                NEW.module_id, v_module_course_id, v_class_course_id, NEW.class_id
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_practical_tasks_module_course';
        END IF;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        NEW.updated_at := CURRENT_TIMESTAMP;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_practical_tasks_validate_and_touch ON practical_tasks;

CREATE TRIGGER trg_practical_tasks_validate_and_touch
    BEFORE INSERT OR UPDATE ON practical_tasks
    FOR EACH ROW
    EXECUTE FUNCTION fn_practical_tasks_validate_and_touch();

-- 5. Metadados de catálogo PostgreSQL (COMMENT ON)
COMMENT ON TABLE practical_tasks IS
    'Tarefas e peças práticas de bancada/oficina associadas aos módulos técnicos SENAI e turmas (DB-023). Base para task_criteria (DB-024) e task_submissions (DB-025).';

COMMENT ON CONSTRAINT chk_practical_tasks_max_score ON practical_tasks IS
    'Regra DB-023: max_score deve estar entre 1.00 e 10.00 (padrão 10.00).';


-- >>> MIGRATION: 20261123030000_create_task_criteria_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: CRITÉRIOS E RUBRICAS PRÁTICAS (DB-024)
-- Versão: 20261123030000_create_task_criteria_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `task_criteria` (EPIC-04: Atividades Práticas de Oficina
-- & Competências) para decompor cada tarefa prática (`practical_tasks`) em
-- critérios técnicos objetivos (tolerância dimensional, rugosidade superficial,
-- acabamento, uso de EPI) vinculados às competências oficiais SENAI (`competencies`),
-- servindo de base para `submission_evaluations` (DB-026), `BE-024`/`BE-025` e
-- o modal de rubricas `FE-026`:
-- 1. Referência obrigatória a `practical_tasks` (`fk_task_criteria_task` com
--    `ON DELETE CASCADE ON UPDATE CASCADE`) e a uma competência técnica oficial
--    em `competencies` (`fk_task_criteria_competency` com `ON DELETE RESTRICT`).
-- 2. Suporte a ponderação automática via `weight NUMERIC(3,2) DEFAULT 1.00`
--    validado em `(0.00, 9.99]` e escala de domínio `min_acceptable_level` de `1` a `5`.
-- 3. Unicidade `uq_task_criteria_name (task_id, criterion_name)` impedindo
--    rubricas duplicadas na mesma peça prática.
-- 4. Exclusão em cascata segura: ao excluir uma tarefa sem entregas avaliadas,
--    todos os critérios em `task_criteria` são removidos automaticamente; quando
--    houver entregas (`task_submissions` — DB-025) ou avaliações (`submission_evaluations`
--    — DB-026), as FKs `ON DELETE RESTRICT` protegem o histórico avaliado.
-- =============================================================================

-- 1. Garantir extensão pgcrypto para geração de UUID v4 nativo
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Criar tabela de critérios de avaliação prática / rubricas (`task_criteria`)
CREATE TABLE IF NOT EXISTS task_criteria (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    task_id UUID NOT NULL,
    competency_id UUID NOT NULL,
    criterion_name VARCHAR(180) NOT NULL,
    weight NUMERIC(3,2) NOT NULL DEFAULT 1.00,
    min_acceptable_level INTEGER NOT NULL DEFAULT 3,

    -- Unicidade do nome do critério dentro da mesma atividade prática
    CONSTRAINT uq_task_criteria_name UNIQUE (task_id, criterion_name),

    -- Critério de Aceitação 2: Pesos positivos para soma/ponderação automática
    CONSTRAINT chk_task_criteria_weight CHECK (weight > 0.00 AND weight <= 9.99),

    -- Escala SENAI de proficiência mínima aceitável (1 a 5)
    CONSTRAINT chk_task_criteria_level CHECK (min_acceptable_level BETWEEN 1 AND 5),

    -- Higiene de domínio: nome da rubrica não pode ser vazio/branco
    CONSTRAINT chk_task_criteria_name_not_blank CHECK (length(btrim(criterion_name)) > 0),

    -- Critérios de Aceitação 1 e 3: FK para practical_tasks com ON DELETE CASCADE
    -- (bloqueada automaticamente por ON DELETE RESTRICT em task_submissions / submission_evaluations quando já houver entregas avaliadas)
    CONSTRAINT fk_task_criteria_task
        FOREIGN KEY (task_id) REFERENCES practical_tasks (id)
        ON DELETE CASCADE ON UPDATE CASCADE,

    -- Critério de Aceitação 1: FK para competência técnica oficial (ON DELETE RESTRICT)
    CONSTRAINT fk_task_criteria_competency
        FOREIGN KEY (competency_id) REFERENCES competencies (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 3. Índices B-Tree para carregamento de rubricas da tarefa (BE-024 / FE-026) e rastreio por competência
CREATE INDEX IF NOT EXISTS idx_task_criteria_task
    ON task_criteria USING BTREE (task_id);

CREATE INDEX IF NOT EXISTS idx_task_criteria_competency
    ON task_criteria USING BTREE (competency_id);

-- 4. Metadados de catálogo PostgreSQL (COMMENT ON)
COMMENT ON TABLE task_criteria IS
    'Critérios técnicos objetivos e rubricas de avaliação prática vinculadas a practical_tasks e competencies (DB-024). Base para submission_evaluations (DB-026) e FE-026.';

COMMENT ON CONSTRAINT chk_task_criteria_weight ON task_criteria IS
    'Regra DB-024: weight > 0.00 e <= 9.99 para cálculo de média ponderada automática das rubricas.';

COMMENT ON CONSTRAINT chk_task_criteria_level ON task_criteria IS
    'Regra DB-024: min_acceptable_level na escala inteira de 1 a 5 (padrão 3).';


-- >>> MIGRATION: 20261123040000_create_task_submissions_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: SUBMISSÕES E ENTREGAS PRÁTICAS (DB-025)
-- Versão: 20261123040000_create_task_submissions_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `task_submissions` (EPIC-04: Atividades Práticas de Oficina
-- & Competências) para controlar o ciclo de vida e o estado de entrega/execução
-- de cada atividade prática (`practical_tasks`) por estudante matriculado,
-- alimentando diretamente `DB-026` (`submission_evaluations`), `BE-025`, `BE-026`,
-- `FE-025` e `FE-036` (painel de pendências do portal do aluno):
-- 1. Constraint UNIQUE composta `uq_task_submissions_task_student (task_id, student_id)`
--    (e `uq_task_submissions_task_enrollment (task_id, enrollment_id)`).
-- 2. Índices em `(student_id, status)` para consulta instantânea da lista de
--    pendências do estudante, além de `(task_id, status)` e `(enrollment_id, status)`.
-- 3. Chaves estrangeiras íntegras com `ON DELETE RESTRICT ON UPDATE CASCADE` para
--    `practical_tasks`, `users` e `enrollments`.
-- 4. Trigger PL/pgSQL `trg_task_submissions_validate_and_touch` assegurando:
--    - coerência entre `enrollment_id` e `student_id`;
--    - pertencimento da matrícula à mesma turma da tarefa prática;
--    - matrícula com status `ACTIVE` na criação da submissão;
--    - `final_task_score <= practical_tasks.max_score`;
--    - controle de transições de estado (bloqueia regressão `EVALUATED -> PENDING`),
--      preenchimento automático de `completed_at` e atualização de `updated_at`.
-- =============================================================================

-- 1. Garantir extensão pgcrypto para geração de UUID v4 nativo
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Garantir existência do enum nativo submission_status_enum (criado em DB-005)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'submission_status_enum') THEN
        CREATE TYPE submission_status_enum AS ENUM ('PENDING', 'SUBMITTED', 'EVALUATED', 'LATE');
    END IF;
END
$$;

-- 3. Criar tabela de submissões e entregas práticas (`task_submissions`)
CREATE TABLE IF NOT EXISTS task_submissions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    task_id UUID NOT NULL,
    student_id UUID NOT NULL,
    enrollment_id UUID NOT NULL,
    status submission_status_enum NOT NULL DEFAULT 'PENDING',
    completed_at TIMESTAMPTZ,
    evidence_url VARCHAR(500),
    student_notes TEXT,
    final_task_score NUMERIC(4,2),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Critério de Aceitação 1: Unicidade por tarefa prática e estudante/matrícula
    CONSTRAINT uq_task_submissions_task_student UNIQUE (task_id, student_id),
    CONSTRAINT uq_task_submissions_task_enrollment UNIQUE (task_id, enrollment_id),

    -- Regras de domínio: nota final entre 0.00 e 10.00 e URL de evidência HTTP/HTTPS
    CONSTRAINT chk_task_submissions_score CHECK (
        final_task_score IS NULL OR (final_task_score >= 0.00 AND final_task_score <= 10.00)
    ),
    CONSTRAINT chk_task_submissions_evidence_url CHECK (
        evidence_url IS NULL OR evidence_url ~* '^https?://'
    ),

    -- Critério de Aceitação 3: Integridade referencial estrita (ON DELETE RESTRICT)
    CONSTRAINT fk_task_submissions_task
        FOREIGN KEY (task_id) REFERENCES practical_tasks (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_task_submissions_student
        FOREIGN KEY (student_id) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_task_submissions_enrollment
        FOREIGN KEY (enrollment_id) REFERENCES enrollments (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 4. Critério de Aceitação 2: Índice em (student_id, status) para pendências do portal do aluno (FE-036 / BE-026)
CREATE INDEX IF NOT EXISTS idx_task_submissions_student_status
    ON task_submissions USING BTREE (student_id, status);

-- Índices auxiliares para painel docente (BE-025 / FE-025) e visão 360° (DB-036)
CREATE INDEX IF NOT EXISTS idx_task_submissions_task_status
    ON task_submissions USING BTREE (task_id, status);

CREATE INDEX IF NOT EXISTS idx_task_submissions_enrollment_status
    ON task_submissions USING BTREE (enrollment_id, status);

-- 5. Função e Trigger PL/pgSQL para matrícula ativa na turma, nota <= max_score e transições de status
CREATE OR REPLACE FUNCTION fn_task_submissions_validate_and_touch()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_task_class_id UUID;
    v_task_max_score NUMERIC(4,2);
    v_enrollment_student_id UUID;
    v_enrollment_class_id UUID;
    v_enrollment_status enrollment_status_enum;
BEGIN
    SELECT pt.class_id, pt.max_score
      INTO v_task_class_id, v_task_max_score
      FROM practical_tasks pt
     WHERE pt.id = NEW.task_id;

    SELECT e.student_id, e.class_id, e.status
      INTO v_enrollment_student_id, v_enrollment_class_id, v_enrollment_status
      FROM enrollments e
     WHERE e.id = NEW.enrollment_id;

    -- 5.1. Garantir que enrollment_id pertence ao mesmo student_id
    IF v_enrollment_student_id IS NOT NULL AND v_enrollment_student_id <> NEW.student_id THEN
        RAISE EXCEPTION
            'Integridade de matrícula violada: a matrícula % pertence ao estudante % e não ao estudante %.',
            NEW.enrollment_id, v_enrollment_student_id, NEW.student_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_task_submissions_enrollment_student';
    END IF;

    -- 5.2. Garantir que a matrícula pertence à mesma turma da tarefa prática
    IF v_enrollment_class_id IS NOT NULL
       AND v_task_class_id IS NOT NULL
       AND v_enrollment_class_id <> v_task_class_id THEN
        RAISE EXCEPTION
            'Integridade de turma violada: a matrícula % pertence à turma % e não à turma % da tarefa %.',
            NEW.enrollment_id, v_enrollment_class_id, v_task_class_id, NEW.task_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_task_submissions_enrollment_class';
    END IF;

    -- 5.3. Critério 3: Assegurar vínculo ativo (status = 'ACTIVE') na turma ao registrar nova submissão
    IF TG_OP = 'INSERT' AND v_enrollment_status IS NOT NULL AND v_enrollment_status <> 'ACTIVE' THEN
        RAISE EXCEPTION
            'Vínculo inativo: a matrícula % possui status "%" e exige status "ACTIVE" para receber entregas práticas.',
            NEW.enrollment_id, v_enrollment_status
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_task_submissions_enrollment_active';
    END IF;

    -- 5.4. Garantir que final_task_score nunca ultrapasse practical_tasks.max_score
    IF NEW.final_task_score IS NOT NULL
       AND v_task_max_score IS NOT NULL
       AND NEW.final_task_score > v_task_max_score THEN
        RAISE EXCEPTION
            'Nota inválida: final_task_score (%) excede max_score (%) da tarefa prática %.',
            NEW.final_task_score, v_task_max_score, NEW.task_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_task_submissions_score_exceeds_max';
    END IF;

    -- 5.5. Controle de transição de estado: impede regressão de EVALUATED para PENDING
    IF TG_OP = 'UPDATE' AND OLD.status = 'EVALUATED' AND NEW.status = 'PENDING' THEN
        RAISE EXCEPTION
            'Transição de estado inválida na submissão %: uma submissão já avaliada (EVALUATED) não pode retornar para PENDING.',
            NEW.id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_task_submissions_status_transition';
    END IF;

    -- 5.6. Preencher completed_at automaticamente ao concluir/avaliar e atualizar updated_at
    IF NEW.status IN ('SUBMITTED', 'EVALUATED') AND NEW.completed_at IS NULL THEN
        NEW.completed_at := CURRENT_TIMESTAMP;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        NEW.updated_at := CURRENT_TIMESTAMP;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_task_submissions_validate_and_touch ON task_submissions;

CREATE TRIGGER trg_task_submissions_validate_and_touch
    BEFORE INSERT OR UPDATE ON task_submissions
    FOR EACH ROW
    EXECUTE FUNCTION fn_task_submissions_validate_and_touch();

-- 6. Metadados de catálogo PostgreSQL (COMMENT ON)
COMMENT ON TABLE task_submissions IS
    'Submissões e controle de estado de entrega/execução das tarefas práticas de oficina por estudante (DB-025). Alimenta DB-026, BE-025, BE-026 e FE-036.';

COMMENT ON CONSTRAINT uq_task_submissions_task_student ON task_submissions IS
    'Regra DB-025: garante no máximo uma entrega consolidada por estudante em cada atividade prática.';


-- >>> MIGRATION: 20261123050000_create_submission_evaluations_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: AVALIAÇÕES POR RUBRICA (DB-026)
-- Versão: 20261123050000_create_submission_evaluations_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `submission_evaluations` (EPIC-04: Atividades Práticas
-- de Oficina & Competências) para registrar a nota (`score_awarded`), o nível
-- de domínio técnico (`achieved_level`, escala 1..5) e o feedback técnico
-- atribuído pelo docente avaliador em cada rubrica (`task_criteria`) de uma
-- entrega prática (`task_submissions`), fornecendo os dados reais verificados
-- para comparação com a autoavaliação do estudante (`DB-038` / `BE-037`) e
-- desbloqueando `DB-030`, `DB-033`, `BE-025` e `FE-026`:
-- 1. Constraint UNIQUE composta `uq_submission_evaluations_composite (submission_id, criterion_id)`
--    impedindo duas avaliações concorrentes para a mesma rubrica na mesma entrega.
-- 2. Validação CHECK `chk_submission_evaluations_level` exigindo `achieved_level BETWEEN 1 AND 5`
--    e `chk_submission_evaluations_score` exigindo `score_awarded BETWEEN 0.00 AND 10.00`.
-- 3. Chaves estrangeiras íntegras (`ON DELETE RESTRICT ON UPDATE CASCADE`) para
--    `task_submissions`, `task_criteria` e `users` (`evaluator_id` identificando
--    o docente avaliador).
-- 4. Trigger BEFORE `trg_submission_evaluations_validate_integrity` assegurando:
--    - `evaluator_id` não possui `role = 'STUDENT'` (exige perfil docente/coordenação/admin);
--    - `evaluator_id` não é o próprio estudante dono da submissão;
--    - `criterion_id` pertence à mesma tarefa prática (`task_id`) da submissão;
--    - `score_awarded <= practical_tasks.max_score`.
-- 5. Função `fn_calculate_submission_consolidated_score` + Trigger AFTER
--    `trg_submission_evaluations_sync_final_score` consolidando automaticamente
--    a média ponderada (`task_criteria.weight`) em `task_submissions.final_task_score`
--    e promovendo o status para `EVALUATED` quando todas as rubricas da peça
--    estiverem avaliadas.
-- =============================================================================

-- 1. Garantir extensão pgcrypto para geração de UUID v4 nativo
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Criar tabela de avaliações por rubrica dos professores (`submission_evaluations`)
CREATE TABLE IF NOT EXISTS submission_evaluations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    submission_id UUID NOT NULL,
    criterion_id UUID NOT NULL,
    evaluator_id UUID NOT NULL,
    achieved_level INTEGER NOT NULL,
    score_awarded NUMERIC(4,2) NOT NULL,
    technical_feedback TEXT,
    evaluated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Critério de Aceitação 1: Unicidade por submissão e critério/rubrica
    CONSTRAINT uq_submission_evaluations_composite UNIQUE (submission_id, criterion_id),

    -- Critério de Aceitação 2: Nível de domínio na escala SENAI de 1 a 5
    CONSTRAINT chk_submission_evaluations_level CHECK (achieved_level BETWEEN 1 AND 5),

    -- Regra de domínio: nota atribuída à rubrica entre 0.00 e 10.00
    CONSTRAINT chk_submission_evaluations_score CHECK (score_awarded >= 0.00 AND score_awarded <= 10.00),

    -- Integridade referencial estrita (ON DELETE RESTRICT protege histórico avaliado)
    CONSTRAINT fk_submission_evaluations_submission
        FOREIGN KEY (submission_id) REFERENCES task_submissions (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_submission_evaluations_criterion
        FOREIGN KEY (criterion_id) REFERENCES task_criteria (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    -- Critério de Aceitação 3: FK para evaluator_id identificando o docente avaliador
    CONSTRAINT fk_submission_evaluations_evaluator
        FOREIGN KEY (evaluator_id) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 3. Índices B-Tree para consolidação de notas, rastreio por rubrica/competência (DB-033/DB-038) e auditoria docente
CREATE INDEX IF NOT EXISTS idx_submission_evaluations_submission
    ON submission_evaluations USING BTREE (submission_id);

CREATE INDEX IF NOT EXISTS idx_submission_evaluations_criterion
    ON submission_evaluations USING BTREE (criterion_id);

CREATE INDEX IF NOT EXISTS idx_submission_evaluations_evaluator
    ON submission_evaluations USING BTREE (evaluator_id, evaluated_at);

-- 4. Função e Trigger PL/pgSQL BEFORE para integridade docente, coerência rubrica-tarefa e teto de nota
CREATE OR REPLACE FUNCTION fn_submission_evaluations_validate_integrity()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_evaluator_role user_role_enum;
    v_submission_task_id UUID;
    v_submission_student_id UUID;
    v_criterion_task_id UUID;
    v_task_max_score NUMERIC(4,2);
BEGIN
    -- 4.1. Critério de Aceitação 3: validar que evaluator_id possui perfil docente (não STUDENT)
    SELECT u.role
      INTO v_evaluator_role
      FROM users u
     WHERE u.id = NEW.evaluator_id;

    IF FOUND AND v_evaluator_role = 'STUDENT' THEN
        RAISE EXCEPTION
            'Integridade de perfil violada: o usuário % possui role "STUDENT" e não pode registrar avaliações docentes em submission_evaluations.',
            NEW.evaluator_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_submission_evaluations_evaluator_role';
    END IF;

    -- 4.2. Carregar tarefa e estudante da submissão
    SELECT ts.task_id, ts.student_id
      INTO v_submission_task_id, v_submission_student_id
      FROM task_submissions ts
     WHERE ts.id = NEW.submission_id;

    -- Impedir autoavaliação indevida na tabela docente (autoavaliação pertence a student_self_assessments — DB-032)
    IF v_submission_student_id IS NOT NULL AND NEW.evaluator_id = v_submission_student_id THEN
        RAISE EXCEPTION
            'Autoavaliação bloqueada em submission_evaluations: o avaliador % não pode ser o próprio estudante da submissão %.',
            NEW.evaluator_id, NEW.submission_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_submission_evaluations_no_self_eval';
    END IF;

    -- 4.3. Garantir que criterion_id pertence à mesma practical_task da submissão
    SELECT tc.task_id
      INTO v_criterion_task_id
      FROM task_criteria tc
     WHERE tc.id = NEW.criterion_id;

    IF v_submission_task_id IS NOT NULL
       AND v_criterion_task_id IS NOT NULL
       AND v_submission_task_id <> v_criterion_task_id THEN
        RAISE EXCEPTION
            'Integridade de rubrica violada: o critério % pertence à tarefa % e não à tarefa % da submissão %.',
            NEW.criterion_id, v_criterion_task_id, v_submission_task_id, NEW.submission_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_submission_evaluations_criterion_task';
    END IF;

    -- 4.4. Garantir que score_awarded não excede practical_tasks.max_score
    IF v_submission_task_id IS NOT NULL THEN
        SELECT pt.max_score
          INTO v_task_max_score
          FROM practical_tasks pt
         WHERE pt.id = v_submission_task_id;

        IF v_task_max_score IS NOT NULL AND NEW.score_awarded > v_task_max_score THEN
            RAISE EXCEPTION
                'Nota de rubrica inválida: score_awarded (%) excede max_score (%) da tarefa prática %.',
                NEW.score_awarded, v_task_max_score, v_submission_task_id
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_submission_evaluations_score_exceeds_max';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_submission_evaluations_validate_integrity ON submission_evaluations;

CREATE TRIGGER trg_submission_evaluations_validate_integrity
    BEFORE INSERT OR UPDATE ON submission_evaluations
    FOR EACH ROW
    EXECUTE FUNCTION fn_submission_evaluations_validate_integrity();

-- 5. Função PL/pgSQL para cálculo da nota consolidada ponderada da submissão (DoD DB-026)
CREATE OR REPLACE FUNCTION fn_calculate_submission_consolidated_score(p_submission_id UUID)
RETURNS NUMERIC(4,2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_weighted_score NUMERIC(10,4);
    v_total_weight NUMERIC(10,4);
    v_max_score NUMERIC(4,2);
    v_consolidated NUMERIC(4,2);
BEGIN
    SELECT pt.max_score
      INTO v_max_score
      FROM task_submissions ts
      JOIN practical_tasks pt ON pt.id = ts.task_id
     WHERE ts.id = p_submission_id;

    IF NOT FOUND THEN
        RETURN NULL;
    END IF;

    SELECT SUM(se.score_awarded * tc.weight), SUM(tc.weight)
      INTO v_weighted_score, v_total_weight
      FROM submission_evaluations se
      JOIN task_criteria tc ON tc.id = se.criterion_id
     WHERE se.submission_id = p_submission_id;

    IF v_total_weight IS NULL OR v_total_weight <= 0 THEN
        RETURN NULL;
    END IF;

    v_consolidated := ROUND(v_weighted_score / v_total_weight, 2);

    IF v_max_score IS NOT NULL AND v_consolidated > v_max_score THEN
        v_consolidated := v_max_score;
    END IF;

    RETURN v_consolidated;
END;
$$;

-- 6. Trigger PL/pgSQL AFTER para sincronizar task_submissions.final_task_score e status EVALUATED
CREATE OR REPLACE FUNCTION fn_submission_evaluations_sync_final_score()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_target_submission_id UUID;
    v_consolidated_score NUMERIC(4,2);
    v_total_criteria INTEGER;
    v_evaluated_criteria INTEGER;
BEGIN
    v_target_submission_id := CASE WHEN TG_OP = 'DELETE' THEN OLD.submission_id ELSE NEW.submission_id END;

    v_consolidated_score := fn_calculate_submission_consolidated_score(v_target_submission_id);

    SELECT COUNT(tc.id)
      INTO v_total_criteria
      FROM task_submissions ts
      JOIN task_criteria tc ON tc.task_id = ts.task_id
     WHERE ts.id = v_target_submission_id;

    SELECT COUNT(se.id)
      INTO v_evaluated_criteria
      FROM submission_evaluations se
     WHERE se.submission_id = v_target_submission_id;

    UPDATE task_submissions
       SET final_task_score = v_consolidated_score,
           status = CASE
               WHEN v_total_criteria > 0 AND v_evaluated_criteria >= v_total_criteria
                   THEN 'EVALUATED'::submission_status_enum
               ELSE status
           END,
           completed_at = CASE
               WHEN v_total_criteria > 0 AND v_evaluated_criteria >= v_total_criteria AND completed_at IS NULL
                   THEN CURRENT_TIMESTAMP
               ELSE completed_at
           END,
           updated_at = CURRENT_TIMESTAMP
     WHERE id = v_target_submission_id;

    -- Caso uma atualização tenha alterado submission_id, recalcular também a submissão anterior
    IF TG_OP = 'UPDATE' AND OLD.submission_id IS DISTINCT FROM NEW.submission_id THEN
        UPDATE task_submissions
           SET final_task_score = fn_calculate_submission_consolidated_score(OLD.submission_id),
               updated_at = CURRENT_TIMESTAMP
         WHERE id = OLD.submission_id;
    END IF;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_submission_evaluations_sync_final_score ON submission_evaluations;

CREATE TRIGGER trg_submission_evaluations_sync_final_score
    AFTER INSERT OR UPDATE OR DELETE ON submission_evaluations
    FOR EACH ROW
    EXECUTE FUNCTION fn_submission_evaluations_sync_final_score();

-- 7. Metadados de catálogo PostgreSQL (COMMENT ON)
COMMENT ON TABLE submission_evaluations IS
    'Avaliações por rubrica/critério técnico registradas pelo docente sobre cada entrega prática (DB-026). Fornece evidência real para comparação com autoavaliação (DB-038 / BE-037) e consolida task_submissions.final_task_score.';

COMMENT ON CONSTRAINT uq_submission_evaluations_composite ON submission_evaluations IS
    'Regra DB-026: garante no máximo uma avaliação docente por par (submission_id, criterion_id).';

COMMENT ON CONSTRAINT chk_submission_evaluations_level ON submission_evaluations IS
    'Regra DB-026: achieved_level deve estar na escala inteira SENAI de domínio técnico entre 1 e 5.';

COMMENT ON CONSTRAINT fk_submission_evaluations_evaluator ON submission_evaluations IS
    'Regra DB-026: identifica o docente avaliador (users.id) com proteção ON DELETE RESTRICT e validação de perfil não-STUDENT via trigger.';

COMMENT ON FUNCTION fn_calculate_submission_consolidated_score(UUID) IS
    'Calcula a média ponderada de score_awarded pelos pesos de task_criteria para consolidar task_submissions.final_task_score (DoD DB-026).';


-- >>> MIGRATION: 20261123060000_create_academic_assessments_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: AVALIAÇÕES FORMATIVAS E PROVAS (DB-027)
-- Versão: 20261123060000_create_academic_assessments_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `academic_assessments` (EPIC-03: Diário de Classe: Notas
-- & Frequência) para cadastrar provas teóricas, microavaliações e projetos
-- aplicados por turma (`classes`), disciplina (`subjects`) e, opcionalmente,
-- módulo prático SENAI (`learning_modules`), com peso configurável (`weight`)
-- e nota máxima (`max_grade` padrão `10.00`), servindo de base direta para
-- `student_grades` (`DB-028`), `BE-027` e `FE-027`:
-- 1. Validação `chk_assessments_weight_positive` exigindo peso estritamente
--    maior que zero (`weight > 0.00 AND weight <= 9.99`, padrão `1.00`), além
--    de `chk_assessments_max_grade` (`0.00 < max_grade <= 10.00`, padrão `10.00`)
--    e `chk_assessments_title_not_blank` (`length(btrim(title)) >= 3`).
-- 2. Vinculação obrigatória (`NOT NULL`) à turma (`fk_assessments_class`) e à
--    disciplina (`fk_assessments_subject`), além de vínculo opcional ao módulo
--    (`fk_assessments_module`), todos com `ON DELETE RESTRICT ON UPDATE CASCADE`.
-- 3. Índices B-Tree para ordenação cronológica por `application_date`:
--    `idx_academic_assessments_class_subject_date (class_id, subject_id, application_date)`
--    e `idx_academic_assessments_application_date (application_date)`, além de
--    `idx_academic_assessments_module` e `idx_academic_assessments_type`.
-- 4. Trigger PL/pgSQL `trg_academic_assessments_validate_integrity` garantindo:
--    - `subject_id` pertence ao mesmo curso (`course_id`) da turma `class_id`;
--    - quando `module_id` for informado, o módulo pertence à disciplina `subject_id`.
-- =============================================================================

-- 1. Garantir extensão pgcrypto para geração de UUID v4 nativo
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Garantir existência do enum nativo assessment_type_enum (criado em DB-005)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'assessment_type_enum') THEN
        CREATE TYPE assessment_type_enum AS ENUM ('EXAM', 'MICRO_EVALUATION', 'PROJECT');
    END IF;
END
$$;

-- 3. Criar tabela de avaliações formativas e provas (`academic_assessments`)
CREATE TABLE IF NOT EXISTS academic_assessments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    class_id UUID NOT NULL,
    subject_id UUID NOT NULL,
    module_id UUID,
    title VARCHAR(150) NOT NULL,
    assessment_type assessment_type_enum NOT NULL,
    weight NUMERIC(3,2) NOT NULL DEFAULT 1.00,
    application_date DATE NOT NULL,
    max_grade NUMERIC(4,2) NOT NULL DEFAULT 10.00,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Critério de Aceitação 1: Peso estritamente maior que zero (até 9.99 para composição ponderada)
    CONSTRAINT chk_assessments_weight_positive CHECK (weight > 0.00 AND weight <= 9.99),

    -- Regra de domínio: nota máxima estritamente positiva até 10.00 (padrão 10.00)
    CONSTRAINT chk_assessments_max_grade CHECK (max_grade > 0.00 AND max_grade <= 10.00),

    -- Higiene de domínio: título descritivo mínimo de 3 caracteres úteis
    CONSTRAINT chk_assessments_title_not_blank CHECK (length(btrim(title)) >= 3),

    -- Critério de Aceitação 2: Vinculação obrigatória a turma e disciplina (ON DELETE RESTRICT)
    CONSTRAINT fk_assessments_class
        FOREIGN KEY (class_id) REFERENCES classes (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_assessments_subject
        FOREIGN KEY (subject_id) REFERENCES subjects (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    -- Vinculação opcional a módulo prático SENAI (ON DELETE RESTRICT protege histórico avaliado)
    CONSTRAINT fk_assessments_module
        FOREIGN KEY (module_id) REFERENCES learning_modules (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 4. Critério de Aceitação 3: Índices B-Tree para ordenação rápida por application_date (BE-027 / FE-027)
CREATE INDEX IF NOT EXISTS idx_academic_assessments_class_subject_date
    ON academic_assessments USING BTREE (class_id, subject_id, application_date);

CREATE INDEX IF NOT EXISTS idx_academic_assessments_application_date
    ON academic_assessments USING BTREE (application_date);

-- Índices auxiliares para consolidação por módulo prático (BE-028) e filtro por tipo avaliativo
CREATE INDEX IF NOT EXISTS idx_academic_assessments_module
    ON academic_assessments USING BTREE (module_id);

CREATE INDEX IF NOT EXISTS idx_academic_assessments_type
    ON academic_assessments USING BTREE (assessment_type);

-- 5. Função e Trigger PL/pgSQL para coerência curricular (turma-disciplina e disciplina-módulo)
CREATE OR REPLACE FUNCTION fn_academic_assessments_validate_integrity()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_class_course_id UUID;
    v_subject_course_id UUID;
    v_module_subject_id UUID;
BEGIN
    -- 5.1. Garantir que a disciplina pertença ao mesmo curso da turma
    IF TG_OP = 'INSERT'
       OR NEW.class_id IS DISTINCT FROM OLD.class_id
       OR NEW.subject_id IS DISTINCT FROM OLD.subject_id THEN
        SELECT c.course_id
          INTO v_class_course_id
          FROM classes c
         WHERE c.id = NEW.class_id;

        SELECT s.course_id
          INTO v_subject_course_id
          FROM subjects s
         WHERE s.id = NEW.subject_id;

        IF v_class_course_id IS NOT NULL
           AND v_subject_course_id IS NOT NULL
           AND v_class_course_id <> v_subject_course_id THEN
            RAISE EXCEPTION
                'Integridade curricular violada: a disciplina % pertence ao curso % e não ao curso % da turma %.',
                NEW.subject_id, v_subject_course_id, v_class_course_id, NEW.class_id
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_academic_assessments_subject_course';
        END IF;
    END IF;

    -- 5.2. Quando module_id for informado, garantir que o módulo pertença à disciplina informada
    IF NEW.module_id IS NOT NULL AND (
        TG_OP = 'INSERT'
        OR NEW.module_id IS DISTINCT FROM OLD.module_id
        OR NEW.subject_id IS DISTINCT FROM OLD.subject_id
    ) THEN
        SELECT lm.subject_id
          INTO v_module_subject_id
          FROM learning_modules lm
         WHERE lm.id = NEW.module_id;

        IF FOUND AND v_module_subject_id <> NEW.subject_id THEN
            RAISE EXCEPTION
                'Integridade modular violada: o módulo prático % pertence à disciplina % e não à disciplina %.',
                NEW.module_id, v_module_subject_id, NEW.subject_id
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_academic_assessments_module_subject';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_academic_assessments_validate_integrity ON academic_assessments;

CREATE TRIGGER trg_academic_assessments_validate_integrity
    BEFORE INSERT OR UPDATE ON academic_assessments
    FOR EACH ROW
    EXECUTE FUNCTION fn_academic_assessments_validate_integrity();

-- 6. Metadados de catálogo PostgreSQL (COMMENT ON)
COMMENT ON TABLE academic_assessments IS
    'Avaliações teóricas, microavaliações e projetos formativos aplicados por turma, disciplina e módulo opcional (DB-027). Base para student_grades (DB-028), BE-027 e FE-027.';

COMMENT ON CONSTRAINT chk_assessments_weight_positive ON academic_assessments IS
    'Regra DB-027: o peso (weight) da avaliação deve ser estritamente maior que 0.00 (até 9.99) para composição de média ponderada.';

COMMENT ON CONSTRAINT chk_assessments_max_grade ON academic_assessments IS
    'Regra DB-027: max_grade deve ser estritamente maior que 0.00 e menor ou igual a 10.00 (padrão 10.00).';


-- >>> MIGRATION: 20261123070000_create_student_grades_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: NOTAS E MENÇÕES FINAIS (DB-028)
-- Versão: 20261123070000_create_student_grades_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `student_grades` (EPIC-03: Diário de Classe: Notas &
-- Frequência) para armazenar as notas individuais e notas de recuperação
-- obtidas por cada estudante nas avaliações formativas e provas
-- (`academic_assessments`), com precisão de duas casas decimais (`NUMERIC(4,2)`)
-- e rastreabilidade completa de lançamentos e alterações em `audit_logs`
-- (`DB-009` / `BE-048`), desbloqueando `DB-029`, `DB-030`, `DB-033`, `DB-034`,
-- `DB-036`, `DB-047`, `BE-027`, `BE-028`, `FE-027`, `FE-028` e `FE-037`:
-- 1. Constraint UNIQUE composta `uq_student_grades_assessment_student (assessment_id, student_id)`
--    (e `uq_student_grades_assessment_enrollment (assessment_id, enrollment_id)`).
-- 2. CHECK constraints `chk_student_grades_value` e `chk_student_grades_recovery`
--    garantindo `grade_value` e `recovery_grade` (quando informada) entre `0.00` e `10.00`.
-- 3. Vínculo obrigatório com `enrollment_id` válido (`fk_student_grades_enrollment`
--    com `ON DELETE RESTRICT`) + trigger BEFORE validando coerência matrícula/aluno/turma,
--    matrícula `ACTIVE` no lançamento, perfil docente de `recorded_by` (bloqueio de
--    `STUDENT` e auto-lançamento) e teto `<= academic_assessments.max_grade`.
-- 4. Trigger AFTER `trg_student_grades_audit_update` disparando log automático
--    em `audit_logs` (`DB-009`) para qualquer alteração posterior em nota já publicada.
-- =============================================================================

-- 1. Garantir extensão pgcrypto para geração de UUID v4 nativo
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Criar tabela de notas e menções finais (`student_grades`)
CREATE TABLE IF NOT EXISTS student_grades (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    assessment_id UUID NOT NULL,
    enrollment_id UUID NOT NULL,
    student_id UUID NOT NULL,
    recorded_by UUID NOT NULL,
    grade_value NUMERIC(4,2) NOT NULL,
    recovery_grade NUMERIC(4,2),
    comments TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Critério de Aceitação 1: Unicidade por avaliação formativa e estudante/matrícula
    CONSTRAINT uq_student_grades_assessment_student UNIQUE (assessment_id, student_id),
    CONSTRAINT uq_student_grades_assessment_enrollment UNIQUE (assessment_id, enrollment_id),

    -- Critério de Aceitação 2: Precisão numérica e intervalo obrigatório entre 0.00 e 10.00
    CONSTRAINT chk_student_grades_value CHECK (grade_value >= 0.00 AND grade_value <= 10.00),
    CONSTRAINT chk_student_grades_recovery CHECK (
        recovery_grade IS NULL OR (recovery_grade >= 0.00 AND recovery_grade <= 10.00)
    ),

    -- Integridade referencial estrita (ON DELETE RESTRICT protege histórico acadêmico)
    CONSTRAINT fk_student_grades_assessment
        FOREIGN KEY (assessment_id) REFERENCES academic_assessments (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    -- Critério de Aceitação 3: Vínculo obrigatório com enrollment_id válido
    CONSTRAINT fk_student_grades_enrollment
        FOREIGN KEY (enrollment_id) REFERENCES enrollments (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_student_grades_student
        FOREIGN KEY (student_id) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_student_grades_recorded_by
        FOREIGN KEY (recorded_by) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 3. Índices B-Tree para lançamento de notas (BE-027), fechamento de médias (BE-028) e boletim do aluno (FE-037)
CREATE INDEX IF NOT EXISTS idx_student_grades_assessment
    ON student_grades USING BTREE (assessment_id);

CREATE INDEX IF NOT EXISTS idx_student_grades_student
    ON student_grades USING BTREE (student_id);

CREATE INDEX IF NOT EXISTS idx_student_grades_enrollment
    ON student_grades USING BTREE (enrollment_id);

CREATE INDEX IF NOT EXISTS idx_student_grades_recorded_by
    ON student_grades USING BTREE (recorded_by, updated_at);

-- 4. Função e Trigger PL/pgSQL BEFORE para validar matrícula ativa/turma, perfil docente e teto max_grade
CREATE OR REPLACE FUNCTION fn_student_grades_validate_and_touch()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_assessment_class_id UUID;
    v_assessment_max_grade NUMERIC(4,2);
    v_enrollment_student_id UUID;
    v_enrollment_class_id UUID;
    v_enrollment_status enrollment_status_enum;
    v_recorder_role user_role_enum;
BEGIN
    -- 4.1. Carregar turma e nota máxima da avaliação formativa
    SELECT aa.class_id, aa.max_grade
      INTO v_assessment_class_id, v_assessment_max_grade
      FROM academic_assessments aa
     WHERE aa.id = NEW.assessment_id;

    -- 4.2. Carregar matrícula do estudante (Critério de Aceitação 3)
    SELECT e.student_id, e.class_id, e.status
      INTO v_enrollment_student_id, v_enrollment_class_id, v_enrollment_status
      FROM enrollments e
     WHERE e.id = NEW.enrollment_id;

    IF v_enrollment_student_id IS NOT NULL AND v_enrollment_student_id <> NEW.student_id THEN
        RAISE EXCEPTION
            'Integridade de matrícula violada: a matrícula % pertence ao estudante % e não ao estudante %.',
            NEW.enrollment_id, v_enrollment_student_id, NEW.student_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_student_grades_enrollment_student';
    END IF;

    IF v_enrollment_class_id IS NOT NULL
       AND v_assessment_class_id IS NOT NULL
       AND v_enrollment_class_id <> v_assessment_class_id THEN
        RAISE EXCEPTION
            'Integridade de turma violada: a matrícula % pertence à turma % e não à turma % da avaliação %.',
            NEW.enrollment_id, v_enrollment_class_id, v_assessment_class_id, NEW.assessment_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_student_grades_enrollment_class';
    END IF;

    IF TG_OP = 'INSERT' AND v_enrollment_status IS NOT NULL AND v_enrollment_status <> 'ACTIVE' THEN
        RAISE EXCEPTION
            'Vínculo inativo: a matrícula % possui status "%" e exige status "ACTIVE" para lançamento de novas notas.',
            NEW.enrollment_id, v_enrollment_status
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_student_grades_enrollment_active';
    END IF;

    -- 4.3. Validar que recorded_by pertence a um perfil docente/gestão (não STUDENT) e não ao próprio aluno
    SELECT u.role
      INTO v_recorder_role
      FROM users u
     WHERE u.id = NEW.recorded_by;

    IF FOUND AND v_recorder_role = 'STUDENT' THEN
        RAISE EXCEPTION
            'Integridade de perfil violada: o usuário % possui role "STUDENT" e não pode lançar notas em student_grades.',
            NEW.recorded_by
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_student_grades_recorder_role';
    END IF;

    IF NEW.recorded_by = NEW.student_id THEN
        RAISE EXCEPTION
            'Auto-lançamento bloqueado em student_grades: o responsável % não pode lançar nota para si mesmo.',
            NEW.recorded_by
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_student_grades_no_self_grading';
    END IF;

    -- 4.4. Validar que grade_value e recovery_grade nunca excedem academic_assessments.max_grade
    IF v_assessment_max_grade IS NOT NULL AND NEW.grade_value > v_assessment_max_grade THEN
        RAISE EXCEPTION
            'Nota inválida: grade_value (%) excede max_grade (%) da avaliação %.',
            NEW.grade_value, v_assessment_max_grade, NEW.assessment_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_student_grades_exceeds_max_grade';
    END IF;

    IF v_assessment_max_grade IS NOT NULL
       AND NEW.recovery_grade IS NOT NULL
       AND NEW.recovery_grade > v_assessment_max_grade THEN
        RAISE EXCEPTION
            'Nota de recuperação inválida: recovery_grade (%) excede max_grade (%) da avaliação %.',
            NEW.recovery_grade, v_assessment_max_grade, NEW.assessment_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_student_grades_exceeds_max_grade';
    END IF;

    IF TG_OP = 'UPDATE' THEN
        NEW.updated_at := CURRENT_TIMESTAMP;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_student_grades_validate_and_touch ON student_grades;

CREATE TRIGGER trg_student_grades_validate_and_touch
    BEFORE INSERT OR UPDATE ON student_grades
    FOR EACH ROW
    EXECUTE FUNCTION fn_student_grades_validate_and_touch();

-- 5. Observação Técnica: Trigger AFTER UPDATE registrando alterações em notas publicadas em audit_logs (DB-009 / BE-048)
CREATE OR REPLACE FUNCTION fn_student_grades_audit_update()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.grade_value IS DISTINCT FROM NEW.grade_value
       OR OLD.recovery_grade IS DISTINCT FROM NEW.recovery_grade
       OR OLD.comments IS DISTINCT FROM NEW.comments THEN
        INSERT INTO audit_logs (
            user_id,
            action,
            entity,
            entity_id,
            old_values,
            new_values
        )
        VALUES (
            NEW.recorded_by,
            'GRADE_UPDATED',
            'student_grades',
            NEW.id::TEXT,
            jsonb_build_object(
                'assessment_id', OLD.assessment_id,
                'enrollment_id', OLD.enrollment_id,
                'student_id', OLD.student_id,
                'grade_value', OLD.grade_value,
                'recovery_grade', OLD.recovery_grade,
                'comments', OLD.comments
            ),
            jsonb_build_object(
                'assessment_id', NEW.assessment_id,
                'enrollment_id', NEW.enrollment_id,
                'student_id', NEW.student_id,
                'grade_value', NEW.grade_value,
                'recovery_grade', NEW.recovery_grade,
                'comments', NEW.comments
            )
        );
    END IF;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_student_grades_audit_update ON student_grades;

CREATE TRIGGER trg_student_grades_audit_update
    AFTER UPDATE ON student_grades
    FOR EACH ROW
    EXECUTE FUNCTION fn_student_grades_audit_update();

-- 6. Metadados de catálogo PostgreSQL (COMMENT ON)
COMMENT ON TABLE student_grades IS
    'Notas individuais e de recuperação obtidas pelos estudantes nas avaliações formativas e provas (DB-028). Alterações posteriores disparam log automático em audit_logs (DB-009).';

COMMENT ON CONSTRAINT uq_student_grades_assessment_student ON student_grades IS
    'Regra DB-028: garante no máximo uma nota registrada por estudante em cada avaliação formativa.';

COMMENT ON CONSTRAINT chk_student_grades_value ON student_grades IS
    'Regra DB-028: grade_value deve estar entre 0.00 e 10.00 com precisão de 2 casas decimais.';

COMMENT ON CONSTRAINT chk_student_grades_recovery ON student_grades IS
    'Regra DB-028: recovery_grade, quando informada, deve estar entre 0.00 e 10.00 com precisão de 2 casas decimais.';


-- >>> MIGRATION: 20261123080000_enforce_closed_class_period_triggers
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: PERÍODO LETIVO FECHADO (DB-029)
-- Versão: 20261123080000_enforce_closed_class_period_triggers
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa proteção em nível de banco de dados (defesa em profundidade em
-- conjunto com o middleware BE-029 `check_class_is_active`) para impedir
-- alterações retroativas em diários de turmas encerradas (`classes.status IN
-- ('COMPLETED', 'ARCHIVED')`):
-- 1. Função auxiliar `fn_assert_class_not_closed(UUID, TEXT, TEXT)` consultando
--    `classes.status` e lançando exceção SQL clara (`SQLSTATE P0001`) contendo
--    o código `CLASS_PERIOD_CLOSED`, a frase `Período letivo encerrado` e o
--    nome `fn_prevent_closed_class_mutation` (detectável por BE-029).
-- 2. Função PL/pgSQL `fn_prevent_closed_class_mutation()` resolvendo a turma
--    alvo de forma íntegra para `student_grades`, `attendance_records`,
--    `task_submissions` e `submission_evaluations` em operações `INSERT`,
--    `UPDATE` e `DELETE`.
-- 3. Triggers BEFORE associadas às tabelas `student_grades`,
--    `attendance_records`, `task_submissions` e `submission_evaluations`.
-- 4. Consultas de leitura (`SELECT`) permanecem 100% liberadas para histórico,
--    boletins, auditoria e relatórios analíticos.
-- =============================================================================

-- 1. Função auxiliar reutilizável de validação de período letivo encerrado
CREATE OR REPLACE FUNCTION fn_assert_class_not_closed(
    p_class_id UUID,
    p_operation TEXT,
    p_table_name TEXT
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_class_code VARCHAR(40);
    v_class_status class_status_enum;
BEGIN
    IF p_class_id IS NULL THEN
        RETURN;
    END IF;

    SELECT c.code, c.status
      INTO v_class_code, v_class_status
      FROM classes c
     WHERE c.id = p_class_id;

    IF FOUND AND v_class_status IN ('COMPLETED', 'ARCHIVED') THEN
        RAISE EXCEPTION
            '[CLASS_PERIOD_CLOSED] Período letivo encerrado para esta turma (% — status "%"): operação % bloqueada na tabela % pela função fn_prevent_closed_class_mutation.',
            v_class_code, v_class_status, p_operation, p_table_name
            USING ERRCODE = 'P0001',
                  HINT = 'Turmas com status COMPLETED ou ARCHIVED são somente leitura (SELECT permitido). Reabra a turma via coordenação acadêmica para ajustes excepcionais.';
    END IF;
END;
$$;

-- 2. Função Trigger PL/pgSQL principal (DB-029): fn_prevent_closed_class_mutation()
CREATE OR REPLACE FUNCTION fn_prevent_closed_class_mutation()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_old_class_id UUID;
    v_new_class_id UUID;
BEGIN
    -- 2.1. Resolver class_id conforme a tabela monitorada
    IF TG_TABLE_NAME = 'student_grades' THEN
        IF TG_OP IN ('UPDATE', 'DELETE') THEN
            SELECT COALESCE(aa.class_id, e.class_id)
              INTO v_old_class_id
              FROM academic_assessments aa
              LEFT JOIN enrollments e ON e.id = OLD.enrollment_id
             WHERE aa.id = OLD.assessment_id;
        END IF;

        IF TG_OP IN ('INSERT', 'UPDATE') THEN
            SELECT COALESCE(aa.class_id, e.class_id)
              INTO v_new_class_id
              FROM academic_assessments aa
              LEFT JOIN enrollments e ON e.id = NEW.enrollment_id
             WHERE aa.id = NEW.assessment_id;
        END IF;

    ELSIF TG_TABLE_NAME = 'attendance_records' THEN
        IF TG_OP IN ('UPDATE', 'DELETE') THEN
            SELECT COALESCE(cl.class_id, e.class_id)
              INTO v_old_class_id
              FROM class_lessons cl
              LEFT JOIN enrollments e ON e.id = OLD.enrollment_id
             WHERE cl.id = OLD.lesson_id;
        END IF;

        IF TG_OP IN ('INSERT', 'UPDATE') THEN
            SELECT COALESCE(cl.class_id, e.class_id)
              INTO v_new_class_id
              FROM class_lessons cl
              LEFT JOIN enrollments e ON e.id = NEW.enrollment_id
             WHERE cl.id = NEW.lesson_id;
        END IF;

    ELSIF TG_TABLE_NAME = 'task_submissions' THEN
        IF TG_OP IN ('UPDATE', 'DELETE') THEN
            SELECT COALESCE(pt.class_id, e.class_id)
              INTO v_old_class_id
              FROM practical_tasks pt
              LEFT JOIN enrollments e ON e.id = OLD.enrollment_id
             WHERE pt.id = OLD.task_id;
        END IF;

        IF TG_OP IN ('INSERT', 'UPDATE') THEN
            SELECT COALESCE(pt.class_id, e.class_id)
              INTO v_new_class_id
              FROM practical_tasks pt
              LEFT JOIN enrollments e ON e.id = NEW.enrollment_id
             WHERE pt.id = NEW.task_id;
        END IF;

    ELSIF TG_TABLE_NAME = 'submission_evaluations' THEN
        IF TG_OP IN ('UPDATE', 'DELETE') THEN
            SELECT pt.class_id
              INTO v_old_class_id
              FROM task_submissions ts
              JOIN practical_tasks pt ON pt.id = ts.task_id
             WHERE ts.id = OLD.submission_id;
        END IF;

        IF TG_OP IN ('INSERT', 'UPDATE') THEN
            SELECT pt.class_id
              INTO v_new_class_id
              FROM task_submissions ts
              JOIN practical_tasks pt ON pt.id = ts.task_id
             WHERE ts.id = NEW.submission_id;
        END IF;
    END IF;

    -- 2.2. Validar bloqueio de período letivo encerrado (COMPLETED / ARCHIVED)
    IF v_old_class_id IS NOT NULL THEN
        PERFORM fn_assert_class_not_closed(v_old_class_id, TG_OP, TG_TABLE_NAME);
    END IF;

    IF v_new_class_id IS NOT NULL AND v_new_class_id IS DISTINCT FROM v_old_class_id THEN
        PERFORM fn_assert_class_not_closed(v_new_class_id, TG_OP, TG_TABLE_NAME);
    END IF;

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;

    RETURN NEW;
END;
$$;

-- 3. Triggers associadas às tabelas de notas, presenças, submissões e avaliações por rubrica
DROP TRIGGER IF EXISTS trg_student_grades_prevent_closed_class ON student_grades;
CREATE TRIGGER trg_student_grades_prevent_closed_class
    BEFORE INSERT OR UPDATE OR DELETE ON student_grades
    FOR EACH ROW
    EXECUTE FUNCTION fn_prevent_closed_class_mutation();

DROP TRIGGER IF EXISTS trg_attendance_records_prevent_closed_class ON attendance_records;
CREATE TRIGGER trg_attendance_records_prevent_closed_class
    BEFORE INSERT OR UPDATE OR DELETE ON attendance_records
    FOR EACH ROW
    EXECUTE FUNCTION fn_prevent_closed_class_mutation();

DROP TRIGGER IF EXISTS trg_task_submissions_prevent_closed_class ON task_submissions;
CREATE TRIGGER trg_task_submissions_prevent_closed_class
    BEFORE INSERT OR UPDATE OR DELETE ON task_submissions
    FOR EACH ROW
    EXECUTE FUNCTION fn_prevent_closed_class_mutation();

DROP TRIGGER IF EXISTS trg_submission_evaluations_prevent_closed_class ON submission_evaluations;
CREATE TRIGGER trg_submission_evaluations_prevent_closed_class
    BEFORE INSERT OR UPDATE OR DELETE ON submission_evaluations
    FOR EACH ROW
    EXECUTE FUNCTION fn_prevent_closed_class_mutation();

-- 4. Metadados de catálogo PostgreSQL (COMMENT ON)
COMMENT ON FUNCTION fn_prevent_closed_class_mutation() IS
    '[DB-029] Bloqueia mutações (INSERT/UPDATE/DELETE) em student_grades, attendance_records, task_submissions e submission_evaluations quando classes.status IN (''COMPLETED'', ''ARCHIVED''), mantendo SELECT liberado para histórico. Integrado ao middleware BE-029 (CLASS_PERIOD_CLOSED).';

COMMENT ON FUNCTION fn_assert_class_not_closed(UUID, TEXT, TEXT) IS
    '[DB-029] Valida se a turma está encerrada (COMPLETED ou ARCHIVED) e lança exceção SQL P0001 com identificador CLASS_PERIOD_CLOSED.';


-- >>> MIGRATION: 20261123090000_create_self_assessment_forms_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: FORMULÁRIOS DE AUTOAVALIAÇÃO (DB-031)
-- Versão: 20261123090000_create_self_assessment_forms_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `self_assessment_forms` (EPIC-07: Autoavaliação & Motor
-- de Diagnóstico Explicável — Sprint S4 / Lote 4) para estruturar os ciclos e
-- questionários de autoavaliação de competências práticas por módulo SENAI
-- (`learning_modules`) e turma (`classes`), servindo de base direta para
-- `student_self_assessments` (`DB-032`), `DB-040`, `BE-035` e `FE-041`:
-- 1. Vinculação obrigatória a módulo prático (`fk_self_assessment_forms_module`)
--    e turma (`fk_self_assessment_forms_class`), além do docente/gestor criador
--    (`fk_self_assessment_forms_creator`), todos com `ON DELETE RESTRICT`.
-- 2. Validação temporal `chk_self_assessment_forms_dates` exigindo estritamente
--    `opens_at < closes_at`, além de `chk_self_assessment_forms_title_not_blank`.
-- 3. Índice composto `idx_self_assessment_forms_class_active (class_id, is_active)`
--    (e `idx_self_assessment_forms_window`) para exibir instantaneamente os
--    formulários abertos no portal do estudante (`FE-041`).
-- 4. Trigger PL/pgSQL `trg_self_assessment_forms_validate_integrity` garantindo:
--    - o módulo pertence ao mesmo curso (`course_id`) da turma informada;
--    - `created_by` possui perfil docente/gestão (`role <> 'STUDENT'`).
-- =============================================================================

-- 1. Garantir extensão pgcrypto para geração de UUID v4 nativo
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Criar tabela de formulários de autoavaliação (`self_assessment_forms`)
CREATE TABLE IF NOT EXISTS self_assessment_forms (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    module_id UUID NOT NULL,
    class_id UUID NOT NULL,
    title VARCHAR(150) NOT NULL,
    instructions TEXT,
    opens_at TIMESTAMPTZ NOT NULL,
    closes_at TIMESTAMPTZ NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Critério de Aceitação 2: Janela temporal válida (abertura estritamente anterior ao fechamento)
    CONSTRAINT chk_self_assessment_forms_dates CHECK (opens_at < closes_at),

    -- Higiene de domínio: título descritivo mínimo de 3 caracteres úteis
    CONSTRAINT chk_self_assessment_forms_title_not_blank CHECK (length(btrim(title)) >= 3),

    -- Critério de Aceitação 1: Vínculo obrigatório com módulo prático e turma (ON DELETE RESTRICT)
    CONSTRAINT fk_self_assessment_forms_module
        FOREIGN KEY (module_id) REFERENCES learning_modules (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_self_assessment_forms_class
        FOREIGN KEY (class_id) REFERENCES classes (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    -- Rastreabilidade do docente/coordenador criador do ciclo de autoavaliação
    CONSTRAINT fk_self_assessment_forms_creator
        FOREIGN KEY (created_by) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 3. Critério de Aceitação 3: Índice em (class_id, is_active) para exibir formulários abertos no portal do aluno
CREATE INDEX IF NOT EXISTS idx_self_assessment_forms_class_active
    ON self_assessment_forms USING BTREE (class_id, is_active);

-- Índices auxiliares para janela ativa (FE-041 / BE-035), listagem por módulo e auditoria docente
CREATE INDEX IF NOT EXISTS idx_self_assessment_forms_window
    ON self_assessment_forms USING BTREE (class_id, is_active, opens_at, closes_at);

CREATE INDEX IF NOT EXISTS idx_self_assessment_forms_module
    ON self_assessment_forms USING BTREE (module_id);

CREATE INDEX IF NOT EXISTS idx_self_assessment_forms_creator
    ON self_assessment_forms USING BTREE (created_by);

-- 4. Função e Trigger PL/pgSQL para coerência curricular (módulo-curso-turma) e perfil docente do criador
CREATE OR REPLACE FUNCTION fn_self_assessment_forms_validate_integrity()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_class_course_id UUID;
    v_module_course_id UUID;
    v_creator_role user_role_enum;
BEGIN
    -- 4.1. Garantir que o módulo prático pertença ao mesmo curso técnico da turma
    IF TG_OP = 'INSERT'
       OR NEW.class_id IS DISTINCT FROM OLD.class_id
       OR NEW.module_id IS DISTINCT FROM OLD.module_id THEN
        SELECT c.course_id
          INTO v_class_course_id
          FROM classes c
         WHERE c.id = NEW.class_id;

        SELECT s.course_id
          INTO v_module_course_id
          FROM learning_modules lm
          JOIN subjects s ON s.id = lm.subject_id
         WHERE lm.id = NEW.module_id;

        IF v_class_course_id IS NOT NULL
           AND v_module_course_id IS NOT NULL
           AND v_class_course_id <> v_module_course_id THEN
            RAISE EXCEPTION
                'Integridade curricular violada: o módulo prático % pertence ao curso % e não ao curso % da turma %.',
                NEW.module_id, v_module_course_id, v_class_course_id, NEW.class_id
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_self_assessment_forms_module_course';
        END IF;
    END IF;

    -- 4.2. Impedir que estudante (role = 'STUDENT') crie formulários de autoavaliação
    IF TG_OP = 'INSERT' OR NEW.created_by IS DISTINCT FROM OLD.created_by THEN
        SELECT u.role
          INTO v_creator_role
          FROM users u
         WHERE u.id = NEW.created_by;

        IF FOUND AND v_creator_role = 'STUDENT' THEN
            RAISE EXCEPTION
                'Integridade de perfil violada: o usuário % possui role "STUDENT" e não pode criar formulários em self_assessment_forms.',
                NEW.created_by
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_self_assessment_forms_creator_role';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_self_assessment_forms_validate_integrity ON self_assessment_forms;

CREATE TRIGGER trg_self_assessment_forms_validate_integrity
    BEFORE INSERT OR UPDATE ON self_assessment_forms
    FOR EACH ROW
    EXECUTE FUNCTION fn_self_assessment_forms_validate_integrity();

-- 5. Metadados de catálogo PostgreSQL (COMMENT ON)
COMMENT ON TABLE self_assessment_forms IS
    'Ciclos e questionários de autoavaliação de competências práticas por módulo SENAI e turma (DB-031). Base para student_self_assessments (DB-032), BE-035 e FE-041.';

COMMENT ON CONSTRAINT chk_self_assessment_forms_dates ON self_assessment_forms IS
    'Regra DB-031: garante que a data/hora de abertura (opens_at) seja estritamente anterior ao encerramento (closes_at).';


-- >>> MIGRATION: 20261123100000_create_student_self_assessments_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: AUTOAVALIAÇÃO DO ALUNO (DB-032)
-- Versão: 20261123100000_create_student_self_assessments_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `student_self_assessments` (EPIC-07: Autoavaliação &
-- Motor de Diagnóstico Explicável — Sprint S4 / Lote 4) para persistir o nível
-- percebido de domínio (`perceived_level`, 1..5), o grau de confiança
-- (`confidence_score`, 1..5) e dificuldades relatadas (`difficulty_notes`)
-- declarados pelo próprio estudante para cada competência técnica do módulo,
-- desbloqueando `DB-035`, `DB-038` (`vw_self_eval_discrepancy`), `DB-040`,
-- `BE-036` e `FE-041`:
-- 1. Constraint UNIQUE composta `uq_student_self_assessments_composite` em
--    `(form_id, student_id, competency_id)` impedindo respostas duplicadas no
--    mesmo ciclo de autoavaliação.
-- 2. CHECK constraints `chk_self_assessments_perceived` e
--    `chk_self_assessments_confidence` garantindo intervalo inteiro de `1` a `5`.
-- 3. Isolamento estrito de acesso via Row-Level Security (RLS) PostgreSQL 16
--    (`pol_student_self_assessments_student_isolation`): um estudante jamais
--    pode ler ou modificar a autoavaliação de outro colega.
-- 4. Trigger PL/pgSQL `trg_student_self_assessments_validate_integrity`
--    validando perfil `STUDENT`, matrícula `ACTIVE` na turma do formulário,
--    formulário ativo na janela `[opens_at, closes_at]` e pertinência da
--    competência ao módulo em `module_competencies`.
-- =============================================================================

-- 1. Garantir extensão pgcrypto para geração de UUID v4 nativo
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Criar tabela de respostas de autoavaliação do estudante (`student_self_assessments`)
CREATE TABLE IF NOT EXISTS student_self_assessments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    form_id UUID NOT NULL,
    student_id UUID NOT NULL,
    competency_id UUID NOT NULL,
    perceived_level INTEGER NOT NULL,
    confidence_score INTEGER NOT NULL,
    difficulty_notes TEXT,
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Critério de Aceitação 1: Unicidade por formulário, estudante e competência
    CONSTRAINT uq_student_self_assessments_composite UNIQUE (form_id, student_id, competency_id),

    -- Critério de Aceitação 2: Escala inteira de 1 a 5 para nível percebido e confiança
    CONSTRAINT chk_self_assessments_perceived CHECK (perceived_level BETWEEN 1 AND 5),
    CONSTRAINT chk_self_assessments_confidence CHECK (confidence_score BETWEEN 1 AND 5),

    -- Integridade referencial estrita (ON DELETE RESTRICT protege histórico diagnóstico)
    CONSTRAINT fk_student_self_assessments_form
        FOREIGN KEY (form_id) REFERENCES self_assessment_forms (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_student_self_assessments_student
        FOREIGN KEY (student_id) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_student_self_assessments_competency
        FOREIGN KEY (competency_id) REFERENCES competencies (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 3. Índices B-Tree para cruzamento em vw_self_eval_discrepancy (DB-038), submissão (BE-036) e diagnósticos (DB-035)
CREATE INDEX IF NOT EXISTS idx_student_self_assessments_student_competency
    ON student_self_assessments USING BTREE (student_id, competency_id);

CREATE INDEX IF NOT EXISTS idx_student_self_assessments_form_student
    ON student_self_assessments USING BTREE (form_id, student_id);

CREATE INDEX IF NOT EXISTS idx_student_self_assessments_competency
    ON student_self_assessments USING BTREE (competency_id);

-- 4. Critério de Aceitação 3: Row-Level Security (RLS) garantindo isolamento total entre estudantes
ALTER TABLE student_self_assessments ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS pol_student_self_assessments_student_isolation ON student_self_assessments;

CREATE POLICY pol_student_self_assessments_student_isolation
    ON student_self_assessments
    FOR ALL
    USING (
        COALESCE(NULLIF(current_setting('app.current_user_role', TRUE), ''), 'SYSTEM') <> 'STUDENT'
        OR student_id::TEXT = NULLIF(current_setting('app.current_user_id', TRUE), '')
    )
    WITH CHECK (
        COALESCE(NULLIF(current_setting('app.current_user_role', TRUE), ''), 'SYSTEM') <> 'STUDENT'
        OR student_id::TEXT = NULLIF(current_setting('app.current_user_id', TRUE), '')
    );

-- 5. Função e Trigger PL/pgSQL para validar perfil STUDENT, matrícula ativa na turma, janela aberta e competência do módulo
CREATE OR REPLACE FUNCTION fn_student_self_assessments_validate_integrity()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_student_role user_role_enum;
    v_form_module_id UUID;
    v_form_class_id UUID;
    v_form_is_active BOOLEAN;
    v_form_opens_at TIMESTAMPTZ;
    v_form_closes_at TIMESTAMPTZ;
    v_has_active_enrollment BOOLEAN;
    v_module_has_competencies BOOLEAN;
    v_competency_in_module BOOLEAN;
BEGIN
    -- 5.1. Garantir que student_id possui role = 'STUDENT'
    SELECT u.role
      INTO v_student_role
      FROM users u
     WHERE u.id = NEW.student_id;

    IF FOUND AND v_student_role <> 'STUDENT' THEN
        RAISE EXCEPTION
            'Integridade de perfil violada: o usuário % possui role "%" e apenas usuários "STUDENT" podem responder autoavaliações.',
            NEW.student_id, v_student_role
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_student_self_assessments_student_role';
    END IF;

    -- 5.2. Carregar formulário de autoavaliação
    SELECT saf.module_id, saf.class_id, saf.is_active, saf.opens_at, saf.closes_at
      INTO v_form_module_id, v_form_class_id, v_form_is_active, v_form_opens_at, v_form_closes_at
      FROM self_assessment_forms saf
     WHERE saf.id = NEW.form_id;

    IF FOUND THEN
        -- 5.3. Garantir matrícula ACTIVE do estudante na turma do formulário (DB-017)
        SELECT EXISTS (
            SELECT 1
              FROM enrollments e
             WHERE e.student_id = NEW.student_id
               AND e.class_id = v_form_class_id
               AND e.status = 'ACTIVE'
        ) INTO v_has_active_enrollment;

        IF TG_OP = 'INSERT' AND NOT v_has_active_enrollment THEN
            RAISE EXCEPTION
                'Vínculo de matrícula inválido: o estudante % não possui matrícula ACTIVE na turma % do formulário %.',
                NEW.student_id, v_form_class_id, NEW.form_id
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_student_self_assessments_active_enrollment';
        END IF;

        -- 5.4. Validar formulário ativo e dentro da janela temporal [opens_at, closes_at] no INSERT
        IF TG_OP = 'INSERT' AND (
            NOT v_form_is_active
            OR NEW.submitted_at < v_form_opens_at
            OR NEW.submitted_at > v_form_closes_at
        ) THEN
            RAISE EXCEPTION
                'Formulário fechado ou inativo: o formulário % não está aberto para submissões em %.',
                NEW.form_id, NEW.submitted_at
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_student_self_assessments_form_open';
        END IF;

        -- 5.5. Quando o módulo possuir competências cadastradas em module_competencies, exigir pertinência
        SELECT EXISTS (
            SELECT 1 FROM module_competencies mc WHERE mc.module_id = v_form_module_id
        ) INTO v_module_has_competencies;

        IF v_module_has_competencies THEN
            SELECT EXISTS (
                SELECT 1
                  FROM module_competencies mc
                 WHERE mc.module_id = v_form_module_id
                   AND mc.competency_id = NEW.competency_id
            ) INTO v_competency_in_module;

            IF NOT v_competency_in_module THEN
                RAISE EXCEPTION
                    'Integridade curricular violada: a competência % não pertence ao módulo % do formulário %.',
                    NEW.competency_id, v_form_module_id, NEW.form_id
                    USING ERRCODE = '23514',
                          CONSTRAINT = 'chk_student_self_assessments_module_competency';
            END IF;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_student_self_assessments_validate_integrity ON student_self_assessments;

CREATE TRIGGER trg_student_self_assessments_validate_integrity
    BEFORE INSERT OR UPDATE ON student_self_assessments
    FOR EACH ROW
    EXECUTE FUNCTION fn_student_self_assessments_validate_integrity();

-- 6. Metadados de catálogo PostgreSQL (COMMENT ON)
COMMENT ON TABLE student_self_assessments IS
    'Respostas de autoavaliação de domínio (1..5) e confiança (1..5) declaradas pelo estudante por competência (DB-032). Protegida por RLS contra acesso cruzado entre colegas e consumida em DB-038 / BE-036.';

COMMENT ON CONSTRAINT uq_student_self_assessments_composite ON student_self_assessments IS
    'Regra DB-032: garante no máximo uma resposta de autoavaliação por (form_id, student_id, competency_id).';

COMMENT ON POLICY pol_student_self_assessments_student_isolation ON student_self_assessments IS
    'Regra DB-032 (Isolamento de Acesso): um estudante (app.current_user_role = STUDENT) só pode consultar/gravar seus próprios registros (student_id = app.current_user_id).';


-- >>> MIGRATION: 20261126000000_create_skill_evidences_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: EVIDÊNCIAS PRÁTICAS (DB-033)
-- Versão: 20261126000000_create_skill_evidences_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `skill_evidences` (EPIC-07: Autoavaliação & Motor de
-- Diagnóstico Explicável — Sprint S4 / Lote 4) para consolidar as evidências
-- acadêmicas reais (avaliações de bancada/rubricas ou avaliações formativas)
-- verificadas pelo docente que comprovam o nível técnico do estudante em cada
-- competência, desbloqueando `DB-035`, `DB-038` (`vw_self_eval_discrepancy`),
-- `DB-040`, `BE-025`, `BE-037` e `BE-038`:
-- 1. Vínculo obrigatório à evidência de origem (`chk_skill_evidences_source`):
--    pelo menos `source_submission_id` (`task_submissions`) ou
--    `source_assessment_id` (`academic_assessments`) deve ser informado.
-- 2. Escala padronizada `verified_level NUMERIC(3,2)` entre `1.00` e `5.00`
--    (`chk_skill_evidences_level`), idêntica à escala 1..5 da autoavaliação.
-- 3. Índice composto `idx_skill_evidences_student_competency` em
--    `(student_id, competency_id)` para cruzamentos rápidos no diagnóstico.
-- 4. Trigger PL/pgSQL `trg_skill_evidences_validate_integrity` validando perfil
--    `STUDENT` em `student_id`, perfil `TEACHER` em `verified_by`, bloqueio de
--    autoverificação e coerência da submissão/avaliação com o estudante.
-- =============================================================================

-- 1. Garantir extensão pgcrypto para geração de UUID v4 nativo
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Criar tabela de evidências práticas verificadas (`skill_evidences`)
CREATE TABLE IF NOT EXISTS skill_evidences (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL,
    competency_id UUID NOT NULL,
    source_submission_id UUID,
    source_assessment_id UUID,
    verified_level NUMERIC(3,2) NOT NULL,
    verified_by UUID NOT NULL,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Critério de Aceitação 2: Nível verificado pelo docente na escala 1.00..5.00
    CONSTRAINT chk_skill_evidences_level CHECK (verified_level >= 1.00 AND verified_level <= 5.00),

    -- Critério de Aceitação 1: Origem obrigatória (submissão prática ou avaliação formativa)
    CONSTRAINT chk_skill_evidences_source CHECK (
        source_submission_id IS NOT NULL OR source_assessment_id IS NOT NULL
    ),

    -- Integridade referencial estrita (ON DELETE RESTRICT protege histórico de evidências)
    CONSTRAINT fk_skill_evidences_student
        FOREIGN KEY (student_id) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_skill_evidences_competency
        FOREIGN KEY (competency_id) REFERENCES competencies (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_skill_evidences_submission
        FOREIGN KEY (source_submission_id) REFERENCES task_submissions (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_skill_evidences_assessment
        FOREIGN KEY (source_assessment_id) REFERENCES academic_assessments (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_skill_evidences_verifier
        FOREIGN KEY (verified_by) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 3. Critério de Aceitação 3: Índice composto (student_id, competency_id) e índices de suporte
CREATE INDEX IF NOT EXISTS idx_skill_evidences_student_competency
    ON skill_evidences USING BTREE (student_id, competency_id);

CREATE INDEX IF NOT EXISTS idx_skill_evidences_student_recorded
    ON skill_evidences USING BTREE (student_id, recorded_at DESC);

CREATE INDEX IF NOT EXISTS idx_skill_evidences_source_submission
    ON skill_evidences USING BTREE (source_submission_id)
    WHERE source_submission_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_skill_evidences_source_assessment
    ON skill_evidences USING BTREE (source_assessment_id)
    WHERE source_assessment_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_skill_evidences_verified_by
    ON skill_evidences USING BTREE (verified_by);

-- 4. Função e Trigger PL/pgSQL para validar perfis (STUDENT/TEACHER) e coerência da origem da evidência
CREATE OR REPLACE FUNCTION fn_skill_evidences_validate_integrity()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_student_role user_role_enum;
    v_verifier_role user_role_enum;
    v_submission_student_id UUID;
    v_assessment_class_id UUID;
    v_enrolled_in_class BOOLEAN;
BEGIN
    -- 4.1. Impedir autoverificação (garante que autoavaliação jamais seja gravada como evidência docente)
    IF NEW.verified_by = NEW.student_id THEN
        RAISE EXCEPTION
            'Autoverificação proibida: o estudante % não pode registrar evidência docente para si mesmo.',
            NEW.student_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_skill_evidences_no_self_verification';
    END IF;

    -- 4.2. Garantir que student_id possui role = 'STUDENT'
    SELECT u.role
      INTO v_student_role
      FROM users u
     WHERE u.id = NEW.student_id;

    IF FOUND AND v_student_role <> 'STUDENT' THEN
        RAISE EXCEPTION
            'Integridade de perfil violada: o usuário % possui role "%" e apenas usuários "STUDENT" podem receber evidências em skill_evidences.',
            NEW.student_id, v_student_role
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_skill_evidences_student_role';
    END IF;

    -- 4.3. Garantir que verified_by possui role = 'TEACHER'
    SELECT u.role
      INTO v_verifier_role
      FROM users u
     WHERE u.id = NEW.verified_by;

    IF FOUND AND v_verifier_role <> 'TEACHER' THEN
        RAISE EXCEPTION
            'Integridade de perfil violada: o verificador % possui role "%" e apenas docentes ("TEACHER") podem certificar evidências práticas.',
            NEW.verified_by, v_verifier_role
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_skill_evidences_verifier_role';
    END IF;

    -- 4.4. Validar coerência da submissão prática de origem com o estudante
    IF NEW.source_submission_id IS NOT NULL THEN
        SELECT ts.student_id
          INTO v_submission_student_id
          FROM task_submissions ts
         WHERE ts.id = NEW.source_submission_id;

        IF FOUND AND v_submission_student_id <> NEW.student_id THEN
            RAISE EXCEPTION
                'Origem incompatível: a submissão % pertence ao estudante % e não pode comprovar competência do estudante %.',
                NEW.source_submission_id, v_submission_student_id, NEW.student_id
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_skill_evidences_submission_owner';
        END IF;
    END IF;

    -- 4.5. Validar vínculo do estudante na turma da avaliação formativa de origem
    IF NEW.source_assessment_id IS NOT NULL THEN
        SELECT aa.class_id
          INTO v_assessment_class_id
          FROM academic_assessments aa
         WHERE aa.id = NEW.source_assessment_id;

        IF FOUND THEN
            SELECT EXISTS (
                SELECT 1
                  FROM enrollments e
                 WHERE e.student_id = NEW.student_id
                   AND e.class_id = v_assessment_class_id
            ) INTO v_enrolled_in_class;

            IF NOT v_enrolled_in_class THEN
                RAISE EXCEPTION
                    'Origem incompatível: o estudante % não possui matrícula na turma % da avaliação %.',
                    NEW.student_id, v_assessment_class_id, NEW.source_assessment_id
                    USING ERRCODE = '23514',
                          CONSTRAINT = 'chk_skill_evidences_assessment_enrollment';
            END IF;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_skill_evidences_validate_integrity ON skill_evidences;

CREATE TRIGGER trg_skill_evidences_validate_integrity
    BEFORE INSERT OR UPDATE ON skill_evidences
    FOR EACH ROW
    EXECUTE FUNCTION fn_skill_evidences_validate_integrity();

-- 5. Metadados de catálogo PostgreSQL (COMMENT ON)
COMMENT ON TABLE skill_evidences IS
    'Evidências práticas e formativas verificadas por docentes por competência na escala 1.00..5.00 (DB-033). Contrasta com student_self_assessments em vw_self_eval_discrepancy (DB-038).';

COMMENT ON CONSTRAINT chk_skill_evidences_source ON skill_evidences IS
    'Regra DB-033: toda evidência deve referenciar ao menos uma submissão prática (source_submission_id) ou uma avaliação formativa (source_assessment_id).';

COMMENT ON CONSTRAINT chk_skill_evidences_level ON skill_evidences IS
    'Regra DB-033: nível verificado pelo docente parametrizado na escala 1.00 a 5.00, compatível com a autoavaliação discente.';


-- >>> MIGRATION: 20261126010000_create_academic_alerts_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: ALERTAS ACADÊMICOS (DB-034)
-- Versão: 20261126010000_create_academic_alerts_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `academic_alerts` (EPIC-05: Dashboard Híbrido do Professor
-- & Visão 360° — Sprint S4 / Lote 4) para armazenar alertas precoces, explicáveis
-- e pedagógicos de apoio ao docente/coordenação (nunca rótulos permanentes ao
-- estudante), desbloqueando `DB-035`, `DB-036` (`vw_student_360_performance`),
-- `DB-040`, `BE-032`, `BE-033` e `FE-032`:
-- 1. Campo `explainable_reason TEXT NOT NULL` obrigatório detalhando de forma
--    transparente os dados e a regra pedagógica disparada.
-- 2. Campo `metric_snapshot JSONB NOT NULL` (objeto JSON validado + índice GIN)
--    preservando os indicadores exatos do momento da geração do alerta.
-- 3. Índice composto `idx_academic_alerts_class_status_risk` em
--    `(class_id, status, risk_level)` para ordenação de prioridade no dashboard.
-- 4. Enums nativos `risk_level_enum`, `alert_category_enum` e `alert_status_enum`
--    (DB-005) com guardas idempotentes e trigger de integridade referencial/perfil.
-- =============================================================================

-- 1. Garantir extensão pgcrypto e enums nativos (pré-requisito DB-005)
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

DO $$ BEGIN
    CREATE TYPE risk_level_enum AS ENUM ('LOW', 'MODERATE', 'HIGH', 'CRITICAL');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
    CREATE TYPE alert_category_enum AS ENUM ('ATTENDANCE', 'GRADE_DROP', 'PENDING_TASKS', 'SELF_EVAL_GAP');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
    CREATE TYPE alert_status_enum AS ENUM ('ACTIVE', 'ACKNOWLEDGED', 'RESOLVED');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 2. Criar tabela de alertas e indicadores de risco (`academic_alerts`)
CREATE TABLE IF NOT EXISTS academic_alerts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL,
    enrollment_id UUID NOT NULL,
    class_id UUID NOT NULL,
    module_id UUID,
    risk_level risk_level_enum NOT NULL,
    alert_category alert_category_enum NOT NULL,
    explainable_reason TEXT NOT NULL,
    metric_snapshot JSONB NOT NULL,
    status alert_status_enum NOT NULL DEFAULT 'ACTIVE',
    resolved_by UUID,
    resolution_notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Critério de Aceitação 1: Razão explicável obrigatória e informativa
    CONSTRAINT chk_academic_alerts_reason_not_empty CHECK (
        CHAR_LENGTH(BTRIM(explainable_reason)) >= 10
    ),

    -- Critério de Aceitação 2: Snapshot de métricas em JSONB válido (objeto JSON)
    CONSTRAINT chk_academic_alerts_metric_snapshot_object CHECK (
        jsonb_typeof(metric_snapshot) = 'object'
    ),

    -- Integridade referencial estrita (ON DELETE RESTRICT no histórico acadêmico; SET NULL em resolved_by)
    CONSTRAINT fk_academic_alerts_student
        FOREIGN KEY (student_id) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_academic_alerts_enrollment
        FOREIGN KEY (enrollment_id) REFERENCES enrollments (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_academic_alerts_class
        FOREIGN KEY (class_id) REFERENCES classes (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_academic_alerts_module
        FOREIGN KEY (module_id) REFERENCES learning_modules (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_academic_alerts_resolver
        FOREIGN KEY (resolved_by) REFERENCES users (id)
        ON DELETE SET NULL ON UPDATE CASCADE
);

-- 3. Critério de Aceitação 3: Índice em (class_id, status, risk_level) e índices complementares
CREATE INDEX IF NOT EXISTS idx_academic_alerts_class_status_risk
    ON academic_alerts USING BTREE (class_id, status, risk_level);

CREATE INDEX IF NOT EXISTS idx_academic_alerts_student_status
    ON academic_alerts USING BTREE (student_id, status, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_academic_alerts_enrollment_status
    ON academic_alerts USING BTREE (enrollment_id, status);

CREATE INDEX IF NOT EXISTS idx_academic_alerts_module
    ON academic_alerts USING BTREE (module_id)
    WHERE module_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_academic_alerts_metric_snapshot_gin
    ON academic_alerts USING GIN (metric_snapshot);

-- 4. Função e Trigger PL/pgSQL para validar matrícula/turma/estudante e perfil do resolvedor
CREATE OR REPLACE FUNCTION fn_academic_alerts_validate_integrity()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_enr_student_id UUID;
    v_enr_class_id UUID;
    v_resolver_role user_role_enum;
BEGIN
    NEW.explainable_reason := BTRIM(NEW.explainable_reason);

    IF NEW.resolution_notes IS NOT NULL THEN
        NEW.resolution_notes := BTRIM(NEW.resolution_notes);
    END IF;

    -- 4.1. Garantir coerência entre enrollment_id, student_id e class_id
    SELECT e.student_id, e.class_id
      INTO v_enr_student_id, v_enr_class_id
      FROM enrollments e
     WHERE e.id = NEW.enrollment_id;

    IF FOUND AND (v_enr_student_id <> NEW.student_id OR v_enr_class_id <> NEW.class_id) THEN
        RAISE EXCEPTION
            'Inconsistência de matrícula no alerta: enrollment % pertence ao estudante % / turma %, divergindo de student % / turma %.',
            NEW.enrollment_id, v_enr_student_id, v_enr_class_id, NEW.student_id, NEW.class_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_academic_alerts_enrollment_coherence';
    END IF;

    -- 4.2. Garantir que resolved_by (quando informado) não seja um estudante
    IF NEW.resolved_by IS NOT NULL THEN
        SELECT u.role
          INTO v_resolver_role
          FROM users u
         WHERE u.id = NEW.resolved_by;

        IF FOUND AND v_resolver_role = 'STUDENT' THEN
            RAISE EXCEPTION
                'Permissão inválida: o usuário % possui role "STUDENT" e não pode resolver alertas acadêmicos.',
                NEW.resolved_by
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_academic_alerts_resolver_role';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_academic_alerts_validate_integrity ON academic_alerts;

CREATE TRIGGER trg_academic_alerts_validate_integrity
    BEFORE INSERT OR UPDATE ON academic_alerts
    FOR EACH ROW
    EXECUTE FUNCTION fn_academic_alerts_validate_integrity();

-- 5. Metadados de catálogo PostgreSQL (COMMENT ON)
COMMENT ON TABLE academic_alerts IS
    'Alertas precoces e explicáveis de risco acadêmico com snapshot JSONB de métricas (DB-034). Indicadores pedagógicos de apoio ao docente (BE-032 / vw_student_360_performance).';

COMMENT ON CONSTRAINT chk_academic_alerts_reason_not_empty ON academic_alerts IS
    'Regra DB-034: exige justificativa explicável transparente (explainable_reason >= 10 chars) descrevendo os dados e a regra disparada.';

COMMENT ON CONSTRAINT chk_academic_alerts_metric_snapshot_object ON academic_alerts IS
    'Regra DB-034: exige metric_snapshot em formato de objeto JSONB com os indicadores exatos do momento do disparo.';


-- >>> MIGRATION: 20261126020000_create_explainable_diagnostics_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: DIAGNÓSTICOS EXPLICÁVEIS (DB-035)
-- Versão: 20261126020000_create_explainable_diagnostics_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `explainable_diagnostics` (EPIC-07: Autoavaliação &
-- Motor de Diagnóstico Explicável — Sprint S4 / Lote 4) para persistir
-- relatórios pedagógicos comparativos entre percepção discente
-- (`self_perceived_level`) e evidência docente (`teacher_verified_level`) com
-- transparência total de critérios e limitações, desbloqueando `DB-038`,
-- `DB-040`, `BE-037`, `BE-038` e `FE-042`:
-- 1. Campos obrigatórios `explanation_text`, `limitations_note` e
--    `recommended_action` não vazios garantindo inteligência explicável.
-- 2. Cálculo e consistência automática de `discrepancy_gap =
--    ROUND(self_perceived_level - teacher_verified_level, 2)` via trigger.
-- 3. Índice composto `idx_explainable_diagnostics_class_type` em
--    `(class_id, diagnostic_type)` para filtragem no dashboard de turma.
-- 4. Enum nativo `diagnostic_type_enum` (`ALIGNED`, `OVERCONFIDENCE_RISK`,
--    `UNDERCONFIDENCE_SUPPORT`, `INSUFFICIENT_EVIDENCE` — DB-005).
-- =============================================================================

-- 1. Garantir extensão pgcrypto e enum nativo diagnostic_type_enum (pré-requisito DB-005)
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

DO $$ BEGIN
    CREATE TYPE diagnostic_type_enum AS ENUM (
        'ALIGNED',
        'OVERCONFIDENCE_RISK',
        'UNDERCONFIDENCE_SUPPORT',
        'INSUFFICIENT_EVIDENCE'
    );
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 2. Criar tabela de diagnósticos explicáveis (`explainable_diagnostics`)
CREATE TABLE IF NOT EXISTS explainable_diagnostics (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL,
    class_id UUID NOT NULL,
    module_id UUID NOT NULL,
    competency_id UUID,
    self_perceived_level NUMERIC(3,2) NOT NULL,
    teacher_verified_level NUMERIC(3,2) NOT NULL,
    discrepancy_gap NUMERIC(3,2) NOT NULL,
    diagnostic_type diagnostic_type_enum NOT NULL,
    explanation_text TEXT NOT NULL,
    limitations_note TEXT NOT NULL,
    recommended_action TEXT NOT NULL,
    generated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Validação das escalas comparativas (1.00..5.00) e amplitude do gap (-4.00..4.00)
    CONSTRAINT chk_diagnostics_self_level CHECK (self_perceived_level BETWEEN 1.00 AND 5.00),
    CONSTRAINT chk_diagnostics_teacher_level CHECK (teacher_verified_level BETWEEN 1.00 AND 5.00),
    CONSTRAINT chk_diagnostics_gap_range CHECK (discrepancy_gap BETWEEN -4.00 AND 4.00),

    -- Critério de Aceitação 1: Explicação, limitações e ação recomendada obrigatórias
    CONSTRAINT chk_diagnostics_explanation_not_empty CHECK (CHAR_LENGTH(BTRIM(explanation_text)) >= 10),
    CONSTRAINT chk_diagnostics_limitations_not_empty CHECK (CHAR_LENGTH(BTRIM(limitations_note)) >= 10),
    CONSTRAINT chk_diagnostics_action_not_empty CHECK (CHAR_LENGTH(BTRIM(recommended_action)) >= 5),

    -- Integridade referencial estrita (ON DELETE RESTRICT protege histórico diagnóstico)
    CONSTRAINT fk_diagnostics_student
        FOREIGN KEY (student_id) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_diagnostics_class
        FOREIGN KEY (class_id) REFERENCES classes (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_diagnostics_module
        FOREIGN KEY (module_id) REFERENCES learning_modules (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_diagnostics_competency
        FOREIGN KEY (competency_id) REFERENCES competencies (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 3. Critério de Aceitação 3: Índice em (class_id, diagnostic_type) e índices complementares
CREATE INDEX IF NOT EXISTS idx_explainable_diagnostics_class_type
    ON explainable_diagnostics USING BTREE (class_id, diagnostic_type);

CREATE INDEX IF NOT EXISTS idx_explainable_diagnostics_student_module
    ON explainable_diagnostics USING BTREE (student_id, module_id, generated_at DESC);

CREATE INDEX IF NOT EXISTS idx_explainable_diagnostics_competency
    ON explainable_diagnostics USING BTREE (competency_id)
    WHERE competency_id IS NOT NULL;

-- 4. Função e Trigger PL/pgSQL para calcular discrepancy_gap (Critério 2) e validar integridade
CREATE OR REPLACE FUNCTION fn_explainable_diagnostics_compute_and_validate()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_student_role user_role_enum;
    v_expected_gap NUMERIC(3,2);
BEGIN
    NEW.explanation_text := BTRIM(NEW.explanation_text);
    NEW.limitations_note := BTRIM(NEW.limitations_note);
    NEW.recommended_action := BTRIM(NEW.recommended_action);

    -- 4.1. Garantir que student_id possui role = 'STUDENT'
    SELECT u.role
      INTO v_student_role
      FROM users u
     WHERE u.id = NEW.student_id;

    IF FOUND AND v_student_role <> 'STUDENT' THEN
        RAISE EXCEPTION
            'Integridade de perfil violada: o usuário % possui role "%" e apenas estudantes ("STUDENT") podem receber diagnósticos.',
            NEW.student_id, v_student_role
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_diagnostics_student_role';
    END IF;

    -- 4.2. Critério 2: Calcular automaticamente discrepancy_gap = self_perceived_level - teacher_verified_level
    v_expected_gap := ROUND(NEW.self_perceived_level - NEW.teacher_verified_level, 2);
    NEW.discrepancy_gap := v_expected_gap;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_explainable_diagnostics_compute_and_validate ON explainable_diagnostics;

CREATE TRIGGER trg_explainable_diagnostics_compute_and_validate
    BEFORE INSERT OR UPDATE ON explainable_diagnostics
    FOR EACH ROW
    EXECUTE FUNCTION fn_explainable_diagnostics_compute_and_validate();

-- 5. Metadados de catálogo PostgreSQL (COMMENT ON)
COMMENT ON TABLE explainable_diagnostics IS
    'Diagnósticos pedagógicos explicáveis comparando autoavaliação discente e evidência docente, com registro explícito de critérios, limitações e ação recomendada (DB-035).';

COMMENT ON CONSTRAINT chk_diagnostics_limitations_not_empty ON explainable_diagnostics IS
    'Regra DB-035: obriga explicitar limitações da análise (ex.: quantidade de evidências e caráter não definitivo da autoavaliação).';


-- >>> MIGRATION: 20261126030000_create_vw_student_360_performance
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: VIEW DESEMPENHO 360° (DB-036)
-- Versão: 20261126030000_create_vw_student_360_performance
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Cria a View analítica consolidada `vw_student_360_performance` (EPIC-05:
-- Dashboard Híbrido do Professor & Visão 360° — Sprint S4 / Lote 4) agregando
-- por matrícula (`enrollment_id`):
-- 1. Dados do estudante (`users` + `user_profiles`) e da turma (`classes`).
-- 2. Média geral ponderada (`weighted_average_grade`) considerando a maior nota
--    entre `grade_value` e `recovery_grade` ponderada por `academic_assessments.weight`.
-- 3. Percentual atualizado de frequência (`attendance_rate_pct`).
-- 4. Contadores precisos de tarefas práticas por status (`PENDING`, `SUBMITTED`,
--    `EVALUATED`, `LATE`) sem multiplicação cartesiana via CTEs pré-agregadas.
-- 5. Quantidade de alertas ativos (`active_alerts_count`) e maior nível de
--    risco atual (`current_risk_level`), otimizado para < 30ms em turmas de até
--    50 alunos (validável via EXPLAIN ANALYZE).
-- =============================================================================

CREATE OR REPLACE VIEW vw_student_360_performance AS
WITH grade_agg AS (
    SELECT
        sg.enrollment_id,
        ROUND(
            SUM(GREATEST(sg.grade_value, COALESCE(sg.recovery_grade, sg.grade_value)) * aa.weight)
            / NULLIF(SUM(aa.weight), 0),
            2
        ) AS weighted_average_grade,
        COUNT(*)::INTEGER AS graded_assessments_count
    FROM student_grades sg
    INNER JOIN academic_assessments aa ON aa.id = sg.assessment_id
    GROUP BY sg.enrollment_id
),
attendance_agg AS (
    SELECT
        ar.enrollment_id,
        COALESCE(SUM(cl.workload_hours), 0)::INTEGER AS total_lesson_hours,
        COALESCE(
            SUM(CASE WHEN ar.status IN ('ABSENT', 'LATE') THEN ar.absent_hours ELSE 0 END),
            0
        )::INTEGER AS unjustified_absent_hours,
        COALESCE(
            SUM(CASE WHEN ar.status = 'JUSTIFIED' THEN ar.absent_hours ELSE 0 END),
            0
        )::INTEGER AS justified_absent_hours
    FROM attendance_records ar
    INNER JOIN class_lessons cl ON cl.id = ar.lesson_id
    GROUP BY ar.enrollment_id
),
task_agg AS (
    SELECT
        ts.enrollment_id,
        COUNT(*)::INTEGER AS tasks_total,
        COUNT(*) FILTER (WHERE ts.status = 'PENDING')::INTEGER AS tasks_pending,
        COUNT(*) FILTER (WHERE ts.status = 'SUBMITTED')::INTEGER AS tasks_submitted,
        COUNT(*) FILTER (WHERE ts.status = 'EVALUATED')::INTEGER AS tasks_evaluated,
        COUNT(*) FILTER (WHERE ts.status = 'LATE')::INTEGER AS tasks_late,
        ROUND(AVG(ts.final_task_score) FILTER (WHERE ts.final_task_score IS NOT NULL), 2) AS avg_practical_score
    FROM task_submissions ts
    GROUP BY ts.enrollment_id
),
alert_agg AS (
    SELECT
        al.enrollment_id,
        COUNT(*) FILTER (WHERE al.status = 'ACTIVE')::INTEGER AS active_alerts_count,
        CASE MAX(
            CASE
                WHEN al.status = 'ACTIVE' THEN
                    CASE al.risk_level
                        WHEN 'CRITICAL' THEN 4
                        WHEN 'HIGH' THEN 3
                        WHEN 'MODERATE' THEN 2
                        WHEN 'LOW' THEN 1
                        ELSE 0
                    END
                ELSE 0
            END
        )
            WHEN 4 THEN 'CRITICAL'::risk_level_enum
            WHEN 3 THEN 'HIGH'::risk_level_enum
            WHEN 2 THEN 'MODERATE'::risk_level_enum
            ELSE 'LOW'::risk_level_enum
        END AS current_risk_level
    FROM academic_alerts al
    GROUP BY al.enrollment_id
)
SELECT
    e.id AS enrollment_id,
    e.student_id,
    up.full_name AS student_name,
    up.registration_number,
    u.email AS student_email,
    e.class_id,
    c.code AS class_code,
    c.period AS class_period,
    c.status AS class_status,
    e.status AS enrollment_status,
    COALESCE(ga.weighted_average_grade, e.final_grade) AS weighted_average_grade,
    COALESCE(ga.graded_assessments_count, 0) AS graded_assessments_count,
    ta.avg_practical_score,
    CASE
        WHEN COALESCE(att.total_lesson_hours, 0) > 0 THEN
            ROUND(
                ((att.total_lesson_hours - att.unjustified_absent_hours)::NUMERIC / att.total_lesson_hours::NUMERIC) * 100.00,
                2
            )
        ELSE COALESCE(e.attendance_rate, 100.00)
    END AS attendance_rate_pct,
    COALESCE(att.total_lesson_hours, 0) AS total_lesson_hours,
    COALESCE(att.unjustified_absent_hours, 0) AS unjustified_absent_hours,
    COALESCE(att.justified_absent_hours, 0) AS justified_absent_hours,
    COALESCE(ta.tasks_total, 0) AS tasks_total,
    COALESCE(ta.tasks_pending, 0) AS tasks_pending,
    COALESCE(ta.tasks_submitted, 0) AS tasks_submitted,
    COALESCE(ta.tasks_evaluated, 0) AS tasks_evaluated,
    COALESCE(ta.tasks_late, 0) AS tasks_late,
    (COALESCE(ta.tasks_submitted, 0) + COALESCE(ta.tasks_evaluated, 0)) AS tasks_completed,
    COALESCE(aa.active_alerts_count, 0) AS active_alerts_count,
    COALESCE(aa.current_risk_level, 'LOW'::risk_level_enum) AS current_risk_level
FROM enrollments e
INNER JOIN users u ON u.id = e.student_id
LEFT JOIN user_profiles up ON up.user_id = u.id
INNER JOIN classes c ON c.id = e.class_id
LEFT JOIN grade_agg ga ON ga.enrollment_id = e.id
LEFT JOIN attendance_agg att ON att.enrollment_id = e.id
LEFT JOIN task_agg ta ON ta.enrollment_id = e.id
LEFT JOIN alert_agg aa ON aa.enrollment_id = e.id;

COMMENT ON VIEW vw_student_360_performance IS
    'View analítica 360° consolidada por matrícula (DB-036): média ponderada, frequência atualizada, contadores PENDING/SUBMITTED/EVALUATED/LATE, alertas ativos e nível de risco atual (< 30ms para turmas <= 50 alunos).';


-- >>> MIGRATION: 20261126040000_create_vw_module_attendance_risk
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: VIEW RISCO DE FALTAS (DB-037)
-- Versão: 20261126040000_create_vw_module_attendance_risk
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Cria a View analítica `vw_module_attendance_risk` (EPIC-05: Dashboard Híbrido
-- do Professor & Visão 360° — Sprint S4 / Lote 4) para monitoramento precoce de
-- risco de reprovação por faltas (< 75% mínimo SENAI; alerta preventivo < 78%):
-- 1. Trata divisão por zero quando nenhuma aula foi ministrada ainda no módulo
--    (retornando 100.00% de frequência e `is_attendance_critical = FALSE`).
-- 2. Separa faltas justificadas (`JUSTIFIED`) de faltas não justificadas
--    (`ABSENT`, `LATE`), preservando transparência pedagógica e legal.
-- 3. Expõe `is_attendance_critical` (`attendance_percentage < 78.00`) para o
--    motor de alertas (`BE-032`) e o indicador visual de 75% (`FE-023`).
-- =============================================================================

CREATE OR REPLACE VIEW vw_module_attendance_risk AS
WITH module_lessons AS (
    SELECT
        cl.class_id,
        cl.subject_id,
        cl.module_id,
        COUNT(cl.id)::INTEGER AS lessons_count,
        COALESCE(SUM(cl.workload_hours), 0)::INTEGER AS total_hours_taught
    FROM class_lessons cl
    WHERE cl.module_id IS NOT NULL
    GROUP BY cl.class_id, cl.subject_id, cl.module_id
),
student_module_attendance AS (
    SELECT
        ar.enrollment_id,
        ar.student_id,
        cl.class_id,
        cl.subject_id,
        cl.module_id,
        COALESCE(
            SUM(CASE WHEN ar.status IN ('ABSENT', 'LATE') THEN ar.absent_hours ELSE 0 END),
            0
        )::INTEGER AS unjustified_absent_hours,
        COALESCE(
            SUM(CASE WHEN ar.status = 'JUSTIFIED' THEN ar.absent_hours ELSE 0 END),
            0
        )::INTEGER AS justified_absent_hours,
        COALESCE(SUM(ar.absent_hours), 0)::INTEGER AS total_absent_hours
    FROM attendance_records ar
    INNER JOIN class_lessons cl ON cl.id = ar.lesson_id
    WHERE cl.module_id IS NOT NULL
    GROUP BY ar.enrollment_id, ar.student_id, cl.class_id, cl.subject_id, cl.module_id
),
base_calc AS (
    SELECT
        e.id AS enrollment_id,
        e.student_id,
        e.class_id,
        s.id AS subject_id,
        s.code AS subject_code,
        s.name AS subject_name,
        lm.id AS module_id,
        lm.title AS module_title,
        lm.order_index AS module_order_index,
        COALESCE(ml.lessons_count, 0) AS lessons_count,
        COALESCE(ml.total_hours_taught, 0) AS total_hours_taught,
        COALESCE(sma.unjustified_absent_hours, 0) AS unjustified_absent_hours,
        COALESCE(sma.justified_absent_hours, 0) AS justified_absent_hours,
        COALESCE(sma.total_absent_hours, 0) AS total_absent_hours,
        GREATEST(COALESCE(ml.total_hours_taught, 0) - COALESCE(sma.total_absent_hours, 0), 0) AS present_hours,
        CASE
            WHEN COALESCE(ml.total_hours_taught, 0) = 0 THEN 100.00::NUMERIC(5,2)
            ELSE ROUND(
                (GREATEST(ml.total_hours_taught - COALESCE(sma.unjustified_absent_hours, 0), 0)::NUMERIC
                 / ml.total_hours_taught::NUMERIC) * 100.00,
                2
            )
        END AS attendance_percentage,
        CASE
            WHEN COALESCE(ml.total_hours_taught, 0) = 0 THEN 100.00::NUMERIC(5,2)
            ELSE ROUND(
                (GREATEST(ml.total_hours_taught - COALESCE(sma.total_absent_hours, 0), 0)::NUMERIC
                 / ml.total_hours_taught::NUMERIC) * 100.00,
                2
            )
        END AS raw_attendance_percentage
    FROM enrollments e
    INNER JOIN classes c ON c.id = e.class_id
    INNER JOIN subjects s ON s.course_id = c.course_id
    INNER JOIN learning_modules lm ON lm.subject_id = s.id
    LEFT JOIN module_lessons ml
        ON ml.class_id = e.class_id
       AND ml.subject_id = s.id
       AND ml.module_id = lm.id
    LEFT JOIN student_module_attendance sma
        ON sma.enrollment_id = e.id
       AND sma.module_id = lm.id
)
SELECT
    enrollment_id,
    student_id,
    class_id,
    subject_id,
    subject_code,
    subject_name,
    module_id,
    module_title,
    module_order_index,
    lessons_count,
    total_hours_taught,
    present_hours,
    unjustified_absent_hours,
    justified_absent_hours,
    total_absent_hours,
    attendance_percentage,
    raw_attendance_percentage,
    (attendance_percentage < 78.00) AS is_attendance_critical,
    (attendance_percentage < 75.00) AS is_below_senai_minimum
FROM base_calc;

COMMENT ON VIEW vw_module_attendance_risk IS
    'View analítica de frequência e evasão por módulo (DB-037): trata divisão por zero (100.00%), separa faltas JUSTIFIED das não justificadas e sinaliza is_attendance_critical quando frequência < 78%.';


-- >>> MIGRATION: 20261126050000_create_vw_self_eval_discrepancy
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: VIEW DISCREPÂNCIA (DB-038)
-- Versão: 20261126050000_create_vw_self_eval_discrepancy
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Cria a View analítica `vw_self_eval_discrepancy` (EPIC-07: Autoavaliação &
-- Motor de Diagnóstico Explicável — Sprint S4 / Lote 4) cruzando
-- `student_self_assessments` (DB-032) com a média das evidências verificadas
-- em `skill_evidences` (DB-033) por `(student_id, competency_id)`:
-- 1. Retorna lado a lado: `perceived_level`, `avg_verified_level`,
--    `evidence_count` e `discrepancy_delta = perceived_level - avg_verified_level`.
-- 2. Classifica divergências >= 1.50 pontos para revisão pedagógica:
--    - `OVERCONFIDENCE_RISK` (delta >= 1.50: superestimação / risco técnico/segurança)
--    - `UNDERCONFIDENCE_SUPPORT` (delta <= -1.50: subestimação / insegurança)
--    - `INSUFFICIENT_EVIDENCE` (evidence_count = 0)
--    - `ALIGNED` (|delta| < 1.50 com evidência docente)
-- 3. Otimizada para os gráficos radar (`FE-038`), comparativo (`FE-042`) e
--    serviços de diagnóstico explicável (`BE-037` / `BE-038`).
-- =============================================================================

CREATE OR REPLACE VIEW vw_self_eval_discrepancy AS
WITH evidence_agg AS (
    SELECT
        se.student_id,
        se.competency_id,
        ROUND(AVG(se.verified_level), 2) AS avg_verified_level,
        COUNT(se.id)::INTEGER AS evidence_count,
        MAX(se.recorded_at) AS last_evidence_at
    FROM skill_evidences se
    GROUP BY se.student_id, se.competency_id
)
SELECT
    ssa.id AS self_assessment_id,
    ssa.form_id,
    saf.class_id,
    saf.module_id,
    lm.title AS module_title,
    ssa.student_id,
    up.full_name AS student_name,
    ssa.competency_id,
    cp.code AS competency_code,
    cp.title AS competency_title,
    cp.category AS competency_category,
    ssa.perceived_level::NUMERIC(3,2) AS perceived_level,
    ssa.confidence_score,
    ea.avg_verified_level,
    COALESCE(ea.evidence_count, 0) AS evidence_count,
    CASE
        WHEN COALESCE(ea.evidence_count, 0) = 0 THEN NULL::NUMERIC(3,2)
        ELSE ROUND(ssa.perceived_level::NUMERIC - ea.avg_verified_level, 2)
    END AS discrepancy_delta,
    CASE
        WHEN COALESCE(ea.evidence_count, 0) = 0 THEN 'INSUFFICIENT_EVIDENCE'::diagnostic_type_enum
        WHEN (ssa.perceived_level::NUMERIC - ea.avg_verified_level) >= 1.50 THEN 'OVERCONFIDENCE_RISK'::diagnostic_type_enum
        WHEN (ssa.perceived_level::NUMERIC - ea.avg_verified_level) <= -1.50 THEN 'UNDERCONFIDENCE_SUPPORT'::diagnostic_type_enum
        ELSE 'ALIGNED'::diagnostic_type_enum
    END AS diagnostic_classification,
    (
        COALESCE(ea.evidence_count, 0) = 0
        OR ABS(ssa.perceived_level::NUMERIC - ea.avg_verified_level) >= 1.50
    ) AS requires_pedagogical_review,
    ssa.difficulty_notes,
    ssa.submitted_at,
    ea.last_evidence_at
FROM student_self_assessments ssa
INNER JOIN self_assessment_forms saf ON saf.id = ssa.form_id
INNER JOIN learning_modules lm ON lm.id = saf.module_id
INNER JOIN competencies cp ON cp.id = ssa.competency_id
LEFT JOIN user_profiles up ON up.user_id = ssa.student_id
LEFT JOIN evidence_agg ea
    ON ea.student_id = ssa.student_id
   AND ea.competency_id = ssa.competency_id;

COMMENT ON VIEW vw_self_eval_discrepancy IS
    'View de discrepância Autoavaliação vs. Avaliação Docente (DB-038): cruza student_self_assessments e skill_evidences por (student_id, competency_id) classificando divergências >= 1.50 em OVERCONFIDENCE_RISK ou UNDERCONFIDENCE_SUPPORT.';


-- >>> MIGRATION: 20261126060000_create_student_milestone_history_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: LINHA DO TEMPO ACADÊMICA (DB-039)
-- Versão: 20261126060000_create_student_milestone_history_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- =============================================================================
-- Implementa a tabela `student_milestone_history` (EPIC-06: Portal de Autonomia
-- do Aluno & Pendências — Sprint S4 / Lote 4) para registrar a linha do tempo
-- cronológica de marcos positivos e evolução acadêmica do estudante ao longo
-- dos módulos práticos SENAI, desbloqueando `DB-040`, `BE-034` e `FE-039`:
-- 1. Eventos cronológicos ordenados por `achieved_at` com índice composto
--    `idx_milestone_history_student_achieved` em `(student_id, achieved_at DESC)`.
-- 2. Vinculação íntegra com `users(id)`, `enrollments(id)` e `learning_modules(id)`
--    (opcional) via `ON DELETE RESTRICT ON UPDATE CASCADE` + trigger de coerência.
-- 3. Enum nativo `milestone_type_enum` (`MODULE_COMPLETED`, `SKILL_LEVEL_UP`,
--    `PERFECT_ATTENDANCE`, `RECOVERY_ACHIEVED` — DB-005) e `metadata JSONB`.
-- =============================================================================

-- 1. Garantir extensão pgcrypto e enum nativo milestone_type_enum (pré-requisito DB-005)
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

DO $$ BEGIN
    CREATE TYPE milestone_type_enum AS ENUM (
        'MODULE_COMPLETED',
        'SKILL_LEVEL_UP',
        'PERFECT_ATTENDANCE',
        'RECOVERY_ACHIEVED'
    );
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 2. Criar tabela de histórico e linha do tempo acadêmica (`student_milestone_history`)
CREATE TABLE IF NOT EXISTS student_milestone_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL,
    enrollment_id UUID NOT NULL,
    module_id UUID,
    milestone_type milestone_type_enum NOT NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    metadata JSONB,
    achieved_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Validações de conteúdo textual e formato JSONB opcional
    CONSTRAINT chk_milestone_history_title_not_empty CHECK (
        CHAR_LENGTH(BTRIM(title)) >= 3
    ),
    CONSTRAINT chk_milestone_history_metadata_object CHECK (
        metadata IS NULL OR jsonb_typeof(metadata) = 'object'
    ),

    -- Critério de Aceitação 2: Vinculação íntegra com estudante, matrícula e módulo prático
    CONSTRAINT fk_milestone_history_student
        FOREIGN KEY (student_id) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_milestone_history_enrollment
        FOREIGN KEY (enrollment_id) REFERENCES enrollments (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT fk_milestone_history_module
        FOREIGN KEY (module_id) REFERENCES learning_modules (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 3. Critério de Aceitação 3: Índice composto (student_id, achieved_at DESC) e índices complementares
CREATE INDEX IF NOT EXISTS idx_milestone_history_student_achieved
    ON student_milestone_history USING BTREE (student_id, achieved_at DESC);

CREATE INDEX IF NOT EXISTS idx_milestone_history_enrollment_achieved
    ON student_milestone_history USING BTREE (enrollment_id, achieved_at DESC);

CREATE INDEX IF NOT EXISTS idx_milestone_history_module
    ON student_milestone_history USING BTREE (module_id)
    WHERE module_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_milestone_history_type
    ON student_milestone_history USING BTREE (milestone_type);

-- 4. Função e Trigger PL/pgSQL para validar perfil STUDENT e coerência com enrollment_id
CREATE OR REPLACE FUNCTION fn_student_milestone_history_validate_integrity()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_student_role user_role_enum;
    v_enr_student_id UUID;
BEGIN
    NEW.title := BTRIM(NEW.title);

    IF NEW.description IS NOT NULL THEN
        NEW.description := BTRIM(NEW.description);
    END IF;

    SELECT u.role
      INTO v_student_role
      FROM users u
     WHERE u.id = NEW.student_id;

    IF FOUND AND v_student_role <> 'STUDENT' THEN
        RAISE EXCEPTION
            'Integridade de perfil violada: o usuário % possui role "%" e apenas estudantes ("STUDENT") possuem linha do tempo acadêmica.',
            NEW.student_id, v_student_role
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_milestone_history_student_role';
    END IF;

    SELECT e.student_id
      INTO v_enr_student_id
      FROM enrollments e
     WHERE e.id = NEW.enrollment_id;

    IF FOUND AND v_enr_student_id <> NEW.student_id THEN
        RAISE EXCEPTION
            'Inconsistência de matrícula: enrollment % pertence ao estudante % e não ao estudante %.',
            NEW.enrollment_id, v_enr_student_id, NEW.student_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_milestone_history_enrollment_owner';
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_student_milestone_history_validate_integrity ON student_milestone_history;

CREATE TRIGGER trg_student_milestone_history_validate_integrity
    BEFORE INSERT OR UPDATE ON student_milestone_history
    FOR EACH ROW
    EXECUTE FUNCTION fn_student_milestone_history_validate_integrity();

-- 5. Metadados de catálogo PostgreSQL (COMMENT ON)
COMMENT ON TABLE student_milestone_history IS
    'Linha do tempo cronológica de marcos positivos de evolução do estudante ao longo dos módulos SENAI (DB-039). Alimenta BE-034 e FE-039.';


-- >>> MIGRATION: 20261127000000_create_class_announcements_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: TABELA class_announcements (DB-041)
-- Versão: 20261127000000_create_class_announcements_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- Dependências: DB-005 (announcement_priority_enum), DB-006 (users),
--               DB-012 (classes), DB-013 (subjects)
-- =============================================================================
-- Armazena comunicados oficiais publicados por professores e coordenadores no
-- mural de uma turma ou disciplina, com suporte a fixação (is_pinned) e
-- prioridade visual ordenada no feed.
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$ BEGIN
    CREATE TYPE announcement_priority_enum AS ENUM ('NORMAL', 'IMPORTANT', 'URGENT');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

CREATE TABLE IF NOT EXISTS class_announcements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    class_id UUID NOT NULL,
    subject_id UUID,
    author_id UUID NOT NULL,
    title VARCHAR(150) NOT NULL,
    content TEXT NOT NULL,
    priority announcement_priority_enum NOT NULL DEFAULT 'NORMAL',
    is_pinned BOOLEAN NOT NULL DEFAULT FALSE,
    published_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMPTZ,

    CONSTRAINT chk_announcements_title_not_empty
        CHECK (CHAR_LENGTH(BTRIM(title)) >= 3),
    CONSTRAINT chk_announcements_content_not_empty
        CHECK (CHAR_LENGTH(BTRIM(content)) >= 5),
    CONSTRAINT chk_announcements_expiration
        CHECK (expires_at IS NULL OR expires_at > published_at),
    CONSTRAINT fk_announcements_class
        FOREIGN KEY (class_id) REFERENCES classes (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_announcements_subject
        FOREIGN KEY (subject_id) REFERENCES subjects (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_announcements_author
        FOREIGN KEY (author_id) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- Trigger de integridade acadêmica:
-- 1) author_id deve pertencer a TEACHER, COORDINATOR ou ADMIN (bloqueia STUDENT).
-- 2) Se subject_id for informado, deve pertencer ao mesmo curso da turma (class_id).
CREATE OR REPLACE FUNCTION fn_class_announcements_validate_integrity()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_author_role user_role_enum;
    v_class_course_id UUID;
    v_subject_course_id UUID;
BEGIN
    SELECT role INTO v_author_role
    FROM users
    WHERE id = NEW.author_id;

    IF v_author_role IS NULL OR v_author_role NOT IN ('TEACHER', 'COORDINATOR', 'ADMIN') THEN
        RAISE EXCEPTION 'Somente docentes, coordenadores ou administradores podem publicar avisos oficiais na turma (author_id=%).', NEW.author_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_announcements_author_role';
    END IF;

    IF NEW.subject_id IS NOT NULL THEN
        SELECT course_id INTO v_class_course_id FROM classes WHERE id = NEW.class_id;
        SELECT course_id INTO v_subject_course_id FROM subjects WHERE id = NEW.subject_id;

        IF v_subject_course_id IS DISTINCT FROM v_class_course_id THEN
            RAISE EXCEPTION 'A disciplina (%) não pertence ao mesmo curso da turma (%).', NEW.subject_id, NEW.class_id
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_announcements_subject_course';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_class_announcements_validate_integrity ON class_announcements;
CREATE TRIGGER trg_class_announcements_validate_integrity
    BEFORE INSERT OR UPDATE ON class_announcements
    FOR EACH ROW
    EXECUTE FUNCTION fn_class_announcements_validate_integrity();

-- Índice composto exigido pelo Critério 3 de DB-041: mural ordenado por fixados e mais recentes
CREATE INDEX IF NOT EXISTS idx_class_announcements_feed
    ON class_announcements USING BTREE (class_id, is_pinned DESC, published_at DESC);

CREATE INDEX IF NOT EXISTS idx_class_announcements_priority
    ON class_announcements USING BTREE (class_id, priority, published_at DESC);

CREATE INDEX IF NOT EXISTS idx_class_announcements_author
    ON class_announcements USING BTREE (author_id);

COMMENT ON TABLE class_announcements IS
    '[DB-041] Mural oficial de avisos por turma e disciplina (SENAI/NEXA), com fixação e prioridade visual.';
COMMENT ON COLUMN class_announcements.is_pinned IS
    'Quando TRUE, mantém o comunicado fixado no topo do mural da turma.';


-- >>> MIGRATION: 20261127010000_create_help_requests_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: TABELA help_requests (DB-042)
-- Versão: 20261127010000_create_help_requests_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- Dependências: DB-005 (help_request_category_enum, help_request_status_enum),
--               DB-006 (users), DB-013 (subjects), DB-014 (learning_modules),
--               DB-017 (enrollments)
-- =============================================================================
-- Persiste solicitações confidenciais de apoio pedagógico e mentoria criadas
-- por estudantes, com sigilo estrito (is_confidential DEFAULT TRUE + RLS),
-- máquina de estados (OPEN -> IN_PROGRESS -> RESOLVED -> CLOSED) e índices de
-- atendimento por professor e aluno.
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$ BEGIN
    CREATE TYPE help_request_category_enum AS ENUM ('TECHNICAL_DOUBT', 'PRACTICAL_DIFFICULTY', 'PERSONAL_PEDAGOGICAL');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
    CREATE TYPE help_request_status_enum AS ENUM ('OPEN', 'IN_PROGRESS', 'RESOLVED', 'CLOSED');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

CREATE TABLE IF NOT EXISTS help_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL,
    enrollment_id UUID NOT NULL,
    subject_id UUID NOT NULL,
    module_id UUID,
    assigned_teacher_id UUID,
    category help_request_category_enum NOT NULL,
    subject_title VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    is_confidential BOOLEAN NOT NULL DEFAULT TRUE,
    status help_request_status_enum NOT NULL DEFAULT 'OPEN',
    resolution_summary TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    closed_at TIMESTAMPTZ,

    CONSTRAINT chk_help_requests_title_not_empty
        CHECK (CHAR_LENGTH(BTRIM(subject_title)) >= 3),
    CONSTRAINT chk_help_requests_desc_not_empty
        CHECK (CHAR_LENGTH(BTRIM(description)) >= 10),
    CONSTRAINT chk_help_requests_closed_at_consistency
        CHECK (
            (status = 'CLOSED' AND closed_at IS NOT NULL)
            OR (status <> 'CLOSED' AND closed_at IS NULL)
        ),
    CONSTRAINT fk_help_requests_student
        FOREIGN KEY (student_id) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_help_requests_enrollment
        FOREIGN KEY (enrollment_id) REFERENCES enrollments (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_help_requests_subject
        FOREIGN KEY (subject_id) REFERENCES subjects (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_help_requests_module
        FOREIGN KEY (module_id) REFERENCES learning_modules (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_help_requests_teacher
        FOREIGN KEY (assigned_teacher_id) REFERENCES users (id)
        ON DELETE SET NULL ON UPDATE CASCADE
);

-- Trigger de integridade acadêmica, sigilo e máquina de estados:
-- 1) student_id deve ter role = STUDENT e ser o titular de enrollment_id.
-- 2) assigned_teacher_id (se informado) deve ter role TEACHER, COORDINATOR ou ADMIN.
-- 3) module_id (se informado) deve pertencer à disciplina subject_id.
-- 4) Transições válidas: OPEN -> IN_PROGRESS -> RESOLVED -> CLOSED (e fechamento direto permitido).
-- 5) Atualiza updated_at automaticamente e preenche closed_at ao transicionar para CLOSED.
CREATE OR REPLACE FUNCTION fn_help_requests_validate_integrity()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_student_role user_role_enum;
    v_enrollment_student_id UUID;
    v_teacher_role user_role_enum;
    v_module_subject_id UUID;
BEGIN
    SELECT role INTO v_student_role FROM users WHERE id = NEW.student_id;
    IF v_student_role IS DISTINCT FROM 'STUDENT' THEN
        RAISE EXCEPTION 'Solicitação de ajuda deve pertencer a um usuário com role STUDENT (student_id=%).', NEW.student_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_help_requests_student_role';
    END IF;

    SELECT student_id INTO v_enrollment_student_id FROM enrollments WHERE id = NEW.enrollment_id;
    IF v_enrollment_student_id IS DISTINCT FROM NEW.student_id THEN
        RAISE EXCEPTION 'A matrícula (%) não pertence ao estudante (%).', NEW.enrollment_id, NEW.student_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_help_requests_enrollment_owner';
    END IF;

    IF NEW.assigned_teacher_id IS NOT NULL THEN
        SELECT role INTO v_teacher_role FROM users WHERE id = NEW.assigned_teacher_id;
        IF v_teacher_role IS NULL OR v_teacher_role NOT IN ('TEACHER', 'COORDINATOR', 'ADMIN') THEN
            RAISE EXCEPTION 'Responsável pelo atendimento deve ser TEACHER, COORDINATOR ou ADMIN (assigned_teacher_id=%).', NEW.assigned_teacher_id
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_help_requests_teacher_role';
        END IF;
    END IF;

    IF NEW.module_id IS NOT NULL THEN
        SELECT subject_id INTO v_module_subject_id FROM learning_modules WHERE id = NEW.module_id;
        IF v_module_subject_id IS DISTINCT FROM NEW.subject_id THEN
            RAISE EXCEPTION 'O módulo (%) não pertence à disciplina informada (%).', NEW.module_id, NEW.subject_id
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_help_requests_module_subject';
        END IF;
    END IF;

    IF TG_OP = 'UPDATE' AND NEW.status IS DISTINCT FROM OLD.status THEN
        IF OLD.status = 'CLOSED' THEN
            RAISE EXCEPTION 'Solicitação de apoio já encerrada (CLOSED) não pode regressar para estado %.', NEW.status
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_help_requests_status_transition';
        END IF;
        IF OLD.status = 'RESOLVED' AND NEW.status = 'OPEN' THEN
            RAISE EXCEPTION 'Transição inválida de RESOLVED para OPEN; utilize IN_PROGRESS ou CLOSED.'
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_help_requests_status_transition';
        END IF;
    END IF;

    IF NEW.status = 'CLOSED' AND NEW.closed_at IS NULL THEN
        NEW.closed_at := CURRENT_TIMESTAMP;
    ELSIF NEW.status <> 'CLOSED' THEN
        NEW.closed_at := NULL;
    END IF;

    NEW.updated_at := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_help_requests_validate_integrity ON help_requests;
CREATE TRIGGER trg_help_requests_validate_integrity
    BEFORE INSERT OR UPDATE ON help_requests
    FOR EACH ROW
    EXECUTE FUNCTION fn_help_requests_validate_integrity();

-- Row-Level Security (RLS) garantindo confidencialidade estrita entre estudantes
ALTER TABLE help_requests ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS pol_help_requests_confidential_isolation ON help_requests;
CREATE POLICY pol_help_requests_confidential_isolation
    ON help_requests
    USING (
        COALESCE(current_setting('app.current_user_role', TRUE), 'ADMIN') IN ('ADMIN', 'COORDINATOR', 'TEACHER')
        OR (
            COALESCE(current_setting('app.current_user_role', TRUE), '') = 'STUDENT'
            AND student_id::TEXT = current_setting('app.current_user_id', TRUE)
        )
    )
    WITH CHECK (
        COALESCE(current_setting('app.current_user_role', TRUE), 'ADMIN') IN ('ADMIN', 'COORDINATOR', 'TEACHER')
        OR (
            COALESCE(current_setting('app.current_user_role', TRUE), '') = 'STUDENT'
            AND student_id::TEXT = current_setting('app.current_user_id', TRUE)
        )
    );

-- Índices obrigatórios do Critério 3 de DB-042
CREATE INDEX IF NOT EXISTS idx_help_requests_teacher_status
    ON help_requests USING BTREE (assigned_teacher_id, status);

CREATE INDEX IF NOT EXISTS idx_help_requests_student_status
    ON help_requests USING BTREE (student_id, status);

CREATE INDEX IF NOT EXISTS idx_help_requests_enrollment_status
    ON help_requests USING BTREE (enrollment_id, status);

COMMENT ON TABLE help_requests IS
    '[DB-042] Solicitações confidenciais de apoio pedagógico e mentoria feitas por estudantes (protegidas por RLS).';
COMMENT ON COLUMN help_requests.is_confidential IS
    'Ativa por padrão (TRUE), impedindo visualização por outros estudantes da turma.';


-- >>> MIGRATION: 20261127020000_create_pedagogical_notes_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: TABELA pedagogical_notes (DB-043)
-- Versão: 20261127020000_create_pedagogical_notes_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- Dependências: DB-005 (note_visibility_scope_enum, note_category_enum),
--               DB-006 (users), DB-009 (audit_logs), DB-017 (enrollments)
-- =============================================================================
-- Armazena observações pedagógicas restritas registradas por professores e
-- coordenação com controle rigoroso de visibility_scope, RLS e rastro
-- obrigatório em audit_logs (escrita via trigger + leitura via função auditada).
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$ BEGIN
    CREATE TYPE note_visibility_scope_enum AS ENUM ('PRIVATE_AUTHOR', 'TEACHERS_AND_COORD', 'COORDINATION_ONLY');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
    CREATE TYPE note_category_enum AS ENUM ('INTERVENTION', 'MENTORING', 'BEHAVIORAL', 'ACCOMMODATION');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

CREATE TABLE IF NOT EXISTS pedagogical_notes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL,
    enrollment_id UUID NOT NULL,
    author_id UUID NOT NULL,
    visibility_scope note_visibility_scope_enum NOT NULL DEFAULT 'PRIVATE_AUTHOR',
    category note_category_enum NOT NULL,
    note_content TEXT NOT NULL,
    requires_followup BOOLEAN NOT NULL DEFAULT FALSE,
    followup_date DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_pedagogical_notes_content_not_empty
        CHECK (CHAR_LENGTH(BTRIM(note_content)) >= 5),
    CONSTRAINT chk_pedagogical_notes_followup_consistency
        CHECK (followup_date IS NULL OR requires_followup = TRUE),
    CONSTRAINT fk_pedagogical_notes_student
        FOREIGN KEY (student_id) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_pedagogical_notes_enrollment
        FOREIGN KEY (enrollment_id) REFERENCES enrollments (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_pedagogical_notes_author
        FOREIGN KEY (author_id) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- Trigger de integridade:
-- 1) student_id deve ter role STUDENT e ser o titular da matrícula (enrollment_id).
-- 2) author_id deve ter role TEACHER, COORDINATOR ou ADMIN (nunca STUDENT).
-- 3) Atualiza updated_at automaticamente.
CREATE OR REPLACE FUNCTION fn_pedagogical_notes_validate_integrity()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_student_role user_role_enum;
    v_enrollment_student_id UUID;
    v_author_role user_role_enum;
BEGIN
    SELECT role INTO v_student_role FROM users WHERE id = NEW.student_id;
    IF v_student_role IS DISTINCT FROM 'STUDENT' THEN
        RAISE EXCEPTION 'Observação pedagógica deve referenciar usuário STUDENT (student_id=%).', NEW.student_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_pedagogical_notes_student_role';
    END IF;

    SELECT student_id INTO v_enrollment_student_id FROM enrollments WHERE id = NEW.enrollment_id;
    IF v_enrollment_student_id IS DISTINCT FROM NEW.student_id THEN
        RAISE EXCEPTION 'A matrícula (%) não pertence ao estudante (%).', NEW.enrollment_id, NEW.student_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_pedagogical_notes_enrollment_owner';
    END IF;

    SELECT role INTO v_author_role FROM users WHERE id = NEW.author_id;
    IF v_author_role IS NULL OR v_author_role NOT IN ('TEACHER', 'COORDINATOR', 'ADMIN') THEN
        RAISE EXCEPTION 'Somente TEACHER, COORDINATOR ou ADMIN podem criar observações pedagógicas (author_id=%).', NEW.author_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_pedagogical_notes_author_role';
    END IF;

    NEW.updated_at := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_pedagogical_notes_validate_integrity ON pedagogical_notes;
CREATE TRIGGER trg_pedagogical_notes_validate_integrity
    BEFORE INSERT OR UPDATE ON pedagogical_notes
    FOR EACH ROW
    EXECUTE FUNCTION fn_pedagogical_notes_validate_integrity();

-- Trigger de auditoria obrigatória em audit_logs (Critério 3 de DB-043)
-- Registra metadados estruturais sem jamais expor note_content em texto claro nos logs.
CREATE OR REPLACE FUNCTION fn_pedagogical_notes_audit_trail()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_actor_id UUID;
    v_entity_id UUID;
    v_action VARCHAR(60);
    v_old JSONB;
    v_new JSONB;
BEGIN
    IF TG_OP = 'INSERT' THEN
        v_actor_id := NEW.author_id;
        v_entity_id := NEW.id;
        v_action := 'PEDAGOGICAL_NOTE_CREATE';
        v_old := NULL;
        v_new := jsonb_build_object(
            'student_id', NEW.student_id,
            'enrollment_id', NEW.enrollment_id,
            'visibility_scope', NEW.visibility_scope,
            'category', NEW.category,
            'requires_followup', NEW.requires_followup,
            'followup_date', NEW.followup_date
        );
    ELSIF TG_OP = 'UPDATE' THEN
        v_actor_id := COALESCE(
            NULLIF(current_setting('app.current_user_id', TRUE), '')::UUID,
            NEW.author_id
        );
        v_entity_id := NEW.id;
        v_action := 'PEDAGOGICAL_NOTE_UPDATE';
        v_old := jsonb_build_object(
            'visibility_scope', OLD.visibility_scope,
            'category', OLD.category,
            'requires_followup', OLD.requires_followup,
            'followup_date', OLD.followup_date
        );
        v_new := jsonb_build_object(
            'visibility_scope', NEW.visibility_scope,
            'category', NEW.category,
            'requires_followup', NEW.requires_followup,
            'followup_date', NEW.followup_date
        );
    ELSE
        v_actor_id := COALESCE(
            NULLIF(current_setting('app.current_user_id', TRUE), '')::UUID,
            OLD.author_id
        );
        v_entity_id := OLD.id;
        v_action := 'PEDAGOGICAL_NOTE_DELETE';
        v_old := jsonb_build_object(
            'student_id', OLD.student_id,
            'visibility_scope', OLD.visibility_scope,
            'category', OLD.category
        );
        v_new := NULL;
    END IF;

    INSERT INTO audit_logs (user_id, action, entity, entity_id, old_values, new_values)
    VALUES (v_actor_id, v_action, 'pedagogical_notes', v_entity_id::TEXT, v_old, v_new);

    RETURN COALESCE(NEW, OLD);
END;
$$;

DROP TRIGGER IF EXISTS trg_pedagogical_notes_audit_trail ON pedagogical_notes;
CREATE TRIGGER trg_pedagogical_notes_audit_trail
    AFTER INSERT OR UPDATE OR DELETE ON pedagogical_notes
    FOR EACH ROW
    EXECUTE FUNCTION fn_pedagogical_notes_audit_trail();

-- Função auditada de leitura: verifica visibility_scope e registra PEDAGOGICAL_NOTE_READ em audit_logs
CREATE OR REPLACE FUNCTION fn_read_pedagogical_note_audited(
    p_note_id UUID,
    p_reader_id UUID
)
RETURNS TABLE (
    id UUID,
    student_id UUID,
    enrollment_id UUID,
    author_id UUID,
    visibility_scope note_visibility_scope_enum,
    category note_category_enum,
    note_content TEXT,
    requires_followup BOOLEAN,
    followup_date DATE,
    created_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_reader_role user_role_enum;
    v_note pedagogical_notes%ROWTYPE;
BEGIN
    SELECT role INTO v_reader_role FROM users WHERE users.id = p_reader_id;
    SELECT * INTO v_note FROM pedagogical_notes pn WHERE pn.id = p_note_id;

    IF v_note.id IS NULL THEN
        RETURN;
    END IF;

    IF v_reader_role IS NULL OR v_reader_role = 'STUDENT' THEN
        RAISE EXCEPTION 'Acesso negado: estudantes não podem consultar pedagogical_notes.'
            USING ERRCODE = '42501';
    END IF;

    IF v_note.visibility_scope = 'PRIVATE_AUTHOR' AND v_note.author_id <> p_reader_id AND v_reader_role <> 'ADMIN' THEN
        RAISE EXCEPTION 'Acesso negado: observação restrita ao autor (PRIVATE_AUTHOR).'
            USING ERRCODE = '42501';
    END IF;

    IF v_note.visibility_scope = 'COORDINATION_ONLY' AND v_reader_role NOT IN ('COORDINATOR', 'ADMIN') THEN
        RAISE EXCEPTION 'Acesso negado: observação restrita à coordenação (COORDINATION_ONLY).'
            USING ERRCODE = '42501';
    END IF;

    INSERT INTO audit_logs (user_id, action, entity, entity_id, new_values)
    VALUES (
        p_reader_id,
        'PEDAGOGICAL_NOTE_READ',
        'pedagogical_notes',
        v_note.id::TEXT,
        jsonb_build_object(
            'reader_role', v_reader_role,
            'visibility_scope', v_note.visibility_scope,
            'student_id', v_note.student_id
        )
    );

    RETURN QUERY
    SELECT
        v_note.id,
        v_note.student_id,
        v_note.enrollment_id,
        v_note.author_id,
        v_note.visibility_scope,
        v_note.category,
        v_note.note_content,
        v_note.requires_followup,
        v_note.followup_date,
        v_note.created_at,
        v_note.updated_at;
END;
$$;

-- Row-Level Security (RLS) alinhada ao visibility_scope
ALTER TABLE pedagogical_notes ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS pol_pedagogical_notes_scope_isolation ON pedagogical_notes;
CREATE POLICY pol_pedagogical_notes_scope_isolation
    ON pedagogical_notes
    USING (
        COALESCE(current_setting('app.current_user_role', TRUE), 'ADMIN') = 'ADMIN'
        OR (
            COALESCE(current_setting('app.current_user_role', TRUE), '') = 'COORDINATOR'
            AND (
                visibility_scope IN ('TEACHERS_AND_COORD', 'COORDINATION_ONLY')
                OR author_id::TEXT = current_setting('app.current_user_id', TRUE)
            )
        )
        OR (
            COALESCE(current_setting('app.current_user_role', TRUE), '') = 'TEACHER'
            AND (
                visibility_scope = 'TEACHERS_AND_COORD'
                OR author_id::TEXT = current_setting('app.current_user_id', TRUE)
            )
        )
    )
    WITH CHECK (
        COALESCE(current_setting('app.current_user_role', TRUE), 'ADMIN') IN ('ADMIN', 'COORDINATOR', 'TEACHER')
    );

CREATE INDEX IF NOT EXISTS idx_pedagogical_notes_student_created
    ON pedagogical_notes USING BTREE (student_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_pedagogical_notes_enrollment_scope
    ON pedagogical_notes USING BTREE (enrollment_id, visibility_scope);

CREATE INDEX IF NOT EXISTS idx_pedagogical_notes_author_followup
    ON pedagogical_notes USING BTREE (author_id, requires_followup, followup_date);

COMMENT ON TABLE pedagogical_notes IS
    '[DB-043] Observações pedagógicas restritas com visibility_scope, RLS e auditoria obrigatória em audit_logs.';


-- >>> MIGRATION: 20261127030000_create_chat_messages_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: TABELA chat_messages (DB-044)
-- Versão: 20261127030000_create_chat_messages_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- Dependências: DB-006 (users), DB-042 (help_requests)
-- =============================================================================
-- Persiste mensagens contextualizadas dentro de uma solicitação confidencial
-- de apoio (help_requests), com confirmação de leitura (is_read / read_at),
-- exclusão em cascata junto ao chamado e índice cronológico crescente.
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS chat_messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    help_request_id UUID NOT NULL,
    sender_id UUID NOT NULL,
    message_body TEXT NOT NULL,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    read_at TIMESTAMPTZ,
    sent_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_chat_messages_body_not_empty
        CHECK (CHAR_LENGTH(BTRIM(message_body)) >= 1),
    CONSTRAINT chk_chat_messages_read_consistency
        CHECK (
            (is_read = FALSE AND read_at IS NULL)
            OR (is_read = TRUE AND read_at IS NOT NULL)
        ),
    CONSTRAINT chk_chat_messages_read_after_sent
        CHECK (read_at IS NULL OR read_at >= sent_at),
    CONSTRAINT fk_chat_messages_help_request
        FOREIGN KEY (help_request_id) REFERENCES help_requests (id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_chat_messages_sender
        FOREIGN KEY (sender_id) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- Trigger de integridade e sigilo dos participantes:
-- 1) Apenas o estudante titular do help_request ou docentes/coordenação/admin podem enviar mensagens.
-- 2) Preenche read_at automaticamente quando is_read = TRUE e read_at vier nulo.
CREATE OR REPLACE FUNCTION fn_chat_messages_validate_integrity()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_sender_role user_role_enum;
    v_request_student_id UUID;
BEGIN
    SELECT role INTO v_sender_role FROM users WHERE id = NEW.sender_id;
    SELECT student_id INTO v_request_student_id FROM help_requests WHERE id = NEW.help_request_id;

    IF v_sender_role = 'STUDENT' AND NEW.sender_id IS DISTINCT FROM v_request_student_id THEN
        RAISE EXCEPTION 'Acesso negado: estudante (%) não é titular da solicitação de apoio (%).', NEW.sender_id, NEW.help_request_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_chat_messages_authorized_sender';
    END IF;

    IF NEW.is_read = TRUE AND NEW.read_at IS NULL THEN
        NEW.read_at := GREATEST(CURRENT_TIMESTAMP, NEW.sent_at);
    ELSIF NEW.is_read = FALSE THEN
        NEW.read_at := NULL;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_chat_messages_validate_integrity ON chat_messages;
CREATE TRIGGER trg_chat_messages_validate_integrity
    BEFORE INSERT OR UPDATE ON chat_messages
    FOR EACH ROW
    EXECUTE FUNCTION fn_chat_messages_validate_integrity();

-- Row-Level Security (RLS) garantindo que somente o aluno titular ou docentes acessem a thread
ALTER TABLE chat_messages ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS pol_chat_messages_participants_only ON chat_messages;
CREATE POLICY pol_chat_messages_participants_only
    ON chat_messages
    USING (
        COALESCE(current_setting('app.current_user_role', TRUE), 'ADMIN') IN ('ADMIN', 'COORDINATOR', 'TEACHER')
        OR (
            COALESCE(current_setting('app.current_user_role', TRUE), '') = 'STUDENT'
            AND EXISTS (
                SELECT 1
                FROM help_requests hr
                WHERE hr.id = chat_messages.help_request_id
                  AND hr.student_id::TEXT = current_setting('app.current_user_id', TRUE)
            )
        )
    )
    WITH CHECK (
        COALESCE(current_setting('app.current_user_role', TRUE), 'ADMIN') IN ('ADMIN', 'COORDINATOR', 'TEACHER')
        OR (
            COALESCE(current_setting('app.current_user_role', TRUE), '') = 'STUDENT'
            AND sender_id::TEXT = current_setting('app.current_user_id', TRUE)
            AND EXISTS (
                SELECT 1
                FROM help_requests hr
                WHERE hr.id = chat_messages.help_request_id
                  AND hr.student_id::TEXT = current_setting('app.current_user_id', TRUE)
            )
        )
    );

-- Índice composto obrigatório do Critério 3 de DB-044: histórico cronológico crescente
CREATE INDEX IF NOT EXISTS idx_chat_messages_request_sent
    ON chat_messages USING BTREE (help_request_id, sent_at ASC);

CREATE INDEX IF NOT EXISTS idx_chat_messages_unread
    ON chat_messages USING BTREE (help_request_id, sender_id)
    WHERE is_read = FALSE;

COMMENT ON TABLE chat_messages IS
    '[DB-044] Mensagens privadas dentro de solicitações de apoio (help_requests) com confirmação de leitura e RLS.';


-- >>> MIGRATION: 20261127040000_create_gamification_badges_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: TABELA gamification_badges (DB-045)
-- Versão: 20261127040000_create_gamification_badges_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- Dependências: DB-015 (competencies)
-- =============================================================================
-- Catálogo transparente de insígnias (badges) pedagógicas e recompensas de XP
-- baseadas no domínio de competências técnicas SENAI e assiduidade, sem
-- rankings punitivos.
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS gamification_badges (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code VARCHAR(60) NOT NULL,
    title VARCHAR(120) NOT NULL,
    description TEXT NOT NULL,
    criteria_explanation TEXT NOT NULL,
    icon_name VARCHAR(80) NOT NULL,
    xp_reward INTEGER NOT NULL DEFAULT 50,
    competency_id UUID,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_gamification_badges_code UNIQUE (code),
    CONSTRAINT chk_gamification_badges_code_format
        CHECK (code ~ '^[A-Z0-9][A-Z0-9_-]{2,59}$'),
    CONSTRAINT chk_gamification_badges_title_not_empty
        CHECK (CHAR_LENGTH(BTRIM(title)) >= 3),
    CONSTRAINT chk_gamification_badges_description_not_empty
        CHECK (CHAR_LENGTH(BTRIM(description)) >= 10),
    CONSTRAINT chk_gamification_badges_criteria_not_empty
        CHECK (CHAR_LENGTH(BTRIM(criteria_explanation)) >= 15),
    CONSTRAINT chk_gamification_badges_icon_not_empty
        CHECK (CHAR_LENGTH(BTRIM(icon_name)) >= 2),
    CONSTRAINT chk_gamification_badges_xp_positive
        CHECK (xp_reward > 0 AND xp_reward <= 5000),
    CONSTRAINT fk_gamification_badges_competency
        FOREIGN KEY (competency_id) REFERENCES competencies (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_gamification_badges_active_competency
    ON gamification_badges USING BTREE (is_active, competency_id);

CREATE INDEX IF NOT EXISTS idx_gamification_badges_xp
    ON gamification_badges USING BTREE (xp_reward DESC);

COMMENT ON TABLE gamification_badges IS
    '[DB-045] Catálogo transparente de conquistas técnicas SENAI e níveis pedagógicos de XP (sem ranking punitivo).';
COMMENT ON COLUMN gamification_badges.criteria_explanation IS
    'Regra pública e explicável que detalha exatamente como o estudante conquista a insígnia.';


-- >>> MIGRATION: 20261127050000_create_student_achievements_table
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: TABELA student_achievements (DB-046)
-- Versão: 20261127050000_create_student_achievements_table
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- Dependências: DB-006 (users), DB-017 (enrollments), DB-045 (gamification_badges)
-- =============================================================================
-- Registra as insígnias técnicas desbloqueadas por cada estudante, impedindo
-- duplicação via UNIQUE (student_id, badge_id) e mantendo histórico ordenado
-- por (student_id, unlocked_at DESC).
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS student_achievements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL,
    enrollment_id UUID NOT NULL,
    badge_id UUID NOT NULL,
    unlocked_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    origin_reference VARCHAR(150) NOT NULL,

    CONSTRAINT uq_student_achievements_composite UNIQUE (student_id, badge_id),
    CONSTRAINT chk_student_achievements_origin_not_empty
        CHECK (CHAR_LENGTH(BTRIM(origin_reference)) >= 3),
    CONSTRAINT fk_student_achievements_student
        FOREIGN KEY (student_id) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_student_achievements_enrollment
        FOREIGN KEY (enrollment_id) REFERENCES enrollments (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_student_achievements_badge
        FOREIGN KEY (badge_id) REFERENCES gamification_badges (id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- Trigger de integridade acadêmica:
-- 1) student_id deve ter role = STUDENT e ser titular de enrollment_id.
-- 2) badge_id deve estar ativo (is_active = TRUE) no momento da concessão (INSERT).
CREATE OR REPLACE FUNCTION fn_student_achievements_validate_integrity()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_student_role user_role_enum;
    v_enrollment_student_id UUID;
    v_badge_active BOOLEAN;
BEGIN
    SELECT role INTO v_student_role FROM users WHERE id = NEW.student_id;
    IF v_student_role IS DISTINCT FROM 'STUDENT' THEN
        RAISE EXCEPTION 'Conquista de gamificação só pode ser concedida a usuário STUDENT (student_id=%).', NEW.student_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_student_achievements_student_role';
    END IF;

    SELECT student_id INTO v_enrollment_student_id FROM enrollments WHERE id = NEW.enrollment_id;
    IF v_enrollment_student_id IS DISTINCT FROM NEW.student_id THEN
        RAISE EXCEPTION 'A matrícula (%) não pertence ao estudante (%).', NEW.enrollment_id, NEW.student_id
            USING ERRCODE = '23514',
                  CONSTRAINT = 'chk_student_achievements_enrollment_owner';
    END IF;

    IF TG_OP = 'INSERT' THEN
        SELECT is_active INTO v_badge_active FROM gamification_badges WHERE id = NEW.badge_id;
        IF v_badge_active IS DISTINCT FROM TRUE THEN
            RAISE EXCEPTION 'Não é possível conceder conquista inativa (badge_id=%).', NEW.badge_id
                USING ERRCODE = '23514',
                      CONSTRAINT = 'chk_student_achievements_badge_active';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_student_achievements_validate_integrity ON student_achievements;
CREATE TRIGGER trg_student_achievements_validate_integrity
    BEFORE INSERT OR UPDATE ON student_achievements
    FOR EACH ROW
    EXECUTE FUNCTION fn_student_achievements_validate_integrity();

-- Índice obrigatório do Critério 3 de DB-046: conquistas mais recentes do aluno
CREATE INDEX IF NOT EXISTS idx_student_achievements_student_unlocked
    ON student_achievements USING BTREE (student_id, unlocked_at DESC);

CREATE INDEX IF NOT EXISTS idx_student_achievements_enrollment
    ON student_achievements USING BTREE (enrollment_id);

CREATE INDEX IF NOT EXISTS idx_student_achievements_badge
    ON student_achievements USING BTREE (badge_id);

COMMENT ON TABLE student_achievements IS
    '[DB-046] Registro de insígnias pedagógicas desbloqueadas por estudante com unicidade em (student_id, badge_id).';


-- >>> MIGRATION: 20261127060000_optimize_composite_and_partial_indexes
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: OTIMIZAÇÃO DE ÍNDICES (DB-047)
-- Versão: 20261127060000_optimize_composite_and_partial_indexes
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- Dependências: DB-022, DB-025, DB-028, DB-034, DB-042
-- =============================================================================
-- Adiciona índices B-Tree compostos e índices parciais estratégicos nas tabelas
-- críticas dos Lotes 1 a 5 para eliminar Sequential Scans em filtros por turma,
-- aluno, status e risco, garantindo latência < 50ms em dashboards e relatórios.
-- =============================================================================

-- 1. Matrículas (enrollments): filtros frequentes por turma e status + índice parcial de ativos
CREATE INDEX IF NOT EXISTS idx_enrollments_class_status
    ON enrollments USING BTREE (class_id, status);

CREATE INDEX IF NOT EXISTS idx_enrollments_active_class_student
    ON enrollments USING BTREE (class_id, student_id)
    WHERE status = 'ACTIVE';

-- 2. Submissões práticas (task_submissions): fila por estudante/status e pendências/atrasos
CREATE INDEX IF NOT EXISTS idx_task_submissions_student_status
    ON task_submissions USING BTREE (student_id, status);

CREATE INDEX IF NOT EXISTS idx_task_submissions_pending_late
    ON task_submissions USING BTREE (enrollment_id, task_id, status)
    WHERE status IN ('PENDING', 'LATE');

-- 3. Alertas acadêmicos (academic_alerts): dashboard de risco por turma e fila de alertas ativos
CREATE INDEX IF NOT EXISTS idx_academic_alerts_class_risk_level
    ON academic_alerts USING BTREE (class_id, risk_level);

CREATE INDEX IF NOT EXISTS idx_academic_alerts_active_priority
    ON academic_alerts USING BTREE (class_id, risk_level, created_at DESC)
    WHERE status = 'ACTIVE';

-- 4. Frequências (attendance_records): apuração por matrícula/status e índice parcial de faltas
CREATE INDEX IF NOT EXISTS idx_attendance_records_enrollment_status
    ON attendance_records USING BTREE (enrollment_id, status);

CREATE INDEX IF NOT EXISTS idx_attendance_records_absences
    ON attendance_records USING BTREE (enrollment_id, lesson_id)
    WHERE status IN ('ABSENT', 'LATE');

-- 5. Notas e avaliações (student_grades): consolidação por avaliação/matrícula e notas abaixo da média
CREATE INDEX IF NOT EXISTS idx_student_grades_assessment_score
    ON student_grades USING BTREE (assessment_id, grade_value);

CREATE INDEX IF NOT EXISTS idx_student_grades_enrollment_assessment
    ON student_grades USING BTREE (enrollment_id, assessment_id);

-- 6. Solicitações de ajuda (help_requests): índice parcial de chamados em aberto / andamento
CREATE INDEX IF NOT EXISTS idx_help_requests_open_queue
    ON help_requests USING BTREE (assigned_teacher_id, created_at DESC)
    WHERE status IN ('OPEN', 'IN_PROGRESS');

-- 7. Usuários ativos (users): acelera autenticação e listagens por perfil ignorando contas inativas
CREATE INDEX IF NOT EXISTS idx_users_active_role
    ON users USING BTREE (role, email)
    WHERE is_active = TRUE;

-- 8. Mural de avisos fixados (class_announcements) e badges ativos (gamification_badges)
CREATE INDEX IF NOT EXISTS idx_class_announcements_pinned
    ON class_announcements USING BTREE (class_id, published_at DESC)
    WHERE is_pinned = TRUE;

CREATE INDEX IF NOT EXISTS idx_gamification_badges_active_code
    ON gamification_badges USING BTREE (code)
    WHERE is_active = TRUE;

-- 9. Atualiza estatísticas do planejador de queries (PostgreSQL Query Planner)
ANALYZE users;
ANALYZE enrollments;
ANALYZE attendance_records;
ANALYZE task_submissions;
ANALYZE student_grades;
ANALYZE academic_alerts;
ANALYZE help_requests;
ANALYZE class_announcements;
ANALYZE gamification_badges;
ANALYZE student_achievements;


-- >>> MIGRATION: 20261127070000_create_lgpd_retention_and_anonymization
-- =============================================================================
-- PROJETO NEXA — MIGRATION SQL VERSIONADA: RETENÇÃO & ANONIMIZAÇÃO LGPD (DB-049)
-- Versão: 20261127070000_create_lgpd_retention_and_anonymization
-- SGBD: PostgreSQL 16 (Docker: postgres:16-alpine)
-- Dependências: DB-006 (users), DB-007 (user_profiles), DB-008 (auth_sessions),
--               DB-009 (audit_logs), DB-017 (enrollments), DB-042 (help_requests),
--               DB-043 (pedagogical_notes), DB-044 (chat_messages)
-- =============================================================================
-- Implementa a política de retenção e anonimização irreversível (LGPD — Lei nº
-- 13.709/2018, Seção 14 do Projeto NEXA):
-- 1) Remove PII em users, user_profiles, auth_sessions, help_requests,
--    chat_messages e pedagogical_notes via hash SHA-256 irreversível.
-- 2) Preserva 100% da integridade referencial de matrículas, notas, frequências,
--    evidências, diagnósticos e alertas para estatísticas históricas anônimas.
-- 3) Registra obrigatoriamente cada operação na trilha imutável audit_logs.
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 1. Função de anonimização individual sob demanda ou por expiração de retenção
CREATE OR REPLACE FUNCTION fn_anonymize_user_lgpd(
    p_user_id UUID,
    p_actor_id UUID DEFAULT NULL,
    p_reason TEXT DEFAULT 'LGPD_RETENTION_POLICY'
)
RETURNS JSONB
LANGUAGE plpgsql
AS $$
DECLARE
    v_user users%ROWTYPE;
    v_hash TEXT;
    v_anon_email VARCHAR(255);
    v_anon_password_hash VARCHAR(255);
    v_anon_full_name VARCHAR(150);
    v_anon_registration VARCHAR(50);
    v_profiles_updated INTEGER := 0;
    v_sessions_revoked INTEGER := 0;
    v_help_requests_updated INTEGER := 0;
    v_chat_messages_updated INTEGER := 0;
    v_pedagogical_notes_updated INTEGER := 0;
    v_self_assessments_sanitized INTEGER := 0;
    v_summary JSONB;
BEGIN
    SELECT * INTO v_user FROM users WHERE id = p_user_id FOR UPDATE;
    IF v_user.id IS NULL THEN
        RAISE EXCEPTION 'Usuário (%) não encontrado para anonimização LGPD.', p_user_id
            USING ERRCODE = 'P0002';
    END IF;

    -- Idempotência: se o e-mail já estiver no domínio anonimizado, retorna resumo sem reprocessar
    IF v_user.email LIKE 'anon_%@anonymized.nexa.local' THEN
        RETURN jsonb_build_object(
            'status', 'ALREADY_ANONYMIZED',
            'user_id', p_user_id,
            'anonymized_email', v_user.email
        );
    END IF;

    -- Hash criptográfico irreversível SHA-256 (sal aleatório + id + timestamp)
    v_hash := encode(
        digest(
            p_user_id::TEXT || '|' || v_user.email || '|' || gen_random_uuid()::TEXT || '|' || CURRENT_TIMESTAMP::TEXT,
            'sha256'
        ),
        'hex'
    );

    v_anon_email := 'anon_' || LEFT(v_hash, 20) || '@anonymized.nexa.local';
    -- Mantém formato >= 60 chars compatível com chk_users_password_hash_not_plaintext (DB-006)
    v_anon_password_hash := '$2b$12$LGPDANON' || LEFT(v_hash, 45);
    v_anon_full_name := 'Titular Anonimizado #' || UPPER(LEFT(v_hash, 8));
    v_anon_registration := 'ANON-' || UPPER(LEFT(v_hash, 12));

    -- 1.1 users: substitui e-mail e credencial por hashes irreversíveis e desativa conta
    UPDATE users
    SET email = v_anon_email,
        password_hash = v_anon_password_hash,
        is_active = FALSE,
        updated_at = CURRENT_TIMESTAMP
    WHERE id = p_user_id;

    -- 1.2 user_profiles: remove nome real, matrícula identificável, telefone, avatar e bio
    UPDATE user_profiles
    SET full_name = v_anon_full_name,
        registration_number = v_anon_registration,
        phone = NULL,
        avatar_url = NULL,
        bio = NULL,
        updated_at = CURRENT_TIMESTAMP
    WHERE user_id = p_user_id;
    GET DIAGNOSTICS v_profiles_updated = ROW_COUNT;

    -- 1.3 auth_sessions: revoga todas as sessões e limpa metadados identificáveis de rede
    UPDATE auth_sessions
    SET is_revoked = TRUE,
        user_agent = 'ANONYMIZED_LGPD',
        ip_address = '0.0.0.0'
    WHERE user_id = p_user_id;
    GET DIAGNOSTICS v_sessions_revoked = ROW_COUNT;

    -- 1.4 help_requests: sanitiza textos livres mantendo categoria, disciplina, módulo e status para estatística
    UPDATE help_requests
    SET subject_title = '[ANONIMIZADO LGPD]',
        description = '[CONTEÚDO CONFIDENCIAL ANONIMIZADO CONFORME LGPD]',
        resolution_summary = CASE
            WHEN resolution_summary IS NOT NULL THEN '[RESUMO ANONIMIZADO CONFORME LGPD]'
            ELSE NULL
        END,
        updated_at = CURRENT_TIMESTAMP
    WHERE student_id = p_user_id;
    GET DIAGNOSTICS v_help_requests_updated = ROW_COUNT;

    -- 1.5 chat_messages: sanitiza mensagens privadas vinculadas ao titular ou aos seus chamados
    UPDATE chat_messages
    SET message_body = '[MENSAGEM ANONIMIZADA CONFORME LGPD]'
    WHERE sender_id = p_user_id
       OR help_request_id IN (SELECT id FROM help_requests WHERE student_id = p_user_id);
    GET DIAGNOSTICS v_chat_messages_updated = ROW_COUNT;

    -- 1.6 pedagogical_notes: substitui conteúdo livre sensível preservando categoria e datas agregadas
    UPDATE pedagogical_notes
    SET note_content = '[OBSERVAÇÃO PEDAGÓGICA ANONIMIZADA CONFORME LGPD]',
        updated_at = CURRENT_TIMESTAMP
    WHERE student_id = p_user_id;
    GET DIAGNOSTICS v_pedagogical_notes_updated = ROW_COUNT;

    -- 1.7 student_self_assessments: limpa textos livres em difficulty_notes preservando níveis numéricos (1..5)
    UPDATE student_self_assessments
    SET difficulty_notes = NULL
    WHERE student_id = p_user_id
      AND difficulty_notes IS NOT NULL;
    GET DIAGNOSTICS v_self_assessments_sanitized = ROW_COUNT;

    -- Resumo estruturado sem nenhum dado pessoal (zero PII nos logs!)
    v_summary := jsonb_build_object(
        'status', 'ANONYMIZED',
        'user_id', p_user_id,
        'anonymization_hash_prefix', LEFT(v_hash, 16),
        'reason', COALESCE(NULLIF(BTRIM(p_reason), ''), 'LGPD_RETENTION_POLICY'),
        'affected_tables', jsonb_build_object(
            'users', 1,
            'user_profiles', v_profiles_updated,
            'auth_sessions', v_sessions_revoked,
            'help_requests', v_help_requests_updated,
            'chat_messages', v_chat_messages_updated,
            'pedagogical_notes', v_pedagogical_notes_updated,
            'student_self_assessments', v_self_assessments_sanitized
        ),
        'preserved_statistical_aggregates', jsonb_build_array(
            'enrollments',
            'attendance_records',
            'student_grades',
            'skill_evidences',
            'academic_alerts',
            'explainable_diagnostics',
            'student_achievements'
        ),
        'executed_at', CURRENT_TIMESTAMP
    );

    -- 1.8 Trilha de auditoria obrigatória em audit_logs (Critério 3 de DB-049)
    INSERT INTO audit_logs (user_id, action, entity, entity_id, old_values, new_values)
    VALUES (
        p_actor_id,
        'LGPD_USER_ANONYMIZATION',
        'users',
        p_user_id::TEXT,
        jsonb_build_object('role', v_user.role, 'was_active', v_user.is_active),
        v_summary
    );

    RETURN v_summary;
END;
$$;

-- 2. Política automatizada de retenção em lote (padrão legal: 5 anos após encerramento/inativação)
CREATE OR REPLACE FUNCTION fn_enforce_lgpd_retention_policy(
    p_retention_years INTEGER DEFAULT 5,
    p_actor_id UUID DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
AS $$
DECLARE
    v_cutoff TIMESTAMPTZ;
    v_candidate RECORD;
    v_processed_count INTEGER := 0;
    v_processed_ids UUID[] := ARRAY[]::UUID[];
    v_result JSONB;
BEGIN
    IF p_retention_years < 1 OR p_retention_years > 50 THEN
        RAISE EXCEPTION 'Prazo de retenção LGPD inválido (% anos). Utilize valor entre 1 e 50 anos.', p_retention_years
            USING ERRCODE = '22023';
    END IF;

    v_cutoff := CURRENT_TIMESTAMP - make_interval(years => p_retention_years);

    FOR v_candidate IN
        SELECT u.id
        FROM users u
        WHERE u.role = 'STUDENT'
          AND u.is_active = FALSE
          AND u.email NOT LIKE 'anon_%@anonymized.nexa.local'
          AND u.updated_at <= v_cutoff
          AND NOT EXISTS (
              SELECT 1
              FROM enrollments e
              WHERE e.student_id = u.id
                AND e.status = 'ACTIVE'
          )
    LOOP
        PERFORM fn_anonymize_user_lgpd(
            v_candidate.id,
            p_actor_id,
            'LGPD_AUTOMATIC_RETENTION_' || p_retention_years || 'Y'
        );
        v_processed_count := v_processed_count + 1;
        v_processed_ids := array_append(v_processed_ids, v_candidate.id);
    END LOOP;

    v_result := jsonb_build_object(
        'policy', 'LGPD_RETENTION_BATCH',
        'retention_years', p_retention_years,
        'cutoff_timestamp', v_cutoff,
        'anonymized_users_count', v_processed_count,
        'executed_at', CURRENT_TIMESTAMP
    );

    INSERT INTO audit_logs (user_id, action, entity, entity_id, new_values)
    VALUES (
        p_actor_id,
        'LGPD_RETENTION_BATCH_RUN',
        'users',
        'BATCH_' || to_char(CURRENT_TIMESTAMP, 'YYYYMMDDHH24MISS'),
        v_result
    );

    RETURN v_result;
END;
$$;

COMMENT ON FUNCTION fn_anonymize_user_lgpd(UUID, UUID, TEXT) IS
    '[DB-049] Anonimiza irreversivelmente PII do titular (users, user_profiles, auth_sessions, help_requests, chat_messages, pedagogical_notes) preservando estatísticas acadêmicas e registrando em audit_logs.';

COMMENT ON FUNCTION fn_enforce_lgpd_retention_policy(INTEGER, UUID) IS
    '[DB-049] Aplica a política de retenção LGPD em lote para ex-alunos inativos após o prazo legal configurado.';


-- >>> SEED CREDENCIAIS INSTITUCIONAIS PADRAO
-- =============================================================================
-- PROJETO NEXA — SEED IDEMPOTENTE DE CREDENCIAIS INSTITUCIONAIS PADRÃO
-- Arquivo: BancoNexa/sql/51_seed_credenciais_acesso_padrao.sql
-- =============================================================================
-- Insere ou atualiza 2 contas institucionais genéricas (1 Aluno e 1 Professor)
-- com hash Bcrypt real gerado via extensão nativa `pgcrypto` (rounds = 12),
-- 100% compatível com o back-end FastAPI (`bcrypt.checkpw`) e com o front-end:
--
--   1) Perfil ALUNO (STUDENT):
--      E-mail: aluno@nexa.edu.br
--      Senha:  Aluno@2026
--
--   2) Perfil PROFESSOR (TEACHER):
--      E-mail: professor@nexa.edu.br
--      Senha:  Professor@2026
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. Conta institucional genérica de ALUNO (STUDENT)
WITH upserted_student AS (
    INSERT INTO users (email, password_hash, role, is_active)
    VALUES (
        'aluno@nexa.edu.br',
        crypt('Aluno@2026', gen_salt('bf', 12)),
        'STUDENT',
        TRUE
    )
    ON CONFLICT (email) DO UPDATE
        SET password_hash = EXCLUDED.password_hash,
            role          = 'STUDENT',
            is_active     = TRUE,
            updated_at    = CURRENT_TIMESTAMP
    RETURNING id
)
INSERT INTO user_profiles (user_id, full_name, registration_number, bio)
SELECT
    id,
    'Aluno Institucional NEXA',
    'ALU-NEXA-001',
    'Conta institucional padrão para acesso e validação do Dashboard do Aluno.'
FROM upserted_student
ON CONFLICT (user_id) DO UPDATE
    SET full_name  = EXCLUDED.full_name,
        bio        = EXCLUDED.bio,
        updated_at = CURRENT_TIMESTAMP;

-- 2. Conta institucional genérica de PROFESSOR (TEACHER)
WITH upserted_teacher AS (
    INSERT INTO users (email, password_hash, role, is_active)
    VALUES (
        'professor@nexa.edu.br',
        crypt('Professor@2026', gen_salt('bf', 12)),
        'TEACHER',
        TRUE
    )
    ON CONFLICT (email) DO UPDATE
        SET password_hash = EXCLUDED.password_hash,
            role          = 'TEACHER',
            is_active     = TRUE,
            updated_at    = CURRENT_TIMESTAMP
    RETURNING id
)
INSERT INTO user_profiles (user_id, full_name, registration_number, bio)
SELECT
    id,
    'Professor Institucional NEXA',
    'DOC-NEXA-001',
    'Conta institucional padrão para acesso e validação do Dashboard do Professor.'
FROM upserted_teacher
ON CONFLICT (user_id) DO UPDATE
    SET full_name  = EXCLUDED.full_name,
        bio        = EXCLUDED.bio,
        updated_at = CURRENT_TIMESTAMP;


-- >>> SUPABASE SECURITY HARDENING: ENABLE RLS ON ALL PUBLIC TABLES
-- Garante que chaves públicas (anon/authenticated) do Supabase PostgREST não
-- tenham acesso direto às tabelas sensíveis, preservando o RBAC no back-end FastAPI.
DO $$
DECLARE
    tbl RECORD;
BEGIN
    FOR tbl IN
        SELECT tablename
        FROM pg_tables
        WHERE schemaname = 'public'
    LOOP
        EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY;', tbl.tablename);
        EXECUTE format('REVOKE ALL ON TABLE public.%I FROM anon, authenticated;', tbl.tablename);
    END LOOP;
END $$;
