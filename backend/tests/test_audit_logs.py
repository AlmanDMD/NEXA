"""Testes de integração para o módulo de Auditoria — BE-048.

Cobre:
- AuditService.log_action: persistência, sanitização e campos corretos.
- AuditRepository.list_logs: paginação, filtro por entidade, filtro por período.
- GET /api/v1/admin/audit-logs: RBAC (ADMIN/COORDINATOR), paginação, filtros.
- Rejeição de TEACHER e STUDENT com 403.
- Comportamento com payload sem entidade correspondente.
"""

from collections.abc import AsyncIterator, Generator
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import Any
from uuid import UUID, uuid4

from fastapi import FastAPI, status
from httpx import ASGITransport, AsyncClient
import pytest
import sqlalchemy as sa
from sqlalchemy import create_engine, event
from sqlalchemy.orm import Session, sessionmaker

from app.core import (
    PasswordHasher,
    create_access_token,
    get_db,
    get_password_hasher,
)
from app.main import create_app
from app.models import AuditLog, Base, User
from app.repositories.audit_repository import AuditRepository
from app.schemas.audit_log import AuditLogListQueryParams
from app.schemas.enums import UserRole
from app.schemas.user import UserProfileCreateSchema
from app.services.audit_service import AuditService


# ---------------------------------------------------------------------------
# Fixtures de infraestrutura
# ---------------------------------------------------------------------------


@pytest.fixture
def db_engine(tmp_path: Path) -> Generator[sa.Engine, None, None]:
    """Engine SQLite isolada por teste."""
    db_file = tmp_path / "audit_test.db"
    engine = create_engine(
        f"sqlite:///{db_file}",
        connect_args={"check_same_thread": False, "timeout": 30},
    )

    @event.listens_for(engine, "connect")
    def _set_pragmas(dbapi_connection: Any, _record: Any) -> None:
        cursor = dbapi_connection.cursor()
        cursor.execute("PRAGMA journal_mode=WAL")
        cursor.execute("PRAGMA busy_timeout=30000")
        cursor.close()

    Base.metadata.create_all(bind=engine)
    try:
        yield engine
    finally:
        Base.metadata.drop_all(bind=engine)
        engine.dispose()


@pytest.fixture
def db_session_factory(db_engine: sa.Engine) -> sessionmaker[Session]:
    return sessionmaker(
        bind=db_engine,
        autoflush=False,
        autocommit=False,
        expire_on_commit=False,
    )


@pytest.fixture
def fast_hasher() -> PasswordHasher:
    return PasswordHasher(rounds=4)


