"""Testes unitários e de integração para o GamificationService (BE-047 / DB-039 / DB-045 / DB-046).

Cobre:
- Concessão automatizada de XP e desbloqueio de badges baseado em entregas práticas (BE-025).
- Evolução de nível (Iniciante, Praticante, Proficiente, Especialista) 100% calculada no servidor Python.
- Idempotência estrita: nunca concede a mesma badge duas vezes ao mesmo estudante.
- Registro determinístico de marcos na linha do tempo acadêmica (student_milestone_history - DB-039).
- Integração de fechamento de módulo e turma (BE-028).
"""

from collections.abc import Generator
from datetime import date, datetime, timezone
from decimal import Decimal
from pathlib import Path
from typing import Any
from uuid import uuid4

import pytest
import sqlalchemy as sa
from sqlalchemy import create_engine, event, select
from sqlalchemy.orm import Session, sessionmaker

from app.models import (
    AcademicClass,
    Base,
    Competency,
    Course,
    Enrollment,
    ExplainableDiagnostic,
    GamificationBadge,
    LearningModule,
    PracticalTask,
    SkillEvidence,
    StudentAchievement,
    StudentMilestoneHistory,
    StudentSelfAssessment,
    Subject,
    SubmissionEvaluation,
    TaskCriterion,
    TaskSubmission,
    User,
)
from app.repositories.gamification_repository import (
    DEFAULT_SENAI_BADGES_CATALOG,
    GamificationRepository,
)
from app.schemas.enums import (
    ClassStatus,
    CompetencyCategory,
    DiagnosticType,
    EnrollmentStatus,
    MilestoneType,
    Shift,
    SkillLevel,
    SubmissionStatus,
    UserRole,
)
from app.services.gamification_service import (
    GamificationService,
    compute_skill_level_from_xp,
)


@pytest.fixture
def db_session(tmp_path: Path) -> Generator[Session, None, None]:
    """Cria uma sessão SQLite isolada para testes unitários do GamificationService."""
    db_file = tmp_path / "gamification_service_unit.db"
    engine = create_engine(
        f"sqlite:///{db_file}",
        connect_args={"check_same_thread": False, "timeout": 30},
    )

    @event.listens_for(engine, "connect")
    def _configure_sqlite_pragma(
        dbapi_connection: Any,
        _connection_record: Any,
    ) -> None:
        cursor = dbapi_connection.cursor()
        cursor.execute("PRAGMA journal_mode=WAL")
        cursor.execute("PRAGMA busy_timeout=30000")
        cursor.close()

    Base.metadata.create_all(bind=engine)
    session_factory = sessionmaker(
        bind=engine,
        autoflush=False,
        autocommit=False,
        expire_on_commit=False,
    )
    with session_factory() as session:
        yield session

    Base.metadata.drop_all(bind=engine)
    engine.dispose()


