"""Testes de integração para Exportação de Relatórios Consolidados (BE-049)."""

from collections.abc import AsyncIterator, Generator
from datetime import date
from decimal import Decimal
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
from app.models import (
    AcademicAlert,
    Base,
    Enrollment,
    PedagogicalNote,
    TeacherAssignment,
    User,
)
from app.repositories.academic_class_repository import AcademicClassRepository
from app.repositories.auth_repository import AuthRepository
from app.repositories.course_repository import CourseRepository
from app.repositories.learning_module_repository import LearningModuleRepository
from app.repositories.subject_repository import SubjectRepository
from app.schemas.enums import (
    AlertCategory,
    AlertStatus,
    ClassStatus,
    EnrollmentStatus,
    NoteCategory,
    NoteVisibilityScope,
    RiskLevel,
    Shift,
    UserRole,
)
from app.schemas.user import UserProfileCreateSchema


@pytest.fixture
def db_engine(tmp_path: Path) -> Generator[sa.Engine, None, None]:
    """Cria uma engine SQLite isolada por teste com modo WAL."""
    db_file = tmp_path / "reports_test.db"
    engine = create_engine(
        f"sqlite:///{db_file}",
        connect_args={"check_same_thread": False, "timeout": 30},
    )

    @event.listens_for(engine, "connect")
    def _configure_sqlite_pragma(dbapi_connection: Any, _connection_record: Any) -> None:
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
    """Fábrica de sessões SQLAlchemy acoplada à engine isolada."""
    return sessionmaker(
        bind=db_engine,
        autoflush=False,
        autocommit=False,
        expire_on_commit=False,
    )


@pytest.fixture
def fast_hasher() -> PasswordHasher:
    """Hasher rápido para acelerar os testes."""
    return PasswordHasher(rounds=4)


@pytest.fixture
def reports_app(
    db_session_factory: sessionmaker[Session],
    fast_hasher: PasswordHasher,
) -> FastAPI:
    """Instância FastAPI configurada com banco isolado."""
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
async def reports_client(reports_app: FastAPI) -> AsyncIterator[AsyncClient]:
    """Cliente HTTP assíncrono acoplado à aplicação FastAPI."""
    transport = ASGITransport(app=reports_app)
    async with AsyncClient(transport=transport, base_url="https://testserver") as client:
        yield client


def _create_user_and_token(
    session_factory: sessionmaker[Session],
    hasher: PasswordHasher,
    *,
    role: UserRole,
    full_name: str,
    suffix: str,
) -> tuple[User, str]:
    with session_factory() as session:
        repo = AuthRepository(session=session)
        user = repo.create_user(
            email=f"{role.value.lower()}.{suffix}@senai.br",
            password_hash=hasher.hash_password("Senai@2026!Secret"),
            role=role,
            is_active=True,
            profile_data=UserProfileCreateSchema(
                full_name=full_name,
                registration_number=f"SENAI-{role.value[:3]}-{suffix.upper()}",
                phone="(11) 98888-7777",
            ),
        )
    token = create_access_token(
        subject=user.id,
        email=user.email,
        role=user.role,
    )
    return user, token


