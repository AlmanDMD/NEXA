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

BEGIN;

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

COMMIT;
