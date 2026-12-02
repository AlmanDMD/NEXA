"""Testes de integração para reestruturação de cadastro e autenticação por perfil (Aluno e Professor)."""

from collections.abc import AsyncIterator, Generator

from fastapi import FastAPI, status
from httpx import ASGITransport, AsyncClient
import pytest
from sqlalchemy import create_engine
from sqlalchemy.orm import Session, sessionmaker
from sqlalchemy.pool import StaticPool

from app.core import PasswordHasher, get_db, get_password_hasher
from app.main import create_app
from app.models import Base
from app.schemas import UserRole
from app.services.auth_service import (
    INSTITUTIONAL_NOT_FOUND_MESSAGE,
    INVALID_CREDENTIALS_MESSAGE,
    PROFILE_MISMATCH_MESSAGE,
)


@pytest.fixture
def db_session_factory() -> Generator[sessionmaker[Session], None, None]:
    engine = create_engine(
        "sqlite:///:memory:",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    Base.metadata.create_all(bind=engine)
    factory = sessionmaker(bind=engine, autoflush=False, autocommit=False, expire_on_commit=False)
    try:
        yield factory
    finally:
        Base.metadata.drop_all(bind=engine)
        engine.dispose()


@pytest.fixture
def fast_hasher() -> PasswordHasher:
    return PasswordHasher(rounds=4)


@pytest.fixture
def auth_app(
    db_session_factory: sessionmaker[Session],
    fast_hasher: PasswordHasher,
) -> FastAPI:
    application = create_app()

    def override_get_db() -> Generator[Session, None, None]:
        db = db_session_factory()
        try:
            yield db
        finally:
            db.close()

    application.dependency_overrides[get_db] = override_get_db
    application.dependency_overrides[get_password_hasher] = lambda: fast_hasher
    return application


@pytest.fixture
async def client(auth_app: FastAPI) -> AsyncIterator[AsyncClient]:
    transport = ASGITransport(app=auth_app)
    async with AsyncClient(transport=transport, base_url="https://testserver") as ac:
        yield ac


async def _seed_institutional_users(client: AsyncClient) -> None:
    """Cria os registros pré-existentes na base institucional (1 aluno e 1 professor)."""
    student_res = await client.post(
        "/api/v1/auth/register",
        json={
            "email": "ana.ribeiro@nexa.edu.br",
            "password": "TempPassword@1",
            "role": UserRole.STUDENT,
            "profile": {
                "full_name": "Ana Luísa Ribeiro",
                "registration_number": "ALU-2026-001",
            },
        },
    )
    assert student_res.status_code == status.HTTP_201_CREATED

    teacher_res = await client.post(
        "/api/v1/auth/register",
        json={
            "email": "mariana.costa@nexa.edu.br",
            "password": "TempPassword@1",
            "role": UserRole.TEACHER,
            "profile": {
                "full_name": "Mariana Costa",
                "registration_number": "DOC-2026-001",
            },
        },
    )
    assert teacher_res.status_code == status.HTTP_201_CREATED


@pytest.mark.asyncio
async def test_institutional_register_student_and_teacher_without_full_name(client: AsyncClient) -> None:
    """Cenários 1 e 2: Cadastro institucional como aluno e como professor sem enviar Nome Completo."""
    await _seed_institutional_users(client)

    res_student = await client.post(
        "/api/v1/auth/institutional-register",
        json={
            "email": "ana.ribeiro@nexa.edu.br",
            "password": "StudentPass@2026",
            "confirm_password": "StudentPass@2026",
            "role": "ALUNO",
        },
    )
    assert res_student.status_code == status.HTTP_200_OK
    body_student = res_student.json()
    assert body_student["role"] == "STUDENT"
    assert body_student["profile"]["full_name"] == "Ana Luísa Ribeiro"

    res_teacher = await client.post(
        "/api/v1/auth/institutional-register",
        json={
            "email": "mariana.costa@nexa.edu.br",
            "password": "TeacherPass@2026",
            "confirm_password": "TeacherPass@2026",
            "role": "PROFESSOR",
        },
    )
    assert res_teacher.status_code == status.HTTP_200_OK
    body_teacher = res_teacher.json()
    assert body_teacher["role"] == "TEACHER"
    assert body_teacher["profile"]["full_name"] == "Mariana Costa"


@pytest.mark.asyncio
async def test_institutional_register_rejects_unregistered_email(client: AsyncClient) -> None:
    """Cenário 8: Bloqueia cadastro com e-mail não vinculado à base institucional."""
    await _seed_institutional_users(client)

    res = await client.post(
        "/api/v1/auth/institutional-register",
        json={
            "email": "externo@gmail.com",
            "password": "ExternalPass@2026",
            "confirm_password": "ExternalPass@2026",
            "role": "STUDENT",
        },
    )
    assert res.status_code == status.HTTP_403_FORBIDDEN
    assert res.json()["error"] == "INSTITUTIONAL_RECORD_NOT_FOUND"
    assert res.json()["message"] == INSTITUTIONAL_NOT_FOUND_MESSAGE


@pytest.mark.asyncio
async def test_login_blocks_profile_mismatch_and_allows_matching_profile(client: AsyncClient) -> None:
    """Cenários 3, 4, 5, 6 e 7: Validação rigorosa de perfil no backend e rejeição de credenciais inválidas."""
    await _seed_institutional_users(client)

    # Aluno tentando entrar como professor -> 403 PROFILE_MISMATCH
    res_student_as_teacher = await client.post(
        "/api/v1/auth/login",
        json={
            "email": "ana.ribeiro@nexa.edu.br",
            "password": "TempPassword@1",
            "expected_role": "TEACHER",
        },
    )
    assert res_student_as_teacher.status_code == status.HTTP_403_FORBIDDEN
    assert res_student_as_teacher.json()["error"] == "PROFILE_MISMATCH"
    assert res_student_as_teacher.json()["message"] == PROFILE_MISMATCH_MESSAGE

    # Professor tentando entrar como aluno -> 403 PROFILE_MISMATCH
    res_teacher_as_student = await client.post(
        "/api/v1/auth/login",
        json={
            "email": "mariana.costa@nexa.edu.br",
            "password": "TempPassword@1",
            "expected_role": "STUDENT",
        },
    )
    assert res_teacher_as_student.status_code == status.HTTP_403_FORBIDDEN
    assert res_teacher_as_student.json()["error"] == "PROFILE_MISMATCH"
    assert res_teacher_as_student.json()["message"] == PROFILE_MISMATCH_MESSAGE

    # Aluno acessando corretamente sua conta -> 200 OK
    res_student_ok = await client.post(
        "/api/v1/auth/login",
        json={
            "email": "ana.ribeiro@nexa.edu.br",
            "password": "TempPassword@1",
            "expected_role": "STUDENT",
        },
    )
    assert res_student_ok.status_code == status.HTTP_200_OK
    assert res_student_ok.json()["user"]["role"] == "STUDENT"

    # Professor acessando corretamente sua conta -> 200 OK
    res_teacher_ok = await client.post(
        "/api/v1/auth/login",
        json={
            "email": "mariana.costa@nexa.edu.br",
            "password": "TempPassword@1",
            "expected_role": "TEACHER",
        },
    )
    assert res_teacher_ok.status_code == status.HTTP_200_OK
    assert res_teacher_ok.json()["user"]["role"] == "TEACHER"

    # Credenciais inválidas -> 401 UNAUTHORIZED
    res_invalid = await client.post(
        "/api/v1/auth/login",
        json={
            "email": "ana.ribeiro@nexa.edu.br",
            "password": "WrongPassword@999",
            "expected_role": "STUDENT",
        },
    )
    assert res_invalid.status_code == status.HTTP_401_UNAUTHORIZED
    assert res_invalid.json()["message"] == INVALID_CREDENTIALS_MESSAGE
