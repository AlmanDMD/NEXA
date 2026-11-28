"""Repositório SQLAlchemy 2.0 para Catálogo de Conquistas (gamification_badges - DB-045) e Conquistas de Estudantes (student_achievements - DB-046)."""

from decimal import Decimal
from typing import Annotated, Any
from uuid import UUID

from fastapi import Depends
from sqlalchemy import func, or_, select
from sqlalchemy.orm import Session, joinedload

from app.core.database import DbSessionDep
from app.models.competency import Competency
from app.models.enrollment import Enrollment
from app.models.gamification import GamificationBadge, StudentAchievement
from app.models.practical_task import (
    SkillEvidence,
    SubmissionEvaluation,
    TaskCriterion,
    TaskSubmission,
)
from app.models.self_assessment import ExplainableDiagnostic, StudentSelfAssessment
from app.models.student_milestone_history import StudentMilestoneHistory
from app.schemas.enums import (
    CompetencyCategory,
    DiagnosticType,
    EnrollmentStatus,
    MilestoneType,
    SubmissionStatus,
)

DEFAULT_SENAI_BADGES_CATALOG: tuple[dict[str, object], ...] = (
    {
        "code": "BADGE-METROLOGIA-100",
        "title": "Mestre do Micrômetro",
        "description": "Excelência em medição centesimal com micrômetro externo e interno sem desvios de tolerância.",
        "criteria_explanation": "Atingir nível verificado >= 4.50 nas atividades práticas de Metrologia Dimensional avaliadas pelo docente na oficina.",
        "icon_name": "micrometer-star",
        "xp_reward": 150,
    },
    {
        "code": "BADGE-PAQUIMETRO-PRO",
        "title": "Olho de Precisão H7",
        "description": "Domínio consistente na inspeção dimensional de eixos e buchas com paquímetro universal.",
        "criteria_explanation": "Concluir ao menos 1 entrega prática de controle dimensional com nota >= 9.00 ou nível de rubrica >= 4.",
        "icon_name": "caliper-check",
        "xp_reward": 120,
    },
    {
        "code": "BADGE-TORNEARIA-EXACT",
        "title": "Especialista em Tornearia Cilíndrica",
        "description": "Execução precisa de faceamento, cilindramento e escalonamento em torno mecânico convencional.",
        "criteria_explanation": "Obter avaliação docente nível 5 (Excelente) nos critérios de acabamento superficial e tolerância dimensional em Tornearia.",
        "icon_name": "lathe-award",
        "xp_reward": 200,
    },
    {
        "code": "BADGE-SEGURANCA-NR12",
        "title": "Guardião NR-12 & 5S",
        "description": "Compromisso exemplar com normas de segurança operacional em máquinas rotativas, uso de EPIs e organização de bancada.",
        "criteria_explanation": "Manter nível verificado >= 4.00 em competências da categoria SAFETY (Segurança NR-12 e EPIs) sem ocorrências críticas.",
        "icon_name": "shield-check",
        "xp_reward": 180,
    },
    {
        "code": "BADGE-ASSIDUIDADE-100",
        "title": "Presença de Aço 100%",
        "description": "Assiduidade integral em aulas teóricas e oficinas práticas durante todo o módulo.",
        "criteria_explanation": "Registrar 100% de presença efetiva (zero faltas não justificadas) em todas as aulas ministradas do ciclo.",
        "icon_name": "calendar-medal",
        "xp_reward": 100,
    },
    {
        "code": "BADGE-AUTOCONHECIMENTO-360",
        "title": "Calibração Metacognitiva",
        "description": "Alinhamento consistente entre autoavaliação discente e evidências práticas verificadas.",
        "criteria_explanation": "Responder aos formulários de autoavaliação dentro do prazo com diagnóstico ALIGNED frente à avaliação docente.",
        "icon_name": "compass-aligned",
        "xp_reward": 130,
    },
)


