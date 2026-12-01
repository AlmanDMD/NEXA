"""Serviço de domínio para Conquistas, Níveis de Habilidade e Badges Desbloqueadas pelo Estudante (BE-046)."""

from datetime import datetime, timezone
from decimal import Decimal
from typing import Annotated, Any, Final
from uuid import UUID, uuid4

from fastapi import Depends

from app.models.gamification import GamificationBadge, StudentAchievement
from app.models.practical_task import PracticalTask, TaskSubmission
from app.models.student_milestone_history import StudentMilestoneHistory
from app.models.user import User
from app.repositories.gamification_repository import (
    GamificationRepository,
    GamificationRepositoryDep,
)
from app.schemas.enums import CompetencyCategory, MilestoneType, SkillLevel
from app.schemas.gamification import (
    GAMIFICATION_ETHICAL_PRIVACY_NOTE,
    GAMIFICATION_SCORING_RULE_EXPLANATION,
    GamificationBadgesQueryParams,
    GamificationCompetencySummarySchema,
    GamificationEvaluationResultSchema,
    GamificationSkillLevelTierSchema,
    GamificationUnlockedBadgeInfo,
    StudentBadgeProgressItemSchema,
    StudentGamificationOverviewResponseSchema,
)

SKILL_LEVEL_TIERS: Final[tuple[GamificationSkillLevelTierSchema, ...]] = (
    GamificationSkillLevelTierSchema(
        level_number=1,
        level_key=SkillLevel.BEGINNER,
        level_title="Nível 1 — Iniciante",
        min_xp=0,
        max_xp=149,
        description="Início da jornada prática nas oficinas SENAI, familiarizando-se com instrumentos de medição, leitura técnica e normas de segurança.",
    ),
    GamificationSkillLevelTierSchema(
        level_number=2,
        level_key=SkillLevel.PRACTITIONER,
        level_title="Nível 2 — Praticante",
        min_xp=150,
        max_xp=299,
        description="Execução autônoma de atividades de bancada com controle dimensional consistente e cumprimento rigoroso das normas NR-12.",
    ),
    GamificationSkillLevelTierSchema(
        level_number=3,
        level_key=SkillLevel.PROFICIENT,
        level_title="Nível 3 — Proficiente",
        min_xp=300,
        max_xp=499,
        description="Domínio técnico comprovado em múltiplos módulos práticos, alta precisão nas tolerâncias mecânicas e assiduidade exemplar.",
    ),
    GamificationSkillLevelTierSchema(
        level_number=4,
        level_key=SkillLevel.SPECIALIST,
        level_title="Nível 4 — Especialista",
        min_xp=500,
        max_xp=None,
        description="Excelência integral nas competências técnicas, procedimentais e de segurança industrial do curso técnico SENAI.",
    ),
)

_ZERO = Decimal("0.00")
_HUNDRED = Decimal("100.00")
_QUANT = Decimal("0.01")


def _ensure_utc(value: datetime) -> datetime:
    """Garante que um datetime esteja normalizado em UTC."""
    if value.tzinfo is None:
        return value.replace(tzinfo=timezone.utc)
    return value.astimezone(timezone.utc)


def compute_skill_level_from_xp(
    total_xp: int,
) -> tuple[
    GamificationSkillLevelTierSchema,
    GamificationSkillLevelTierSchema | None,
    int,
    Decimal,
]:
    """Determina de forma transparente o nível atual de habilidade, o próximo nível, XP faltante e percentual na faixa (BE-046 / BE-047)."""
    safe_xp = max(0, int(total_xp))
    current_tier = SKILL_LEVEL_TIERS[0]
    next_tier: GamificationSkillLevelTierSchema | None = None

    for idx, tier in enumerate(SKILL_LEVEL_TIERS):
        if tier.max_xp is None or safe_xp <= tier.max_xp:
            current_tier = tier
            next_tier = (
                SKILL_LEVEL_TIERS[idx + 1]
                if idx + 1 < len(SKILL_LEVEL_TIERS)
                else None
            )
            break

    if next_tier is None:
        return current_tier, None, 0, _HUNDRED

    xp_to_next = max(0, next_tier.min_xp - safe_xp)
    tier_span = max(1, next_tier.min_xp - current_tier.min_xp)
    earned_in_tier = max(0, safe_xp - current_tier.min_xp)
    progress_pct = min(
        _HUNDRED,
        (Decimal(earned_in_tier) * _HUNDRED / Decimal(tier_span)).quantize(_QUANT),
    )
    return current_tier, next_tier, xp_to_next, progress_pct