def _seed_academic_scenario(
    session_factory: sessionmaker[Session],
    hasher: PasswordHasher,
) -> dict[str, Any]:
    """Popula turma, curso, duas disciplinas, dois módulos, matrículas, alerta e nota privada."""
    admin, admin_token = _create_user_and_token(
        session_factory,
        hasher,
        role=UserRole.ADMIN,
        full_name="Administrador Geral",
        suffix="adm1",
    )
    coord, coord_token = _create_user_and_token(
        session_factory,
        hasher,
        role=UserRole.COORDINATOR,
        full_name="Coordenadora Pedagógica",
        suffix="crd1",
    )
    teacher, teacher_token = _create_user_and_token(
        session_factory,
        hasher,
        role=UserRole.TEACHER,
        full_name="Professor Titular",
        suffix="tch1",
    )
    other_teacher, other_teacher_token = _create_user_and_token(
        session_factory,
        hasher,
        role=UserRole.TEACHER,
        full_name="Outro Professor",
        suffix="tch2",
    )
    student, student_token = _create_user_and_token(
        session_factory,
        hasher,
        role=UserRole.STUDENT,
        full_name="João Antônio da Conceição",
        suffix="stu1",
    )

    with session_factory() as session:
        course_repo = CourseRepository(session=session)
        course = course_repo.create(
            code="TEC-MEC-01",
            name="Técnico em Mecânica Industrial",
            description="Formação técnica industrial SENAI.",
            total_hours=1200,
            is_active=True,
        )

        class_repo = AcademicClassRepository(session=session)
        academic_class = class_repo.create(
            course_id=course.id,
            code="MEC-2026-1T",
            period="2026.1",
            shift=Shift.MORNING,
            start_date=date(2026, 2, 1),
            end_date=date(2026, 12, 15),
            max_students=30,
            status=ClassStatus.ACTIVE,
        )

        subject_repo = SubjectRepository(session=session)
        subject_1 = subject_repo.create(
            course_id=course.id,
            code="MEC-DES-01",
            name="Desenho Técnico Mecânico",
            workload_hours=80,
            is_active=True,
        )
        subject_2 = subject_repo.create(
            course_id=course.id,
            code="MEC-MET-01",
            name="Metrologia Dimensional",
            workload_hours=60,
            is_active=True,
        )

        module_repo = LearningModuleRepository(session=session)
        module_1 = module_repo.create(
            subject_id=subject_1.id,
            title="Projeções Ortogonais e Cortes",
            description="Fundamentos de desenho.",
            order_index=1,
            practical_hours=40,
            module_weight=Decimal("1.00"),
            passing_score=Decimal("6.00"),
        )
        module_2 = module_repo.create(
            subject_id=subject_2.id,
            title="Paquímetro e Micrômetro",
            description="Instrumentação de precisão.",
            order_index=1,
            practical_hours=30,
            module_weight=Decimal("1.00"),
            passing_score=Decimal("6.00"),
        )

        # Atribui somente subject_1 ao teacher principal
        assignment = TeacherAssignment(
            teacher_id=teacher.id,
            class_id=academic_class.id,
            subject_id=subject_1.id,
        )
        session.add(assignment)

        enrollment = Enrollment(
            student_id=student.id,
            class_id=academic_class.id,
            enrollment_date=date(2026, 2, 2),
            status=EnrollmentStatus.ACTIVE,
            final_grade=Decimal("7.85"),
            attendance_rate=Decimal("90.00"),
        )
        session.add(enrollment)
        session.flush()

        alert = AcademicAlert(
            student_id=student.id,
            enrollment_id=enrollment.id,
            class_id=academic_class.id,
            module_id=module_1.id,
            alert_category=AlertCategory.GRADE_DROP,
            risk_level=RiskLevel.MODERATE,
            explainable_reason="Queda pontual na última atividade formativa.",
            metric_snapshot={"overall_average": "7.85"},
            status=AlertStatus.ACTIVE,
        )
        session.add(alert)

        # Observação pedagógica estritamente confidencial que NUNCA pode vazar no relatório
        private_note = PedagogicalNote(
            student_id=student.id,
            enrollment_id=enrollment.id,
            author_id=coord.id,
            visibility_scope=NoteVisibilityScope.PRIVATE_AUTHOR,
            category=NoteCategory.INTERVENTION,
            note_content="SEGREDO_CONFIDENCIAL_ATENDIMENTO_FAMILIAR_PRIVADO",
            requires_followup=False,
        )
        session.add(private_note)
        session.commit()

        return {
            "admin_token": admin_token,
            "coord_token": coord_token,
            "teacher_token": teacher_token,
            "other_teacher_token": other_teacher_token,
            "student_token": student_token,
            "class_id": academic_class.id,
            "subject_1_id": subject_1.id,
            "subject_2_id": subject_2.id,
            "module_1_id": module_1.id,
            "module_2_id": module_2.id,
            "student_id": student.id,
            "private_secret": "SEGREDO_CONFIDENCIAL_ATENDIMENTO_FAMILIAR_PRIVADO",
        }


@pytest.mark.anyio
class TestPerformanceReportsRBAC:
    """Testes de controle de acesso RBAC para GET /api/v1/reports/performance."""

    async def test_unauthenticated_returns_401(
        self,
        reports_client: AsyncClient,
    ) -> None:
        response = await reports_client.get(
            f"/api/v1/reports/performance?class_id={uuid4()}&format=csv"
        )
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    async def test_student_forbidden_403(
        self,
        reports_client: AsyncClient,
        db_session_factory: sessionmaker[Session],
        fast_hasher: PasswordHasher,
    ) -> None:
        data = _seed_academic_scenario(db_session_factory, fast_hasher)
        response = await reports_client.get(
            f"/api/v1/reports/performance?class_id={data['class_id']}&format=csv",
            headers={"Authorization": f"Bearer {data['student_token']}"},
        )
        assert response.status_code == status.HTTP_403_FORBIDDEN

    async def test_unassigned_teacher_forbidden_403(
        self,
        reports_client: AsyncClient,
        db_session_factory: sessionmaker[Session],
        fast_hasher: PasswordHasher,
    ) -> None:
        data = _seed_academic_scenario(db_session_factory, fast_hasher)
        response = await reports_client.get(
            f"/api/v1/reports/performance?class_id={data['class_id']}&format=csv",
            headers={"Authorization": f"Bearer {data['other_teacher_token']}"},
        )
        assert response.status_code == status.HTTP_403_FORBIDDEN

    async def test_assigned_teacher_cannot_filter_unassigned_subject_403(
        self,
        reports_client: AsyncClient,
        db_session_factory: sessionmaker[Session],
        fast_hasher: PasswordHasher,
    ) -> None:
        data = _seed_academic_scenario(db_session_factory, fast_hasher)
        response = await reports_client.get(
            f"/api/v1/reports/performance?class_id={data['class_id']}&subject_id={data['subject_2_id']}&format=csv",
            headers={"Authorization": f"Bearer {data['teacher_token']}"},
        )
        assert response.status_code == status.HTTP_403_FORBIDDEN

    async def test_coordinator_and_admin_can_export(
        self,
        reports_client: AsyncClient,
        db_session_factory: sessionmaker[Session],
        fast_hasher: PasswordHasher,
    ) -> None:
        data = _seed_academic_scenario(db_session_factory, fast_hasher)
        for token in (data["coord_token"], data["admin_token"]):
            response = await reports_client.get(
                f"/api/v1/reports/performance?class_id={data['class_id']}&format=csv",
                headers={"Authorization": f"Bearer {token}"},
            )
            assert response.status_code == status.HTTP_200_OK