def _seed_base_data(session: Session) -> dict[str, Any]:
    """Cria dados curriculares básicos para o cenário de testes SENAI."""
    now = datetime.now(timezone.utc)
    student = User(
        id=uuid4(),
        email="estudante.pratico@senai.br",
        password_hash="hashed_secret",
        role=UserRole.STUDENT,
        is_active=True,
    )
    teacher = User(
        id=uuid4(),
        email="docente.oficina@senai.br",
        password_hash="hashed_secret",
        role=UserRole.TEACHER,
        is_active=True,
    )
    course = Course(
        id=uuid4(),
        code="TEC-MEC-047",
        name="Curso Técnico de Mecânica",
        description="Formação técnica profissionalizante",
        total_hours=1200,
        is_active=True,
    )
    academic_class = AcademicClass(
        id=uuid4(),
        course_id=course.id,
        code="MEC-2026-047",
        period="2026.1",
        shift=Shift.MORNING,
        max_students=32,
        status=ClassStatus.ACTIVE,
        start_date=date(2026, 2, 1),
        end_date=date(2026, 12, 15),
    )
    enrollment = Enrollment(
        id=uuid4(),
        student_id=student.id,
        class_id=academic_class.id,
        status=EnrollmentStatus.ACTIVE,
        attendance_rate=Decimal("95.00"),
    )
    subject = Subject(
        id=uuid4(),
        course_id=course.id,
        code="DISC-USINAGEM",
        name="Processos de Usinagem e Metrologia",
        workload_hours=120,
        is_active=True,
    )
    module = LearningModule(
        id=uuid4(),
        subject_id=subject.id,
        title="Módulo 01: Metrologia e Controle Dimensional",
        description="Instrumentos centesimais e tolerâncias",
        order_index=1,
        practical_hours=40,
    )
    comp_metro = Competency(
        id=uuid4(),
        code="COMP-MET-001",
        title="Medição com Micrômetro Centesimal",
        description="Medição com tolerâncias centesimais H7/h6",
        category=CompetencyCategory.TECHNICAL,
    )
    comp_torno = Competency(
        id=uuid4(),
        code="COMP-TOR-001",
        title="Operação e Usinagem em Torno Mecânico",
        description="Faceamento, cilindramento e recartilhado",
        category=CompetencyCategory.TECHNICAL,
    )
    comp_safety = Competency(
        id=uuid4(),
        code="COMP-SAF-001",
        title="Normas de Segurança NR-12 e EPIs",
        description="Utilização de proteção individual e coletiva em máquinas",
        category=CompetencyCategory.SAFETY,
    )
    session.add_all(
        [
            student,
            teacher,
            course,
            subject,
            academic_class,
            enrollment,
            module,
            comp_metro,
            comp_torno,
            comp_safety,
        ]
    )
    session.commit()
    return {
        "student": student,
        "teacher": teacher,
        "class": academic_class,
        "subject": subject,
        "enrollment": enrollment,
        "module": module,
        "comp_metro": comp_metro,
        "comp_torno": comp_torno,
        "comp_safety": comp_safety,
    }


class TestGamificationSkillLevelsDeterministic:
    """Valida as regras determinísticas de cálculo de níveis de habilidade (BE-047)."""

    def test_compute_skill_level_thresholds_exact(self) -> None:
        """Garante conformidade exata com as 4 faixas pedagógicas transparentes."""
        # Nível 1 - Iniciante (0 a 149 XP)
        t1, next_t1, rem1, pct1 = compute_skill_level_from_xp(0)
        assert t1.level_key == SkillLevel.BEGINNER
        assert t1.level_number == 1
        assert next_t1 is not None and next_t1.level_key == SkillLevel.PRACTITIONER
        assert rem1 == 150
        assert pct1 == Decimal("0.00")

        t1_limit, _, rem_limit, _ = compute_skill_level_from_xp(149)
        assert t1_limit.level_key == SkillLevel.BEGINNER
        assert rem_limit == 1

        # Nível 2 - Praticante (150 a 299 XP)
        t2, next_t2, rem2, pct2 = compute_skill_level_from_xp(150)
        assert t2.level_key == SkillLevel.PRACTITIONER
        assert t2.level_number == 2
        assert next_t2 is not None and next_t2.level_key == SkillLevel.PROFICIENT
        assert rem2 == 150
        assert pct2 == Decimal("0.00")

        # Nível 3 - Proficiente (300 a 499 XP)
        t3, next_t3, rem3, pct3 = compute_skill_level_from_xp(300)
        assert t3.level_key == SkillLevel.PROFICIENT
        assert t3.level_number == 3
        assert next_t3 is not None and next_t3.level_key == SkillLevel.SPECIALIST
        assert rem3 == 200
        assert pct3 == Decimal("0.00")

        # Nível 4 - Especialista (500+ XP)
        t4, next_t4, rem4, pct4 = compute_skill_level_from_xp(500)
        assert t4.level_key == SkillLevel.SPECIALIST
        assert t4.level_number == 4
        assert next_t4 is None
        assert rem4 == 0
        assert pct4 == Decimal("100.00")