class GamificationService:
    """Serviço responsável pelo cruzamento de gamification_badges e student_achievements sem rankings punitivos (BE-046)."""

    def __init__(self, repository: GamificationRepository) -> None:
        self._repository = repository

    @staticmethod
    def _estimate_locked_badge_progress(
        badge: GamificationBadge,
        *,
        competency_averages: dict[UUID, Decimal],
        overall_verified_avg: Decimal,
        evidences_count: int,
        best_attendance_rate: Decimal,
        self_eval_answers_count: int,
        aligned_diagnostics_count: int,
    ) -> tuple[Decimal, str]:
        """Calcula o percentual de progresso individual (0.00 a 95.00) para uma conquista ainda não desbloqueada."""
        code_upper = badge.code.upper()

        if badge.competency_id is not None and badge.competency_id in competency_averages:
            avg_lvl = competency_averages[badge.competency_id]
            pct = min(
                Decimal("95.00"),
                (avg_lvl * _HUNDRED / Decimal("4.50")).quantize(_QUANT),
            )
            return (
                pct,
                f"Em progresso ({pct}%): nível prático médio atual {avg_lvl}/5.00 na competência vinculada.",
            )

        if "ASSIDUIDADE" in code_upper or "ATTENDANCE" in code_upper:
            pct = min(Decimal("95.00"), max(_ZERO, best_attendance_rate))
            if pct > _ZERO:
                return (
                    pct,
                    f"Em progresso ({pct}%): taxa de presença atual em {best_attendance_rate}%.",
                )
            return _ZERO, "Aguardando registro de presença nas aulas do módulo."

        if "AUTOCONHECIMENTO" in code_upper or "SELF" in code_upper:
            if aligned_diagnostics_count > 0:
                return (
                    Decimal("90.00"),
                    "Quase lá (90.00%): diagnóstico alinhado identificado, aguardando fechamento do ciclo.",
                )
            if self_eval_answers_count > 0:
                return (
                    Decimal("50.00"),
                    "Em progresso (50.00%): autoavaliação enviada, aguardando cruzamento com avaliação docente.",
                )
            return (
                _ZERO,
                "Responda ao questionário de autoavaliação do módulo para iniciar o progresso.",
            )

        if evidences_count > 0 and overall_verified_avg > _ZERO:
            pct = min(
                Decimal("90.00"),
                (overall_verified_avg * _HUNDRED / Decimal("5.00")).quantize(_QUANT),
            )
            return (
                pct,
                f"Em progresso ({pct}%): baseado em {evidences_count} avaliação(ões) prática(s) de oficina.",
            )

        return (
            _ZERO,
            "Conquista disponível: realize as atividades práticas da oficina para progredir.",
        )

    def get_student_badges_overview(
        self,
        params: GamificationBadgesQueryParams,
        *,
        current_user: User,
    ) -> StudentGamificationOverviewResponseSchema:
        """Retorna catálogo de badges cruzado com conquistas do estudante logado, XP, nível atual e regras transparentes (BE-046)."""
        self._repository.ensure_default_catalog_if_empty()

        all_active_badges = self._repository.list_active_badges(
            competency_id=params.competency_id,
        )
        achievements = self._repository.list_student_achievements(current_user.id)
        achievement_by_badge_id: dict[UUID, StudentAchievement] = {
            ach.badge_id: ach for ach in achievements
        }

        # O XP total do estudante considera todas as conquistas desbloqueadas por ele
        total_xp = sum(
            ach.badge.xp_reward
            for ach in achievements
            if ach.badge is not None and ach.badge.is_active
        )
        current_tier, next_tier, xp_to_next, level_progress_pct = (
            compute_skill_level_from_xp(total_xp)
        )

        comp_averages = self._repository.get_student_competency_verified_averages(
            current_user.id
        )
        overall_avg, evidences_count = (
            self._repository.get_student_overall_verified_average_and_count(
                current_user.id
            )
        )
        best_attendance = self._repository.get_student_best_attendance_rate(
            current_user.id
        )
        self_eval_count, aligned_count = (
            self._repository.get_student_self_assessment_progress_stats(
                current_user.id
            )
        )

        badge_items: list[StudentBadgeProgressItemSchema] = []
        unlocked_items: list[StudentBadgeProgressItemSchema] = []
        upcoming_items: list[StudentBadgeProgressItemSchema] = []

        for badge in all_active_badges:
            ach = achievement_by_badge_id.get(badge.id)
            is_unlocked = ach is not None
            comp = badge.competency

            if is_unlocked and ach is not None:
                progress_pct = _HUNDRED
                status_label = f"Conquista desbloqueada (+{badge.xp_reward} XP)"
                unlocked_at_utc = _ensure_utc(ach.unlocked_at)
                origin_ref = ach.origin_reference
            else:
                progress_pct, status_label = self._estimate_locked_badge_progress(
                    badge,
                    competency_averages=comp_averages,
                    overall_verified_avg=overall_avg,
                    evidences_count=evidences_count,
                    best_attendance_rate=best_attendance,
                    self_eval_answers_count=self_eval_count,
                    aligned_diagnostics_count=aligned_count,
                )
                unlocked_at_utc = None
                origin_ref = None

            item = StudentBadgeProgressItemSchema(
                badge_id=badge.id,
                code=badge.code,
                title=badge.title,
                description=badge.description,
                criteria_explanation=badge.criteria_explanation,
                icon_name=badge.icon_name,
                xp_reward=badge.xp_reward,
                competency_id=badge.competency_id,
                competency=(
                    GamificationCompetencySummarySchema(
                        id=comp.id,
                        code=comp.code,
                        title=comp.title,
                        category=comp.category,
                    )
                    if comp is not None
                    else None
                ),
                unlocked=is_unlocked,
                is_unlocked=is_unlocked,
                progress_percentage=progress_pct,
                status_label=status_label,
                unlocked_at=unlocked_at_utc,
                origin_reference=origin_ref,
            )

            if is_unlocked:
                unlocked_items.append(item)
            else:
                upcoming_items.append(item)

            if not params.unlocked_only or is_unlocked:
                badge_items.append(item)

        # Ordena próximas conquistas pelas mais próximas de serem desbloqueadas (maior progress_percentage primeiro)
        upcoming_items.sort(
            key=lambda b: (-b.progress_percentage, b.xp_reward, b.code)
        )

        total_catalog = len(all_active_badges)
        unlocked_count = len(unlocked_items)
        locked_count = len(upcoming_items)
        completion_pct = (
            (Decimal(unlocked_count) * _HUNDRED / Decimal(total_catalog)).quantize(
                _QUANT
            )
            if total_catalog > 0
            else _ZERO
        )

        return StudentGamificationOverviewResponseSchema(
            student_id=current_user.id,
            total_xp=total_xp,
            current_level_number=current_tier.level_number,
            current_level=current_tier.level_key,
            current_level_title=current_tier.level_title,
            next_level=next_tier.level_key if next_tier is not None else None,
            next_level_title=(
                next_tier.level_title if next_tier is not None else None
            ),
            next_level_xp_threshold=(
                next_tier.min_xp if next_tier is not None else None
            ),
            xp_to_next_level=xp_to_next,
            level_progress_percentage=level_progress_pct,
            unlocked_count=unlocked_count,
            locked_count=locked_count,
            total_badges=total_catalog,
            completion_percentage=completion_pct,
            scoring_rule_explanation=GAMIFICATION_SCORING_RULE_EXPLANATION,
            ethical_privacy_note=GAMIFICATION_ETHICAL_PRIVACY_NOTE,
            level_tiers=list(SKILL_LEVEL_TIERS),
            badges=badge_items,
            unlocked_badges=unlocked_items,
            upcoming_badges=upcoming_items,
        )

    def evaluate_student_gamification(
        self,
        student_id: UUID,
        enrollment_id: UUID | None = None,
        *,
        task: PracticalTask | None = None,
        submission: TaskSubmission | None = None,
        module_id: UUID | None = None,
        module_name: str | None = None,
        final_grade: Decimal | None = None,
    ) -> GamificationEvaluationResultSchema:
        """Executa a avaliação determinística de critérios objetivos de gamification_badges, concede XP, calcula evolução de nível e grava marcos na linha do tempo (BE-047)."""
        self._repository.ensure_default_catalog_if_empty()

        effective_enrollment_id = enrollment_id
        if effective_enrollment_id is None:
            active_enr = self._repository.get_active_enrollment_by_student(
                student_id
            )
            if active_enr is not None:
                effective_enrollment_id = active_enr.id

        existing_achievements = self._repository.list_student_achievements(
            student_id
        )
        unlocked_badge_ids = {ach.badge_id for ach in existing_achievements}

        previous_xp = sum(
            ach.badge.xp_reward
            for ach in existing_achievements
            if ach.badge is not None and ach.badge.is_active
        )
        previous_tier, _, _, _ = compute_skill_level_from_xp(previous_xp)

        # 1. Coleta métricas consolidadas do estudante
        comp_averages = self._repository.get_student_competency_verified_averages(
            student_id
        )
        max_score, max_rubric_lvl = (
            self._repository.get_student_submissions_stats(student_id)
        )
        safety_avg, safety_count = (
            self._repository.get_student_safety_verified_stats(student_id)
        )
        metrology_max = self._repository.get_student_metrology_max_verified_level(
            student_id
        )
        lathe_max = self._repository.get_student_lathe_max_achieved_level(
            student_id
        )
        best_attendance = self._repository.get_student_best_attendance_rate(
            student_id
        )
        _, aligned_count = (
            self._repository.get_student_self_assessment_progress_stats(
                student_id
            )
        )

        # Atualiza métricas pontuais caso a entrega prática atual tenha acabado de ser avaliada
        if submission is not None:
            if submission.final_task_score is not None:
                max_score = (
                    max(max_score, submission.final_task_score)
                    if max_score is not None
                    else submission.final_task_score
                )
            for ev in getattr(submission, "evaluations", []):
                max_rubric_lvl = (
                    max(max_rubric_lvl, ev.achieved_level)
                    if max_rubric_lvl is not None
                    else ev.achieved_level
                )
                c_name = (
                    ev.criterion.criterion_name or ""
                    if ev.criterion
                    else ""
                ).lower()
                c_title = (
                    ev.criterion.competency.title or ""
                    if ev.criterion and ev.criterion.competency
                    else ""
                ).lower()
                if (
                    "torno" in c_name
                    or "tornearia" in c_name
                    or "torno" in c_title
                    or "usinagem" in c_title
                ):
                    lathe_max = max(lathe_max, ev.achieved_level)

            for se in getattr(submission, "skill_evidences", []):
                c = se.competency
                if c is not None:
                    comp_averages[c.id] = max(
                        comp_averages.get(c.id, Decimal("0.00")),
                        se.verified_level,
                    )
                    c_title_low = c.title.lower()
                    if (
                        any(
                            k in c_title_low
                            for k in [
                                "metrologia",
                                "micrômetro",
                                "micrometro",
                                "medição",
                                "medicao",
                            ]
                        )
                        or "MET" in c.code
                    ):
                        metrology_max = max(metrology_max, se.verified_level)
                    if c.category == CompetencyCategory.SAFETY:
                        safety_avg = max(safety_avg, se.verified_level)
                        safety_count = max(safety_count, 1)

        all_active_badges = self._repository.list_active_badges()
        newly_unlocked_infos: list[GamificationUnlockedBadgeInfo] = []
        milestones_created_count = 0
        now = datetime.now(timezone.utc)
        effective_module_id = module_id or (task.module_id if task else None)

        # 2. Avaliação determinística e idempotente de cada conquista
        for badge in all_active_badges:
            if badge.id in unlocked_badge_ids:
                continue  # Idempotência estrita: nunca concede duas vezes a mesma badge ao mesmo aluno

            meets_criteria = False
            origin_ref = ""
            code_upper = badge.code.upper()

            if "METROLOGIA" in code_upper or "MICROMETRO" in code_upper:
                # Regra: nível verificado >= 4.50 nas atividades de Metrologia Dimensional
                if (
                    badge.competency_id is not None
                    and comp_averages.get(badge.competency_id, Decimal("0.00"))
                    >= Decimal("4.50")
                ) or metrology_max >= Decimal("4.50"):
                    meets_criteria = True
                    task_label = (
                        task.title
                        if task is not None
                        else "Metrologia Dimensional"
                    )
                    origin_ref = f"Oficina de Metrologia: {task_label} (nível verificado >= 4.50)"

            elif "PAQUIMETRO" in code_upper or "PRECISAO" in code_upper:
                # Regra: ao menos 1 entrega prática com nota >= 9.00 ou nível de rubrica >= 4
                if (max_score is not None and max_score >= Decimal("9.00")) or (
                    max_rubric_lvl is not None and max_rubric_lvl >= 4
                ):
                    meets_criteria = True
                    task_label = (
                        task.title
                        if task is not None
                        else "Controle Dimensional H7"
                    )
                    score_info = (
                        f"nota {max_score}"
                        if max_score is not None
                        else f"nível de rubrica {max_rubric_lvl}"
                    )
                    origin_ref = f"Controle dimensional aprovado em {task_label} ({score_info})"

            elif "TORNEARIA" in code_upper or "TORNO" in code_upper:
                # Regra: avaliação docente nível 5 nos critérios de acabamento/tolerância em tornearia
                if lathe_max >= 5:
                    meets_criteria = True
                    task_label = (
                        task.title
                        if task is not None
                        else "Tornearia Cilíndrica"
                    )
                    origin_ref = f"Usinagem em {task_label} com nível 5 (Excelente) em acabamento"

            elif "SEGURANCA" in code_upper or "NR12" in code_upper:
                # Regra: nível verificado >= 4.00 em competências da categoria SAFETY sem ocorrências críticas
                if safety_avg >= Decimal("4.00") and safety_count >= 1:
                    meets_criteria = True
                    origin_ref = f"Segurança Operacional NR-12 & 5S: nível médio verificado {safety_avg}/5.00"

            elif "ASSIDUIDADE" in code_upper or "ATTENDANCE" in code_upper:
                # Regra: 100% de presença efetiva
                if best_attendance >= Decimal("100.00"):
                    meets_criteria = True
                    origin_ref = "Assiduidade de Aço: 100% de presença efetiva registrada nas aulas"

            elif "AUTOCONHECIMENTO" in code_upper or "SELF" in code_upper:
                # Regra: diagnóstico ALIGNED confirmado frente à avaliação docente
                if aligned_count >= 1:
                    meets_criteria = True
                    origin_ref = "Calibração Metacognitiva: diagnóstico discente-docente ALIGNED confirmado"

            elif badge.competency_id is not None:
                # Badge customizada vinculada a uma competência específica
                if (
                    comp_averages.get(badge.competency_id, Decimal("0.00"))
                    >= Decimal("4.50")
                ):
                    meets_criteria = True
                    comp_title = (
                        badge.competency.title
                        if badge.competency is not None
                        else "Competência Técnica"
                    )
                    origin_ref = f"Domínio prático comprovado na competência {comp_title} (nível >= 4.50)"

            if meets_criteria and effective_enrollment_id is not None:
                normalized_origin = origin_ref.strip()[:150]
                achievement = StudentAchievement(
                    id=uuid4(),
                    student_id=student_id,
                    enrollment_id=effective_enrollment_id,
                    badge_id=badge.id,
                    unlocked_at=now,
                    origin_reference=normalized_origin,
                )
                self._repository.save_achievement(achievement)
                unlocked_badge_ids.add(badge.id)
                newly_unlocked_infos.append(
                    GamificationUnlockedBadgeInfo(
                        badge_id=badge.id,
                        code=badge.code,
                        title=badge.title,
                        xp_reward=badge.xp_reward,
                        origin_reference=normalized_origin,
                    )
                )

                # Registra marco na linha do tempo do estudante (DB-039)
                milestone_type = (
                    MilestoneType.PERFECT_ATTENDANCE
                    if "ASSIDUIDADE" in code_upper
                    else MilestoneType.SKILL_LEVEL_UP
                )
                if not self._repository.has_milestone(
                    student_id=student_id,
                    milestone_type=milestone_type,
                    badge_code=badge.code,
                ):
                    milestone = StudentMilestoneHistory(
                        id=uuid4(),
                        student_id=student_id,
                        enrollment_id=effective_enrollment_id,
                        module_id=effective_module_id,
                        milestone_type=milestone_type,
                        title=f"Conquista Desbloqueada: {badge.title}"[:150],
                        description=f"Ganhou +{badge.xp_reward} XP. {badge.criteria_explanation}",
                        milestone_metadata={
                            "badge_id": str(badge.id),
                            "badge_code": badge.code,
                            "xp_reward": badge.xp_reward,
                            "origin_reference": normalized_origin,
                        },
                        achieved_at=now,
                    )
                    self._repository.save_milestone(milestone)
                    milestones_created_count += 1

        # 3. Cálculo de XP acumulado e checagem de evolução de nível (Level Up)
        xp_awarded = sum(b.xp_reward for b in newly_unlocked_infos)
        total_xp = previous_xp + xp_awarded
        new_tier, _, _, _ = compute_skill_level_from_xp(total_xp)
        leveled_up = new_tier.level_number > previous_tier.level_number

        if leveled_up and effective_enrollment_id is not None:
            if not self._repository.has_milestone(
                student_id=student_id,
                milestone_type=MilestoneType.SKILL_LEVEL_UP,
                new_level=new_tier.level_key.value,
            ):
                level_milestone = StudentMilestoneHistory(
                    id=uuid4(),
                    student_id=student_id,
                    enrollment_id=effective_enrollment_id,
                    module_id=effective_module_id,
                    milestone_type=MilestoneType.SKILL_LEVEL_UP,
                    title=f"Evolução de Nível: {new_tier.level_title}"[:150],
                    description=(
                        f"Parabéns! O estudante acumulou {total_xp} XP e evoluiu para o "
                        f"{new_tier.level_title}. {new_tier.description}"
                    ),
                    milestone_metadata={
                        "previous_level": previous_tier.level_key.value,
                        "new_level": new_tier.level_key.value,
                        "level_number": new_tier.level_number,
                        "total_xp": total_xp,
                    },
                    achieved_at=now,
                )
                self._repository.save_milestone(level_milestone)
                milestones_created_count += 1

        # 4. Registro de marco de conclusão de módulo acadêmico (BE-028 / DB-039)
        if (
            module_id is not None
            and final_grade is not None
            and final_grade >= Decimal("6.00")
            and effective_enrollment_id is not None
        ):
            if not self._repository.has_milestone(
                student_id=student_id,
                milestone_type=MilestoneType.MODULE_COMPLETED,
                module_id=module_id,
            ):
                module_milestone = StudentMilestoneHistory(
                    id=uuid4(),
                    student_id=student_id,
                    enrollment_id=effective_enrollment_id,
                    module_id=module_id,
                    milestone_type=MilestoneType.MODULE_COMPLETED,
                    title=f"Módulo Concluído: {module_name or 'Módulo Técnico'}"[:150],
                    description=(
                        f"Conclusão com aproveitamento no módulo {module_name or 'técnico'} "
                        f"com média final {final_grade:.2f}."
                    ),
                    milestone_metadata={
                        "module_id": str(module_id),
                        "module_name": module_name,
                        "final_grade": float(final_grade),
                    },
                    achieved_at=now,
                )
                self._repository.save_milestone(module_milestone)
                milestones_created_count += 1

        if newly_unlocked_infos or milestones_created_count > 0:
            self._repository.commit()

        return GamificationEvaluationResultSchema(
            student_id=student_id,
            enrollment_id=effective_enrollment_id or uuid4(),
            unlocked_badges=newly_unlocked_infos,
            xp_awarded=xp_awarded,
            previous_xp=previous_xp,
            total_xp=total_xp,
            previous_level=previous_tier.level_key,
            current_level=new_tier.level_key,
            leveled_up=leveled_up,
            new_level_title=new_tier.level_title if leveled_up else None,
            milestones_created=milestones_created_count,
            evaluated_at=now,
        )

    def evaluate_after_practical_evaluation(
        self,
        *,
        student_id: UUID,
        enrollment_id: UUID,
        task: PracticalTask,
        submission: TaskSubmission,
    ) -> GamificationEvaluationResultSchema:
        """Acionado após avaliação de tarefa prática por rubricas docentes (BE-025 / BE-047)."""
        return self.evaluate_student_gamification(
            student_id=student_id,
            enrollment_id=enrollment_id,
            task=task,
            submission=submission,
            module_id=task.module_id,
        )

    def evaluate_after_module_closing(
        self,
        *,
        student_id: UUID,
        enrollment_id: UUID,
        module_id: UUID,
        module_name: str | None = None,
        final_grade: Decimal | None = None,
    ) -> GamificationEvaluationResultSchema:
        """Acionado após fechamento de módulo e cálculo de médias (BE-028 / BE-047)."""
        return self.evaluate_student_gamification(
            student_id=student_id,
            enrollment_id=enrollment_id,
            module_id=module_id,
            module_name=module_name,
            final_grade=final_grade,
        )

    def evaluate_after_class_module_closing(
        self,
        *,
        class_id: UUID,
        student_reports: list[Any],
    ) -> list[GamificationEvaluationResultSchema]:
        """Avalia em lote todos os estudantes da turma após o fechamento de médias (BE-028 / BE-047)."""
        results: list[GamificationEvaluationResultSchema] = []
        for report in student_reports:
            student_id = report.student_id
            enrollment_id = getattr(report, "enrollment_id", None)
            if enrollment_id is None:
                enr = self._repository.get_active_enrollment_by_student(
                    student_id,
                    class_id=class_id,
                )
                enrollment_id = enr.id if enr is not None else None

            if enrollment_id is None:
                continue

            for mod in getattr(report, "modules", []):
                mod_title = getattr(
                    mod, "module_title", getattr(mod, "module_name", None)
                )
                mod_score = getattr(
                    mod, "module_average", getattr(mod, "final_score", None)
                )
                res = self.evaluate_after_module_closing(
                    student_id=student_id,
                    enrollment_id=enrollment_id,
                    module_id=mod.module_id,
                    module_name=mod_title,
                    final_grade=mod_score,
                )
                results.append(res)
        return results


def get_gamification_service(
    repository: GamificationRepositoryDep,
) -> GamificationService:
    """Provedor de injeção de dependência para GamificationService."""
    return GamificationService(repository=repository)


GamificationServiceDep = Annotated[
    GamificationService,
    Depends(get_gamification_service),
]

__all__ = [
    "GamificationService",
    "GamificationServiceDep",
    "SKILL_LEVEL_TIERS",
    "compute_skill_level_from_xp",
    "get_gamification_service",
]