@pytest.mark.anyio
class TestPerformanceReportsExport:
    """Testes de exportação CSV (UTF-8 BOM) e JSON, filtros e privacidade."""

    async def test_export_csv_headers_bom_and_content(
        self,
        reports_client: AsyncClient,
        db_session_factory: sessionmaker[Session],
        fast_hasher: PasswordHasher,
    ) -> None:
        data = _seed_academic_scenario(db_session_factory, fast_hasher)
        response = await reports_client.get(
            f"/api/v1/reports/performance?class_id={data['class_id']}&format=csv",
            headers={"Authorization": f"Bearer {data['coord_token']}"},
        )

        assert response.status_code == status.HTTP_200_OK
        assert response.headers["content-type"] == "text/csv; charset=utf-8"
        content_disp = response.headers["content-disposition"]
        assert content_disp.startswith('attachment; filename="relatorio_desempenho_MEC-2026-1T_')
        assert content_disp.endswith('.csv"')

        raw = response.content
        assert raw.startswith(b"\xef\xbb\xbf")
        assert raw.count(b"\xef\xbb\xbf") == 1

        text = raw.decode("utf-8-sig")
        assert "MEC-2026-1T" in text
        assert "Técnico em Mecânica Industrial" in text
        assert "João Antônio da Conceição" in text
        assert "Desenho Técnico Mecânico" in text
        assert "Metrologia Dimensional" in text
        assert "7.85" in text
        assert "90.00" in text
        # Garante que observação confidencial privada não vazou no CSV
        assert data["private_secret"] not in text

    async def test_export_json_headers_filters_and_privacy(
        self,
        reports_client: AsyncClient,
        db_session_factory: sessionmaker[Session],
        fast_hasher: PasswordHasher,
    ) -> None:
        data = _seed_academic_scenario(db_session_factory, fast_hasher)
        response = await reports_client.get(
            (
                f"/api/v1/reports/performance?class_id={data['class_id']}"
                f"&subject_id={data['subject_1_id']}&module_id={data['module_1_id']}&format=json"
            ),
            headers={"Authorization": f"Bearer {data['teacher_token']}"},
        )

        assert response.status_code == status.HTTP_200_OK
        assert response.headers["content-type"] == "application/json; charset=utf-8"
        content_disp = response.headers["content-disposition"]
        assert content_disp.startswith('attachment; filename="relatorio_desempenho_MEC-2026-1T_')
        assert content_disp.endswith('.json"')

        payload = response.json()
        assert payload["class_code"] == "MEC-2026-1T"
        assert payload["filters"]["subject_id"] == str(data["subject_1_id"])
        assert payload["filters"]["module_id"] == str(data["module_1_id"])
        assert payload["filters"]["format"] == "json"
        assert payload["kpis"]["total_students"] == 1
        assert len(payload["modules_distribution"]) == 1
        assert payload["modules_distribution"][0]["module_id"] == str(data["module_1_id"])
        assert len(payload["students"]) == 1
        assert payload["students"][0]["student_full_name"] == "João Antônio da Conceição"

        # Garante que observação confidencial privada não vazou no JSON
        assert data["private_secret"] not in response.text

    async def test_not_found_entities_return_404(
        self,
        reports_client: AsyncClient,
        db_session_factory: sessionmaker[Session],
        fast_hasher: PasswordHasher,
    ) -> None:
        data = _seed_academic_scenario(db_session_factory, fast_hasher)
        headers = {"Authorization": f"Bearer {data['admin_token']}"}

        res_class = await reports_client.get(
            f"/api/v1/reports/performance?class_id={uuid4()}&format=csv",
            headers=headers,
        )
        assert res_class.status_code == status.HTTP_404_NOT_FOUND

        res_subj = await reports_client.get(
            f"/api/v1/reports/performance?class_id={data['class_id']}&subject_id={uuid4()}&format=csv",
            headers=headers,
        )
        assert res_subj.status_code == status.HTTP_404_NOT_FOUND

        res_mod = await reports_client.get(
            f"/api/v1/reports/performance?class_id={data['class_id']}&module_id={uuid4()}&format=csv",
            headers=headers,
        )
        assert res_mod.status_code == status.HTTP_404_NOT_FOUND