@pytest.fixture
def audit_app(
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
async def audit_client(audit_app: FastAPI) -> AsyncIterator[AsyncClient]:
    transport = ASGITransport(app=audit_app)
    async with AsyncClient(transport=transport, base_url="https://testserver") as client:
        yield client


# ---------------------------------------------------------------------------
# Helpers de criação de dados
# ---------------------------------------------------------------------------


def _make_user(
    session_factory: sessionmaker[Session],
    hasher: PasswordHasher,
    role: UserRole,
    email: str | None = None,
) -> tuple[User, str]:
    """Cria um User com perfil e retorna (user, access_token)."""
    with session_factory() as session:
        email = email or f"user_{uuid4().hex[:8]}@test.com"
        user = User(
            email=email,
            password_hash=hasher.hash("Pass@1234"),
            role=role,
            is_active=True,
        )
        session.add(user)
        session.flush()

        from app.models.user import UserProfile
        profile = UserProfile(
            user_id=user.id,
            full_name=f"Test User {role}",
            registration_number=uuid4().hex[:10],
        )
        session.add(profile)
        session.commit()
        session.refresh(user)

        token = create_access_token(
            subject=str(user.id),
            email=user.email,
            role=user.role,
        )
        return user, token


def _create_audit_log(
    session_factory: sessionmaker[Session],
    user_id: UUID | None = None,
    action: str = "test.action",
    entity: str = "TestEntity",
    entity_id: str | None = None,
    created_at: datetime | None = None,
) -> AuditLog:
    """Insere diretamente um AuditLog no banco."""
    with session_factory() as session:
        log = AuditLog(
            user_id=user_id,
            action=action,
            entity=entity,
            entity_id=entity_id or str(uuid4()),
            old_values=None,
            new_values={"status": "ACTIVE"},
            ip_address="127.0.0.1",
        )
        if created_at is not None:
            log.created_at = created_at
        session.add(log)
        session.commit()
        session.refresh(log)
        return log


# ---------------------------------------------------------------------------
# Testes unitários de AuditService.log_action
# ---------------------------------------------------------------------------


class TestAuditServiceLogAction:
    """AuditService.log_action — integração com repositório real (SQLite)."""

    def test_persists_audit_log(self, db_session_factory: sessionmaker[Session]) -> None:
        with db_session_factory() as session:
            repo = AuditRepository(session=session)
            service = AuditService(repository=repo)
            user_id = uuid4()

            log = service.log_action(
                user_id=user_id,
                action="enrollment.status_updated",
                entity="Enrollment",
                entity_id=str(uuid4()),
                old_values={"status": "ACTIVE"},
                new_values={"status": "DROPPED"},
                ip_address="10.0.0.1",
                commit=True,
            )

        assert log.id is not None
        assert log.action == "enrollment.status_updated"
        assert log.entity == "Enrollment"
        assert log.user_id == user_id
        assert log.ip_address == "10.0.0.1"
        assert log.new_values == {"status": "DROPPED"}

    def test_sanitizes_password_in_old_values(
        self, db_session_factory: sessionmaker[Session]
    ) -> None:
        with db_session_factory() as session:
            repo = AuditRepository(session=session)
            service = AuditService(repository=repo)

            log = service.log_action(
                user_id=None,
                action="user.password_changed",
                entity="User",
                entity_id=str(uuid4()),
                old_values={"password": "plain-old-password", "email": "u@test.com"},
                new_values={"password": "plain-new-password", "email": "u@test.com"},
                commit=True,
            )

        assert log.old_values is not None
        assert log.old_values["password"] == "***REDACTED***"
        assert log.old_values["email"] == "u@test.com"
        assert log.new_values is not None
        assert log.new_values["password"] == "***REDACTED***"

    def test_allows_none_user_id(self, db_session_factory: sessionmaker[Session]) -> None:
        with db_session_factory() as session:
            repo = AuditRepository(session=session)
            service = AuditService(repository=repo)
            log = service.log_action(
                user_id=None,
                action="system.cleanup",
                entity="AuditLog",
                entity_id="batch",
                commit=True,
            )
        assert log.user_id is None


# ---------------------------------------------------------------------------
# Testes de AuditRepository.list_logs
# ---------------------------------------------------------------------------


class TestAuditRepositoryListLogs:
    """AuditRepository.list_logs — paginação e filtros."""

    def test_returns_all_logs_without_filters(
        self, db_session_factory: sessionmaker[Session]
    ) -> None:
        for i in range(5):
            _create_audit_log(db_session_factory, action=f"action.{i}", entity="Enrollment")

        with db_session_factory() as session:
            repo = AuditRepository(session=session)
            logs, total = repo.list_logs()

        assert total == 5
        assert len(logs) == 5

    def test_filters_by_entity_case_insensitive(
        self, db_session_factory: sessionmaker[Session]
    ) -> None:
        _create_audit_log(db_session_factory, entity="Enrollment")
        _create_audit_log(db_session_factory, entity="Enrollment")
        _create_audit_log(db_session_factory, entity="PedagogicalNote")

        with db_session_factory() as session:
            repo = AuditRepository(session=session)
            logs, total = repo.list_logs(entity="enrollment")

        assert total == 2
        assert all(log.entity == "Enrollment" for log in logs)

    def test_pagination_limits_results(
        self, db_session_factory: sessionmaker[Session]
    ) -> None:
        for _ in range(10):
            _create_audit_log(db_session_factory)

        with db_session_factory() as session:
            repo = AuditRepository(session=session)
            logs, total = repo.list_logs(page=1, page_size=3)

        assert total == 10
        assert len(logs) == 3

    def test_pagination_second_page(
        self, db_session_factory: sessionmaker[Session]
    ) -> None:
        for _ in range(7):
            _create_audit_log(db_session_factory)

        with db_session_factory() as session:
            repo = AuditRepository(session=session)
            logs_p1, _ = repo.list_logs(page=1, page_size=5)
            logs_p2, _ = repo.list_logs(page=2, page_size=5)

        assert len(logs_p1) == 5
        assert len(logs_p2) == 2
        ids_p1 = {str(l.id) for l in logs_p1}
        ids_p2 = {str(l.id) for l in logs_p2}
        assert ids_p1.isdisjoint(ids_p2)

    def test_filters_by_start_date(
        self, db_session_factory: sessionmaker[Session]
    ) -> None:
        old_ts = datetime(2026, 1, 1, tzinfo=timezone.utc)
        new_ts = datetime(2026, 11, 1, tzinfo=timezone.utc)
        _create_audit_log(db_session_factory, created_at=old_ts)
        _create_audit_log(db_session_factory, created_at=new_ts)

        with db_session_factory() as session:
            repo = AuditRepository(session=session)
            logs, total = repo.list_logs(
                start_date=datetime(2026, 6, 1, tzinfo=timezone.utc)
            )

        assert total == 1
        assert len(logs) == 1

    def test_filters_by_end_date(
        self, db_session_factory: sessionmaker[Session]
    ) -> None:
        old_ts = datetime(2026, 1, 15, tzinfo=timezone.utc)
        new_ts = datetime(2026, 12, 1, tzinfo=timezone.utc)
        _create_audit_log(db_session_factory, created_at=old_ts)
        _create_audit_log(db_session_factory, created_at=new_ts)

        with db_session_factory() as session:
            repo = AuditRepository(session=session)
            logs, total = repo.list_logs(
                end_date=datetime(2026, 6, 1, tzinfo=timezone.utc)
            )

        assert total == 1

    def test_empty_result_no_logs(
        self, db_session_factory: sessionmaker[Session]
    ) -> None:
        with db_session_factory() as session:
            repo = AuditRepository(session=session)
            logs, total = repo.list_logs()

        assert total == 0
        assert logs == []


# ---------------------------------------------------------------------------
# Testes de integração HTTP — GET /api/v1/admin/audit-logs
# ---------------------------------------------------------------------------


@pytest.mark.anyio
class TestAuditLogsEndpointRBAC:
    """Controle de acesso por papel (RBAC) para o endpoint de audit-logs."""

    async def test_admin_can_access_audit_logs(
        self,
        audit_client: AsyncClient,
        db_session_factory: sessionmaker[Session],
        fast_hasher: PasswordHasher,
    ) -> None:
        _, token = _make_user(db_session_factory, fast_hasher, UserRole.ADMIN)
        response = await audit_client.get(
            "/api/v1/admin/audit-logs",
            headers={"Authorization": f"Bearer {token}"},
        )
        assert response.status_code == status.HTTP_200_OK

    async def test_coordinator_can_access_audit_logs(
        self,
        audit_client: AsyncClient,
        db_session_factory: sessionmaker[Session],
        fast_hasher: PasswordHasher,
    ) -> None:
        _, token = _make_user(db_session_factory, fast_hasher, UserRole.COORDINATOR)
        response = await audit_client.get(
            "/api/v1/admin/audit-logs",
            headers={"Authorization": f"Bearer {token}"},
        )
        assert response.status_code == status.HTTP_200_OK

    async def test_teacher_cannot_access_audit_logs(
        self,
        audit_client: AsyncClient,
        db_session_factory: sessionmaker[Session],
        fast_hasher: PasswordHasher,
    ) -> None:
        _, token = _make_user(db_session_factory, fast_hasher, UserRole.TEACHER)
        response = await audit_client.get(
            "/api/v1/admin/audit-logs",
            headers={"Authorization": f"Bearer {token}"},
        )
        assert response.status_code == status.HTTP_403_FORBIDDEN

    async def test_student_cannot_access_audit_logs(
        self,
        audit_client: AsyncClient,
        db_session_factory: sessionmaker[Session],
        fast_hasher: PasswordHasher,
    ) -> None:
        _, token = _make_user(db_session_factory, fast_hasher, UserRole.STUDENT)
        response = await audit_client.get(
            "/api/v1/admin/audit-logs",
            headers={"Authorization": f"Bearer {token}"},
        )
        assert response.status_code == status.HTTP_403_FORBIDDEN

    async def test_unauthenticated_returns_401(
        self,
        audit_client: AsyncClient,
    ) -> None:
        response = await audit_client.get("/api/v1/admin/audit-logs")
        assert response.status_code == status.HTTP_401_UNAUTHORIZED


@pytest.mark.anyio
class TestAuditLogsEndpointPagination:
    """Paginação e filtragem do endpoint GET /api/v1/admin/audit-logs."""

    async def test_returns_paginated_response_structure(
        self,
        audit_client: AsyncClient,
        db_session_factory: sessionmaker[Session],
        fast_hasher: PasswordHasher,
    ) -> None:
        _, token = _make_user(db_session_factory, fast_hasher, UserRole.ADMIN)
        for _ in range(5):
            _create_audit_log(db_session_factory)

        response = await audit_client.get(
            "/api/v1/admin/audit-logs?page=1&page_size=3",
            headers={"Authorization": f"Bearer {token}"},
        )
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert "items" in data
        assert "total" in data
        assert "page" in data
        assert "page_size" in data
        assert "total_pages" in data
        assert data["page"] == 1
        assert data["page_size"] == 3
        assert len(data["items"]) <= 3

    async def test_filter_by_entity_query_param(
        self,
        audit_client: AsyncClient,
        db_session_factory: sessionmaker[Session],
        fast_hasher: PasswordHasher,
    ) -> None:
        _, token = _make_user(db_session_factory, fast_hasher, UserRole.COORDINATOR)
        _create_audit_log(db_session_factory, entity="Enrollment")
        _create_audit_log(db_session_factory, entity="Enrollment")
        _create_audit_log(db_session_factory, entity="PedagogicalNote")

        response = await audit_client.get(
            "/api/v1/admin/audit-logs?entity=Enrollment",
            headers={"Authorization": f"Bearer {token}"},
        )
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["total"] == 2
        assert all(item["entity"] == "Enrollment" for item in data["items"])

    async def test_audit_log_item_has_required_fields(
        self,
        audit_client: AsyncClient,
        db_session_factory: sessionmaker[Session],
        fast_hasher: PasswordHasher,
    ) -> None:
        _, token = _make_user(db_session_factory, fast_hasher, UserRole.ADMIN)
        _create_audit_log(
            db_session_factory,
            entity="TestEntity",
            action="test.operation",
        )

        response = await audit_client.get(
            "/api/v1/admin/audit-logs",
            headers={"Authorization": f"Bearer {token}"},
        )
        assert response.status_code == status.HTTP_200_OK
        items = response.json()["items"]
        assert len(items) >= 1
        item = items[0]
        for field in ("id", "action", "entity", "entity_id", "created_at"):
            assert field in item, f"Campo '{field}' ausente no item de resposta"

    async def test_empty_result_when_no_logs(
        self,
        audit_client: AsyncClient,
        db_session_factory: sessionmaker[Session],
        fast_hasher: PasswordHasher,
    ) -> None:
        _, token = _make_user(db_session_factory, fast_hasher, UserRole.ADMIN)
        response = await audit_client.get(
            "/api/v1/admin/audit-logs",
            headers={"Authorization": f"Bearer {token}"},
        )
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["total"] == 0
        assert data["items"] == []

    async def test_invalid_page_size_returns_400(
        self,
        audit_client: AsyncClient,
        db_session_factory: sessionmaker[Session],
        fast_hasher: PasswordHasher,
    ) -> None:
        _, token = _make_user(db_session_factory, fast_hasher, UserRole.ADMIN)
        response = await audit_client.get(
            "/api/v1/admin/audit-logs?page_size=0",
            headers={"Authorization": f"Bearer {token}"},
        )
        assert response.status_code == status.HTTP_400_BAD_REQUEST

    async def test_page_size_above_max_returns_400(
        self,
        audit_client: AsyncClient,
        db_session_factory: sessionmaker[Session],
        fast_hasher: PasswordHasher,
    ) -> None:
        _, token = _make_user(db_session_factory, fast_hasher, UserRole.ADMIN)
        response = await audit_client.get(
            "/api/v1/admin/audit-logs?page_size=101",
            headers={"Authorization": f"Bearer {token}"},
        )
        assert response.status_code == status.HTTP_400_BAD_REQUEST

    async def test_sensitive_fields_not_exposed_in_response(
        self,
        audit_client: AsyncClient,
        db_session_factory: sessionmaker[Session],
        fast_hasher: PasswordHasher,
    ) -> None:
        """Campos sensíveis mascarados na persistência não devem vazar na resposta."""
        _, token = _make_user(db_session_factory, fast_hasher, UserRole.ADMIN)

        # Insere log com payload que continha senha (já deve ter sido mascarado)
        with db_session_factory() as session:
            repo = AuditRepository(session=session)
            service = AuditService(repository=repo)
            service.log_action(
                user_id=None,
                action="user.password_changed",
                entity="User",
                entity_id=str(uuid4()),
                old_values={"password": "exposed-password"},
                new_values={"email": "user@test.com"},
                commit=True,
            )

        response = await audit_client.get(
            "/api/v1/admin/audit-logs?entity=User",
            headers={"Authorization": f"Bearer {token}"},
        )
        assert response.status_code == status.HTTP_200_OK
        items = response.json()["items"]
        assert len(items) >= 1
        old_vals = items[0].get("old_values") or {}
        assert old_vals.get("password") == "***REDACTED***"