class GamificationRepository:
    """Repositório responsável pelas consultas de gamification_badges, student_achievements e métricas individuais de progresso."""

    def __init__(self, session: Session) -> None:
        self._session = session

    @property
    def session(self) -> Session:
        """Retorna a sessão SQLAlchemy ativa."""
        return self._session

    def ensure_default_catalog_if_empty(self) -> None:
        """Popula o catálogo padrão de 6 insígnias técnicas SENAI (DB-045) caso a tabela esteja vazia."""
        count = int(
            self._session.scalar(select(func.count(GamificationBadge.id))) or 0
        )
        if count > 0:
            return

        for item in DEFAULT_SENAI_BADGES_CATALOG:
            self._session.add(
                GamificationBadge(
                    code=str(item["code"]),
                    title=str(item["title"]),
                    description=str(item["description"]),
                    criteria_explanation=str(item["criteria_explanation"]),
                    icon_name=str(item["icon_name"]),
                    xp_reward=int(item["xp_reward"]),  # type: ignore[arg-type]
                    competency_id=None,
                    is_active=True,
                )
            )
        self._session.commit()

    def list_active_badges(
        self,
        *,
        competency_id: UUID | None = None,
    ) -> list[GamificationBadge]:
        """Retorna todas as conquistas ativas do catálogo ordenadas por xp_reward ASC e code ASC."""
        stmt = (
            select(GamificationBadge)
            .options(joinedload(GamificationBadge.competency))
            .where(GamificationBadge.is_active.is_(True))
        )
        if competency_id is not None:
            stmt = stmt.where(GamificationBadge.competency_id == competency_id)

        stmt = stmt.order_by(
            GamificationBadge.xp_reward.asc(),
            GamificationBadge.code.asc(),
        )
        return list(self._session.scalars(stmt).unique().all())

    def list_student_achievements(
        self,
        student_id: UUID,
    ) -> list[StudentAchievement]:
        """Retorna todas as conquistas desbloqueadas pelo estudante ordenadas por unlocked_at DESC (DB-046)."""
        stmt = (
            select(StudentAchievement)
            .options(
                joinedload(StudentAchievement.badge).joinedload(
                    GamificationBadge.competency
                )
            )
            .where(StudentAchievement.student_id == student_id)
            .order_by(
                StudentAchievement.unlocked_at.desc(),
                StudentAchievement.id.asc(),
            )
        )
        return list(self._session.scalars(stmt).unique().all())

    def get_student_competency_verified_averages(
        self,
        student_id: UUID,
    ) -> dict[UUID, Decimal]:
        """Calcula a média de verified_level por competency_id a partir de skill_evidences do estudante."""
        stmt = (
            select(
                SkillEvidence.competency_id,
                func.avg(SkillEvidence.verified_level),
            )
            .where(SkillEvidence.student_id == student_id)
            .group_by(SkillEvidence.competency_id)
        )
        result: dict[UUID, Decimal] = {}
        for comp_id, avg_val in self._session.execute(stmt).all():
            if comp_id is not None and avg_val is not None:
                result[comp_id] = Decimal(str(avg_val)).quantize(Decimal("0.01"))
        return result

    def get_student_overall_verified_average_and_count(
        self,
        student_id: UUID,
    ) -> tuple[Decimal, int]:
        """Retorna a média geral e quantidade de evidências práticas (skill_evidences) do estudante."""
        stmt = select(
            func.avg(SkillEvidence.verified_level),
            func.count(SkillEvidence.id),
        ).where(SkillEvidence.student_id == student_id)
        row = self._session.execute(stmt).one()
        avg_val = (
            Decimal(str(row[0])).quantize(Decimal("0.01"))
            if row[0] is not None
            else Decimal("0.00")
        )
        total_count = int(row[1] or 0)
        return avg_val, total_count

    def get_student_best_attendance_rate(self, student_id: UUID) -> Decimal:
        """Retorna a maior taxa de presença (attendance_rate) dentre as matrículas ativas/concluídas do estudante."""
        stmt = select(func.max(Enrollment.attendance_rate)).where(
            Enrollment.student_id == student_id,
            Enrollment.status.in_(
                [EnrollmentStatus.ACTIVE, EnrollmentStatus.COMPLETED]
            ),
        )
        val = self._session.scalar(stmt)
        if val is None:
            return Decimal("0.00")
        return Decimal(str(val)).quantize(Decimal("0.01"))

    def get_student_self_assessment_progress_stats(
        self,
        student_id: UUID,
    ) -> tuple[int, int]:
        """Retorna (quantidade de respostas de autoavaliação, quantidade de diagnósticos ALIGNED) do estudante."""
        answers_count = int(
            self._session.scalar(
                select(func.count(StudentSelfAssessment.id)).where(
                    StudentSelfAssessment.student_id == student_id
                )
            )
            or 0
        )
        aligned_count = int(
            self._session.scalar(
                select(func.count(ExplainableDiagnostic.id)).where(
                    ExplainableDiagnostic.student_id == student_id,
                    ExplainableDiagnostic.diagnostic_type == DiagnosticType.ALIGNED,
                )
            )
            or 0
        )
        return answers_count, aligned_count

    def get_unlocked_badge_ids(self, student_id: UUID) -> set[UUID]:
        """Retorna o conjunto de UUIDs das insígnias já desbloqueadas pelo estudante (idempotência - BE-047)."""
        stmt = select(StudentAchievement.badge_id).where(
            StudentAchievement.student_id == student_id
        )
        return set(self._session.scalars(stmt).all())

    def get_student_submissions_stats(
        self,
        student_id: UUID,
    ) -> tuple[Decimal | None, int | None]:
        """Retorna (maior nota final de tarefa prática, maior nível de rubrica alcançado) do estudante."""
        max_score_stmt = select(func.max(TaskSubmission.final_task_score)).where(
            TaskSubmission.student_id == student_id,
            TaskSubmission.status == SubmissionStatus.EVALUATED,
        )
        max_score = self._session.scalar(max_score_stmt)

        max_level_stmt = (
            select(func.max(SubmissionEvaluation.achieved_level))
            .join(TaskSubmission, TaskSubmission.id == SubmissionEvaluation.submission_id)
            .where(TaskSubmission.student_id == student_id)
        )
        max_level = self._session.scalar(max_level_stmt)

        parsed_score = (
            Decimal(str(max_score)).quantize(Decimal("0.01"))
            if max_score is not None
            else None
        )
        parsed_level = int(max_level) if max_level is not None else None
        return parsed_score, parsed_level

    def get_student_safety_verified_stats(
        self,
        student_id: UUID,
    ) -> tuple[Decimal, int]:
        """Retorna a média e a quantidade de evidências práticas em competências da categoria SAFETY."""
        stmt = (
            select(
                func.avg(SkillEvidence.verified_level),
                func.count(SkillEvidence.id),
            )
            .join(Competency, Competency.id == SkillEvidence.competency_id)
            .where(
                SkillEvidence.student_id == student_id,
                Competency.category == CompetencyCategory.SAFETY,
            )
        )
        row = self._session.execute(stmt).one()
        avg_val = (
            Decimal(str(row[0])).quantize(Decimal("0.01"))
            if row[0] is not None
            else Decimal("0.00")
        )
        total_count = int(row[1] or 0)
        return avg_val, total_count

    def get_student_metrology_max_verified_level(self, student_id: UUID) -> Decimal:
        """Retorna o maior nível verificado do estudante em competências vinculadas à metrologia e medição centesimal."""
        stmt = (
            select(func.max(SkillEvidence.verified_level))
            .join(Competency, Competency.id == SkillEvidence.competency_id)
            .where(
                SkillEvidence.student_id == student_id,
                or_(
                    Competency.title.ilike("%metrologia%"),
                    Competency.title.ilike("%micrômetro%"),
                    Competency.title.ilike("%micrometro%"),
                    Competency.title.ilike("%medição%"),
                    Competency.title.ilike("%medicao%"),
                    Competency.code.ilike("%MET%"),
                ),
            )
        )
        val = self._session.scalar(stmt)
        if val is None:
            return Decimal("0.00")
        return Decimal(str(val)).quantize(Decimal("0.01"))

    def get_student_lathe_max_achieved_level(self, student_id: UUID) -> int:
        """Retorna o maior nível alcançado em critérios técnicos de tornearia ou usinagem em torno mecânico."""
        stmt = (
            select(func.max(SubmissionEvaluation.achieved_level))
            .join(TaskSubmission, TaskSubmission.id == SubmissionEvaluation.submission_id)
            .join(TaskCriterion, TaskCriterion.id == SubmissionEvaluation.criterion_id)
            .join(Competency, Competency.id == TaskCriterion.competency_id)
            .where(
                TaskSubmission.student_id == student_id,
                or_(
                    Competency.title.ilike("%torno%"),
                    Competency.title.ilike("%tornearia%"),
                    Competency.title.ilike("%usinagem%"),
                    Competency.code.ilike("%TOR%"),
                    TaskCriterion.criterion_name.ilike("%torno%"),
                    TaskCriterion.criterion_name.ilike("%tornearia%"),
                ),
            )
        )
        val = self._session.scalar(stmt)
        return int(val) if val is not None else 0

    def save_achievement(self, achievement: StudentAchievement) -> StudentAchievement:
        """Persiste uma nova conquista desbloqueada pelo estudante (student_achievements - DB-046)."""
        self._session.add(achievement)
        self._session.flush()
        return achievement

    def save_milestone(
        self,
        milestone: StudentMilestoneHistory,
    ) -> StudentMilestoneHistory:
        """Persiste um marco na linha do tempo acadêmica do estudante (student_milestone_history - DB-039)."""
        self._session.add(milestone)
        self._session.flush()
        return milestone

    def has_milestone(
        self,
        student_id: UUID,
        milestone_type: MilestoneType,
        *,
        module_id: UUID | None = None,
        badge_code: str | None = None,
        new_level: str | None = None,
    ) -> bool:
        """Verifica se um marco específico já foi registrado na linha do tempo para evitar duplicações."""
        stmt = select(StudentMilestoneHistory).where(
            StudentMilestoneHistory.student_id == student_id,
            StudentMilestoneHistory.milestone_type == milestone_type,
        )
        if module_id is not None:
            stmt = stmt.where(StudentMilestoneHistory.module_id == module_id)

        records = self._session.scalars(stmt).all()
        for rec in records:
            meta = rec.milestone_metadata or {}
            if badge_code and meta.get("badge_code") == badge_code:
                return True
            if new_level and meta.get("new_level") == new_level:
                return True
            if module_id is not None and not badge_code and not new_level:
                return True
        return False

    def get_enrollment_by_id(self, enrollment_id: UUID) -> Enrollment | None:
        """Busca uma matrícula pelo identificador UUID."""
        return self._session.get(Enrollment, enrollment_id)

    def get_active_enrollment_by_student(
        self,
        student_id: UUID,
        class_id: UUID | None = None,
    ) -> Enrollment | None:
        """Busca a matrícula ativa ou concluída de um estudante, opcionalmente isolada por turma."""
        stmt = select(Enrollment).where(
            Enrollment.student_id == student_id,
            Enrollment.status.in_(
                [EnrollmentStatus.ACTIVE, EnrollmentStatus.COMPLETED]
            ),
        )
        if class_id is not None:
            stmt = stmt.where(Enrollment.class_id == class_id)
        return self._session.scalars(stmt).first()

    def commit(self) -> None:
        """Efetiva as transações pendentes no banco de dados."""
        self._session.commit()


def get_gamification_repository(
    session: DbSessionDep,
) -> GamificationRepository:
    """Provedor de injeção de dependência para GamificationRepository."""
    return GamificationRepository(session=session)


GamificationRepositoryDep = Annotated[
    GamificationRepository,
    Depends(get_gamification_repository),
]

__all__ = [
    "DEFAULT_SENAI_BADGES_CATALOG",
    "GamificationRepository",
    "GamificationRepositoryDep",
    "get_gamification_repository",
]