class TestGamificationPracticalDeliveriesAndMilestones:
    """Testa concessão de XP, badges e marcos na linha do tempo baseados em entregas de oficina (BE-047)."""

    def test_practical_task_evaluation_awards_badge_and_records_milestone(
        self,
        db_session: Session,
    ) -> None:
        """Cenário: Aluno conclui tarefa de controle dimensional com nota 9.50 e nível 4 -> Desbloqueia BADGE-PAQUIMETRO-PRO (+120 XP)."""
        data = _seed_base_data(db_session)
        student: User = data["student"]
        teacher: User = data["teacher"]
        academic_class: AcademicClass = data["class"]
        enrollment: Enrollment = data["enrollment"]
        module: LearningModule = data["module"]
        comp_metro: Competency = data["comp_metro"]

        # Cria tarefa prática com rubricas
        task = PracticalTask(
            id=uuid4(),
            module_id=module.id,
            class_id=academic_class.id,
            title="Inspeção Dimensional de Eixo Escalonado",
            description="Medição com paquímetro e micrômetro",
            due_date=datetime(2026, 4, 1, 18, 0, tzinfo=timezone.utc),
            max_score=Decimal("10.00"),
        )
        criterion = TaskCriterion(
            id=uuid4(),
            task_id=task.id,
            competency_id=comp_metro.id,
            criterion_name="Controle Dimensional H7",
            weight=Decimal("1.00"),
            min_acceptable_level=3,
        )
        submission = TaskSubmission(
            id=uuid4(),
            task_id=task.id,
            student_id=student.id,
            enrollment_id=enrollment.id,
            status=SubmissionStatus.EVALUATED,
            final_task_score=Decimal("9.50"),
        )
        evaluation = SubmissionEvaluation(
            id=uuid4(),
            submission_id=submission.id,
            criterion_id=criterion.id,
            evaluator_id=teacher.id,
            achieved_level=4,
            score_awarded=Decimal("9.50"),
            technical_feedback="Excelente precisão nas tolerâncias centesimais.",
        )
        evidence = SkillEvidence(
            id=uuid4(),
            student_id=student.id,
            competency_id=comp_metro.id,
            source_submission_id=submission.id,
            verified_level=Decimal("4.00"),
            verified_by=teacher.id,
        )
        task.criteria = [criterion]
        submission.evaluations = [evaluation]
        submission.skill_evidences = [evidence]

        db_session.add_all([task, criterion, submission, evaluation, evidence])
        db_session.commit()

        # Executa GamificationService
        repo = GamificationRepository(db_session)
        service = GamificationService(repo)

        result = service.evaluate_after_practical_evaluation(
            student_id=student.id,
            enrollment_id=enrollment.id,
            task=task,
            submission=submission,
        )

        assert result.student_id == student.id
        assert result.enrollment_id == enrollment.id
        # Deve ter desbloqueado a BADGE-PAQUIMETRO-PRO (120 XP)
        unlocked_codes = [b.code for b in result.unlocked_badges]
        assert "BADGE-PAQUIMETRO-PRO" in unlocked_codes
        assert result.xp_awarded == 120
        assert result.total_xp == 120
        assert result.current_level == SkillLevel.BEGINNER
        assert result.leveled_up is False  # 120 XP ainda é Nível 1 Iniciante (0-149)

        # Verifica persistência em student_achievements (DB-046)
        achievements = repo.list_student_achievements(student.id)
        assert len(achievements) == 1
        assert achievements[0].badge.code == "BADGE-PAQUIMETRO-PRO"
        assert "Controle dimensional" in achievements[0].origin_reference

        # Verifica registro de marco na linha do tempo (DB-039)
        milestones = db_session.scalars(
            select(StudentMilestoneHistory).where(
                StudentMilestoneHistory.student_id == student.id
            )
        ).all()
        assert len(milestones) == 1
        assert milestones[0].milestone_type == MilestoneType.SKILL_LEVEL_UP
        assert "Olho de Precisão H7" in milestones[0].title
        assert milestones[0].milestone_metadata["badge_code"] == "BADGE-PAQUIMETRO-PRO"
        assert milestones[0].milestone_metadata["xp_reward"] == 120

    def test_idempotency_does_not_duplicate_badges_or_milestones(
        self,
        db_session: Session,
    ) -> None:
        """Critério de Aceitação 2: Avaliações repetidas não concedem a mesma badge nem duplicam marcos."""
        data = _seed_base_data(db_session)
        student: User = data["student"]
        teacher: User = data["teacher"]
        academic_class: AcademicClass = data["class"]
        enrollment: Enrollment = data["enrollment"]
        module: LearningModule = data["module"]
        comp_metro: Competency = data["comp_metro"]

        task = PracticalTask(
            id=uuid4(),
            module_id=module.id,
            class_id=academic_class.id,
            title="Calibração Dimensional",
            due_date=datetime(2026, 4, 1, 18, 0, tzinfo=timezone.utc),
            max_score=Decimal("10.00"),
        )
        submission = TaskSubmission(
            id=uuid4(),
            task_id=task.id,
            student_id=student.id,
            enrollment_id=enrollment.id,
            status=SubmissionStatus.EVALUATED,
            final_task_score=Decimal("9.80"),
        )
        db_session.add_all([task, submission])
        db_session.commit()

        repo = GamificationRepository(db_session)
        service = GamificationService(repo)

        # 1ª Execução
        res1 = service.evaluate_after_practical_evaluation(
            student_id=student.id,
            enrollment_id=enrollment.id,
            task=task,
            submission=submission,
        )
        assert len(res1.unlocked_badges) >= 1
        xp_primeira_vez = res1.xp_awarded

        # 2ª Execução idêntica (reavaliação / reprocessamento)
        res2 = service.evaluate_after_practical_evaluation(
            student_id=student.id,
            enrollment_id=enrollment.id,
            task=task,
            submission=submission,
        )
        assert len(res2.unlocked_badges) == 0  # Nenhuma badge nova
        assert res2.xp_awarded == 0
        assert res2.total_xp == xp_primeira_vez
        assert res2.milestones_created == 0

        # Verifica total na base: exatamente 1 achievement e 1 marco para esta badge
        achs = repo.list_student_achievements(student.id)
        assert len(achs) == 1

        milestones = db_session.scalars(
            select(StudentMilestoneHistory).where(
                StudentMilestoneHistory.student_id == student.id
            )
        ).all()
        assert len(milestones) == 1

    def test_level_up_progression_triggers_skill_level_up_milestone(
        self,
        db_session: Session,
    ) -> None:
        """Cenário: Estudante ganha badges suficientes para atingir Nível 2 (Praticante >= 150 XP) e gera marco de evolução de nível."""
        data = _seed_base_data(db_session)
        student: User = data["student"]
        teacher: User = data["teacher"]
        academic_class: AcademicClass = data["class"]
        enrollment: Enrollment = data["enrollment"]
        module: LearningModule = data["module"]
        comp_metro: Competency = data["comp_metro"]
        comp_safety: Competency = data["comp_safety"]

        # 1. Adiciona evidência prática de metrologia nível 4.80 (desbloqueia BADGE-METROLOGIA-100: 150 XP)
        ev_metro = SkillEvidence(
            id=uuid4(),
            student_id=student.id,
            competency_id=comp_metro.id,
            verified_level=Decimal("4.80"),
            verified_by=teacher.id,
        )
        db_session.add(ev_metro)
        db_session.commit()

        repo = GamificationRepository(db_session)
        service = GamificationService(repo)

        result = service.evaluate_student_gamification(
            student_id=student.id,
            enrollment_id=enrollment.id,
            module_id=module.id,
        )

        # 150 XP acumulados -> Evolução para Nível 2 — Praticante!
        assert result.total_xp >= 150
        assert result.previous_level == SkillLevel.BEGINNER
        assert result.current_level == SkillLevel.PRACTITIONER
        assert result.leveled_up is True
        assert result.new_level_title == "Nível 2 — Praticante"

        # Deve conter marco de desbloqueio de badge e marco de Level Up
        milestones = db_session.scalars(
            select(StudentMilestoneHistory).where(
                StudentMilestoneHistory.student_id == student.id,
                StudentMilestoneHistory.milestone_type == MilestoneType.SKILL_LEVEL_UP,
            )
        ).all()
        titles = [m.title for m in milestones]
        assert any("Conquista Desbloqueada" in t for t in titles)
        assert any("Evolução de Nível: Nível 2 — Praticante" in t for t in titles)

    def test_module_closing_records_module_completed_and_attendance_badge(
        self,
        db_session: Session,
    ) -> None:
        """Cenário: Fechamento de módulo (BE-028) com nota 8.50 e assiduidade 100% -> Grava MODULE_COMPLETED e BADGE-ASSIDUIDADE-100."""
        data = _seed_base_data(db_session)
        student: User = data["student"]
        enrollment: Enrollment = data["enrollment"]
        module: LearningModule = data["module"]

        # Atualiza taxa de presença para 100%
        enrollment.attendance_rate = Decimal("100.00")
        db_session.add(enrollment)
        db_session.commit()

        repo = GamificationRepository(db_session)
        service = GamificationService(repo)

        result = service.evaluate_after_module_closing(
            student_id=student.id,
            enrollment_id=enrollment.id,
            module_id=module.id,
            module_name="Metrologia e Ajustagem",
            final_grade=Decimal("8.50"),
        )

        # Desbloqueou Presença de Aço 100% (+100 XP)
        unlocked_codes = [b.code for b in result.unlocked_badges]
        assert "BADGE-ASSIDUIDADE-100" in unlocked_codes
        assert result.total_xp == 100

        # Verifica marcos gravados
        all_milestones = db_session.scalars(
            select(StudentMilestoneHistory).where(
                StudentMilestoneHistory.student_id == student.id
            )
        ).all()
        m_types = {m.milestone_type for m in all_milestones}
        assert MilestoneType.MODULE_COMPLETED in m_types
        assert MilestoneType.PERFECT_ATTENDANCE in m_types

        mod_m = next(
            m for m in all_milestones if m.milestone_type == MilestoneType.MODULE_COMPLETED
        )
        assert "Módulo Concluído" in mod_m.title
        assert mod_m.milestone_metadata["final_grade"] == 8.5
        assert mod_m.milestone_metadata["module_id"] == str(module.id)

    def test_class_batch_closing_evaluates_all_students(
        self,
        db_session: Session,
    ) -> None:
        """Testa o método evaluate_after_class_module_closing utilizado pelo AcademicAssessmentService (BE-028)."""
        data = _seed_base_data(db_session)
        student: User = data["student"]
        academic_class: AcademicClass = data["class"]
        enrollment: Enrollment = data["enrollment"]
        module: LearningModule = data["module"]

        # Cria mock de relatório do aluno
        class MockStudentReport:
            def __init__(self) -> None:
                self.student_id = student.id
                self.enrollment_id = enrollment.id
                self.modules = [
                    type(
                        "MockModule",
                        (),
                        {
                            "module_id": module.id,
                            "module_name": module.title,
                            "final_score": Decimal("9.00"),
                        },
                    )()
                ]

        repo = GamificationRepository(db_session)
        service = GamificationService(repo)

        results = service.evaluate_after_class_module_closing(
            class_id=academic_class.id,
            student_reports=[MockStudentReport()],
        )

        assert len(results) == 1
        assert results[0].student_id == student.id

        # Marco de conclusão de módulo deve ter sido criado
        has_completed = repo.has_milestone(
            student_id=student.id,
            milestone_type=MilestoneType.MODULE_COMPLETED,
            module_id=module.id,
        )
        assert has_completed is True

    def test_tornearia_level_5_unlocks_tornearia_badge(
        self,
        db_session: Session,
    ) -> None:
        """Cenário: Aluno atinge nível 5 (Excelente) em critério técnico de tornearia -> Desbloqueia BADGE-TORNEARIA-EXACT (200 XP)."""
        data = _seed_base_data(db_session)
        student: User = data["student"]
        teacher: User = data["teacher"]
        academic_class: AcademicClass = data["class"]
        enrollment: Enrollment = data["enrollment"]
        module: LearningModule = data["module"]
        comp_torno: Competency = data["comp_torno"]

        task = PracticalTask(
            id=uuid4(),
            module_id=module.id,
            class_id=academic_class.id,
            title="Usinagem de Peça Cilíndrica no Torno",
            due_date=datetime(2026, 5, 1, 18, 0, tzinfo=timezone.utc),
            max_score=Decimal("10.00"),
        )
        crit = TaskCriterion(
            id=uuid4(),
            task_id=task.id,
            competency_id=comp_torno.id,
            criterion_name="Acabamento e Tolerância Dimensional em Torno Mecânico",
            weight=Decimal("1.00"),
            min_acceptable_level=3,
        )
        sub = TaskSubmission(
            id=uuid4(),
            task_id=task.id,
            student_id=student.id,
            enrollment_id=enrollment.id,
            status=SubmissionStatus.EVALUATED,
            final_task_score=Decimal("10.00"),
        )
        ev = SubmissionEvaluation(
            id=uuid4(),
            submission_id=sub.id,
            criterion_id=crit.id,
            evaluator_id=teacher.id,
            achieved_level=5,
            score_awarded=Decimal("10.00"),
            technical_feedback="Superfície espelhada e tolerância perfeita.",
        )
        task.criteria = [crit]
        sub.evaluations = [ev]
        db_session.add_all([task, crit, sub, ev])
        db_session.commit()

        repo = GamificationRepository(db_session)
        service = GamificationService(repo)

        res = service.evaluate_after_practical_evaluation(
            student_id=student.id,
            enrollment_id=enrollment.id,
            task=task,
            submission=sub,
        )
        unlocked_codes = [b.code for b in res.unlocked_badges]
        assert "BADGE-TORNEARIA-EXACT" in unlocked_codes
        assert res.total_xp >= 200

    def test_safety_nr12_verified_level_unlocks_safety_badge(
        self,
        db_session: Session,
    ) -> None:
        """Cenário: Aluno atinge nível verificado >= 4.00 na categoria SAFETY -> Desbloqueia BADGE-SEGURANCA-NR12 (180 XP)."""
        data = _seed_base_data(db_session)
        student: User = data["student"]
        teacher: User = data["teacher"]
        enrollment: Enrollment = data["enrollment"]
        comp_safety: Competency = data["comp_safety"]

        evidence = SkillEvidence(
            id=uuid4(),
            student_id=student.id,
            competency_id=comp_safety.id,
            verified_level=Decimal("4.50"),
            verified_by=teacher.id,
        )
        db_session.add(evidence)
        db_session.commit()

        repo = GamificationRepository(db_session)
        service = GamificationService(repo)

        res = service.evaluate_student_gamification(
            student_id=student.id,
            enrollment_id=enrollment.id,
        )
        unlocked_codes = [b.code for b in res.unlocked_badges]
        assert "BADGE-SEGURANCA-NR12" in unlocked_codes

    def test_self_assessment_aligned_unlocks_metacognitive_badge(
        self,
        db_session: Session,
    ) -> None:
        """Cenário: Diagnóstico ALIGNED entre autoavaliação e evidência docente -> Desbloqueia BADGE-AUTOCONHECIMENTO-360 (130 XP)."""
        data = _seed_base_data(db_session)
        student: User = data["student"]
        enrollment: Enrollment = data["enrollment"]
        academic_class: AcademicClass = data["class"]
        module: LearningModule = data["module"]
        comp_metro: Competency = data["comp_metro"]

        diag = ExplainableDiagnostic(
            id=uuid4(),
            class_id=academic_class.id,
            module_id=module.id,
            student_id=student.id,
            competency_id=comp_metro.id,
            diagnostic_type=DiagnosticType.ALIGNED,
            self_perceived_level=Decimal("4.00"),
            teacher_verified_level=Decimal("4.00"),
            discrepancy_gap=Decimal("0.00"),
            explanation_text="Percepção discente perfeitamente calibrada.",
            limitations_note="Diagnóstico baseado nas evidências avaliadas.",
            recommended_action="Continuar incentivando a reflexão metacognitiva.",
        )
        db_session.add(diag)
        db_session.commit()

        repo = GamificationRepository(db_session)
        service = GamificationService(repo)

        res = service.evaluate_student_gamification(
            student_id=student.id,
            enrollment_id=enrollment.id,
        )
        unlocked_codes = [b.code for b in res.unlocked_badges]
        assert "BADGE-AUTOCONHECIMENTO-360" in unlocked_codes

    def test_progression_across_all_skill_level_tiers(
        self,
        db_session: Session,
    ) -> None:
        """Cenário: Estudante progride continuamente acumulando conquistas até atingir o Nível 4 — Especialista (500+ XP)."""
        data = _seed_base_data(db_session)
        student: User = data["student"]
        enrollment: Enrollment = data["enrollment"]

        repo = GamificationRepository(db_session)
        repo.ensure_default_catalog_if_empty()
        all_badges = repo.list_active_badges()
        service = GamificationService(repo)

        # Desbloqueia manualmente conquistas que totalizam >= 500 XP
        # BADGE-TORNEARIA-EXACT (200 XP) + BADGE-SEGURANCA-NR12 (180 XP) + BADGE-METROLOGIA-100 (150 XP) = 530 XP
        now = datetime.now(timezone.utc)
        target_badges = [
            b
            for b in all_badges
            if b.code
            in [
                "BADGE-TORNEARIA-EXACT",
                "BADGE-SEGURANCA-NR12",
                "BADGE-METROLOGIA-100",
            ]
        ]
        for b in target_badges:
            db_session.add(
                StudentAchievement(
                    id=uuid4(),
                    student_id=student.id,
                    enrollment_id=enrollment.id,
                    badge_id=b.id,
                    unlocked_at=now,
                    origin_reference=f"Conquista manual {b.title}",
                )
            )
        db_session.commit()

        overview = service.get_student_badges_overview(
            params=type("Params", (), {"competency_id": None, "unlocked_only": False})(),
            current_user=student,
        )

        assert overview.total_xp == 530
        assert overview.current_level == SkillLevel.SPECIALIST
        assert overview.current_level_number == 4
        assert overview.current_level_title == "Nível 4 — Especialista"
        assert overview.next_level is None
        assert overview.xp_to_next_level == 0
        assert overview.level_progress_percentage == Decimal("100.00")
        assert overview.unlocked_count == 3

    def test_practical_task_service_eval_triggers_gamification_pipeline(
        self,
        db_session: Session,
    ) -> None:
        """Valida que PracticalTaskService.evaluate_task_submission aciona automaticamente o GamificationService (BE-025 -> BE-047)."""
        from app.models.teacher_assignment import TeacherAssignment
        from app.repositories.practical_task_repository import PracticalTaskRepository
        from app.schemas.practical_task import (
            CriterionEvaluationInputSchema,
            TaskEvaluationRequestSchema,
        )
        from app.services.practical_task_service import PracticalTaskService

        data = _seed_base_data(db_session)
        student: User = data["student"]
        teacher: User = data["teacher"]
        academic_class: AcademicClass = data["class"]
        enrollment: Enrollment = data["enrollment"]
        module: LearningModule = data["module"]
        subject = data["subject"]
        comp_metro: Competency = data["comp_metro"]

        # Vincula professor à disciplina e turma
        assignment = TeacherAssignment(
            id=uuid4(),
            teacher_id=teacher.id,
            class_id=academic_class.id,
            subject_id=subject.id,
        )
        task = PracticalTask(
            id=uuid4(),
            module_id=module.id,
            class_id=academic_class.id,
            title="Inspeção com Micrômetro de Alta Precisão",
            description="Medição em bancada SENAI",
            due_date=datetime(2026, 4, 15, 18, 0, tzinfo=timezone.utc),
            max_score=Decimal("10.00"),
        )
        crit = TaskCriterion(
            id=uuid4(),
            task_id=task.id,
            competency_id=comp_metro.id,
            criterion_name="Medição de Eixo com Micrômetro Centesimal",
            weight=Decimal("1.00"),
            min_acceptable_level=3,
        )
        sub = TaskSubmission(
            id=uuid4(),
            task_id=task.id,
            student_id=student.id,
            enrollment_id=enrollment.id,
            status=SubmissionStatus.PENDING,
        )
        db_session.add_all([assignment, task, crit, sub])
        db_session.commit()

        task_service = PracticalTaskService(
            repository=PracticalTaskRepository(session=db_session)
        )
        eval_payload = TaskEvaluationRequestSchema(
            student_id=student.id,
            evaluations=[
                CriterionEvaluationInputSchema(
                    criterion_id=crit.id,
                    achieved_level=5,
                    technical_feedback="Precisão centesimal excelente comprovada em bancada.",
                )
            ],
            evidence_url="https://senai.edu.br/evidencias/metrologia-047.pdf",
            student_notes="Atividade realizada no laboratório de metrologia.",
        )

        resp = task_service.evaluate_practical_task(
            task_id=task.id,
            payload=eval_payload,
            current_user=teacher,
        )
        assert resp.final_task_score == Decimal("10.00")

        # Verifica se GamificationService foi acionado e registrou a conquista e o marco
        repo = GamificationRepository(db_session)
        achievements = repo.list_student_achievements(student.id)
        assert len(achievements) >= 1
        ach_codes = [a.badge.code for a in achievements]
        assert "BADGE-PAQUIMETRO-PRO" in ach_codes or "BADGE-METROLOGIA-100" in ach_codes

        milestones = db_session.scalars(
            select(StudentMilestoneHistory).where(
                StudentMilestoneHistory.student_id == student.id
            )
        ).all()
        assert len(milestones) >= 1
        assert any(m.milestone_type == MilestoneType.SKILL_LEVEL_UP for m in milestones)

    def test_academic_assessment_closing_triggers_gamification_pipeline(
        self,
        db_session: Session,
    ) -> None:
        """Valida que AcademicAssessmentService.calculate_class_averages aciona o GamificationService no fechamento (BE-028 -> BE-047)."""
        from app.models.academic_assessment import AcademicAssessment, StudentGrade
        from app.models.teacher_assignment import TeacherAssignment
        from app.repositories.academic_assessment_repository import (
            AcademicAssessmentRepository,
        )
        from app.repositories.audit_repository import AuditRepository
        from app.schemas.enums import AssessmentType
        from app.services.academic_assessment_service import (
            AcademicAssessmentService,
        )
        from app.services.audit_service import AuditService

        data = _seed_base_data(db_session)
        student: User = data["student"]
        teacher: User = data["teacher"]
        academic_class: AcademicClass = data["class"]
        enrollment: Enrollment = data["enrollment"]
        module: LearningModule = data["module"]
        subject = data["subject"]

        assignment = TeacherAssignment(
            id=uuid4(),
            teacher_id=teacher.id,
            class_id=academic_class.id,
            subject_id=subject.id,
        )
        assessment = AcademicAssessment(
            id=uuid4(),
            class_id=academic_class.id,
            subject_id=subject.id,
            module_id=module.id,
            title="Avaliação Formativa Prática",
            assessment_type=AssessmentType.EXAM,
            weight=Decimal("1.00"),
            max_grade=Decimal("10.00"),
            application_date=date(2026, 5, 20),
        )
        grade = StudentGrade(
            id=uuid4(),
            assessment_id=assessment.id,
            enrollment_id=enrollment.id,
            student_id=student.id,
            recorded_by=teacher.id,
            grade_value=Decimal("8.50"),
        )
        # Taxa de presença 100% para verificar BADGE-ASSIDUIDADE-100 no fechamento
        enrollment.attendance_rate = Decimal("100.00")

        db_session.add_all([assignment, assessment, grade, enrollment])
        db_session.commit()

        assessment_service = AcademicAssessmentService(
            repository=AcademicAssessmentRepository(session=db_session),
            audit_service=AuditService(repository=AuditRepository(session=db_session)),
        )

        summary = assessment_service.calculate_class_averages(
            class_id=academic_class.id,
            current_user=teacher,
        )
        assert summary.persisted_to_enrollments is True

        # Verifica que o módulo foi registrado na linha do tempo do aluno (MODULE_COMPLETED)
        repo = GamificationRepository(db_session)
        has_completed_milestone = repo.has_milestone(
            student_id=student.id,
            milestone_type=MilestoneType.MODULE_COMPLETED,
            module_id=module.id,
        )
        assert has_completed_milestone is True

        # Verifica se o aluno recebeu a badge de assiduidade 100%
        achievements = repo.list_student_achievements(student.id)
        ach_codes = [a.badge.code for a in achievements]
        assert "BADGE-ASSIDUIDADE-100" in ach_codes
