"""Serviço de Exportação de Relatórios Consolidados de Desempenho em CSV/JSON (BE-049)."""

from collections.abc import Iterator, Sequence
import csv
from decimal import Decimal
import io
import re
from typing import Annotated, Any, Final

from fastapi import Depends

from app.models.user import User
from app.schemas.dashboard import (
    TeacherClassDashboardQueryParams,
    TeacherClassDashboardResponseSchema,
)
from app.schemas.report import (
    PerformanceReportFiltersSchema,
    PerformanceReportJsonResponseSchema,
    PerformanceReportQueryParams,
    ReportExportFormat,
)
from app.services.dashboard_service import DashboardService, DashboardServiceDep

_REPORT_TITLE: Final[str] = "Relatório Consolidado de Desempenho da Turma"
_UTF8_BOM_BYTES: Final[bytes] = b"\xef\xbb\xbf"
_FILENAME_SANITIZE_PATTERN: Final[re.Pattern[str]] = re.compile(r"[^A-Za-z0-9._-]+")


def _format_cell(value: Any) -> str:
    """Converte valores de domínio para representação textual padronizada em CSV."""
    if value is None:
        return ""
    if isinstance(value, bool):
        return "Sim" if value else "Não"
    if isinstance(value, Decimal):
        return f"{value:.2f}"
    if hasattr(value, "value"):
        return str(value.value)
    return str(value)


def _encode_csv_row(
    row: Sequence[Any],
    *,
    include_bom: bool = False,
) -> bytes:
    """Serializa uma única linha CSV via módulo nativo csv e codifica em UTF-8 (com BOM opcional)."""
    buffer = io.StringIO()
    writer = csv.writer(buffer, delimiter=",", lineterminator="\r\n")
    writer.writerow([_format_cell(cell) for cell in row])
    payload = buffer.getvalue().encode("utf-8")
    if include_bom:
        return _UTF8_BOM_BYTES + payload
    return payload


class ReportService:
    """Serviço responsável por consolidar e exportar relatórios de desempenho da turma."""

    def __init__(self, dashboard_service: DashboardService) -> None:
        self._dashboard_service = dashboard_service

    def get_consolidated_dashboard(
        self,
        params: PerformanceReportQueryParams,
        *,
        current_user: User,
    ) -> TeacherClassDashboardResponseSchema:
        """Obtém os dados consolidados da turma via vw_student_360_performance (sem notas privadas)."""
        dashboard_params = TeacherClassDashboardQueryParams(
            subject_id=params.subject_id,
            module_id=params.module_id,
        )
        return self._dashboard_service.get_teacher_class_dashboard(
            params.class_id,
            dashboard_params,
            current_user=current_user,
        )

    @staticmethod
    def build_json_report(
        dashboard: TeacherClassDashboardResponseSchema,
        *,
        params: PerformanceReportQueryParams,
    ) -> PerformanceReportJsonResponseSchema:
        """Monta o payload JSON estruturado do relatório consolidado da turma."""
        return PerformanceReportJsonResponseSchema(
            report_title=_REPORT_TITLE,
            generated_at=dashboard.generated_at,
            filters=PerformanceReportFiltersSchema(
                class_id=params.class_id,
                subject_id=params.subject_id,
                module_id=params.module_id,
                format=params.format,
            ),
            class_id=dashboard.class_id,
            class_code=dashboard.academic_class.code,
            academic_period=dashboard.academic_class.period,
            course_code=dashboard.course_code,
            course_name=dashboard.course_name,
            kpis=dashboard.kpis,
            modules_distribution=dashboard.modules_distribution,
            students=dashboard.students,
        )

    @staticmethod
    def build_export_filename(
        dashboard: TeacherClassDashboardResponseSchema,
        *,
        export_format: ReportExportFormat,
    ) -> str:
        """Gera nome de arquivo seguro para o cabeçalho Content-Disposition."""
        safe_code = _FILENAME_SANITIZE_PATTERN.sub(
            "_", dashboard.academic_class.code.strip()
        ).strip("_")
        if not safe_code:
            safe_code = str(dashboard.class_id)
        timestamp_tag = dashboard.generated_at.strftime("%Y%m%d_%H%M%S")
        return f"relatorio_desempenho_{safe_code}_{timestamp_tag}.{export_format.value}"

    @staticmethod
    def stream_performance_csv(
        dashboard: TeacherClassDashboardResponseSchema,
        *,
        params: PerformanceReportQueryParams,
    ) -> Iterator[bytes]:
        """Gera o relatório consolidado em streaming CSV (UTF-8 com BOM para Excel)."""
        kpis = dashboard.kpis

        # 1. Cabeçalho institucional e KPIs consolidados da turma (primeiro chunk com BOM UTF-8)
        yield _encode_csv_row(
            ["RELATÓRIO CONSOLIDADO DE DESEMPENHO DA TURMA"],
            include_bom=True,
        )
        yield _encode_csv_row(
            [
                "Turma",
                dashboard.academic_class.code,
                "Período Letivo",
                dashboard.academic_class.period,
                "Curso",
                f"{dashboard.course_code} - {dashboard.course_name}",
                "Gerado em (UTC)",
                dashboard.generated_at.isoformat(),
            ]
        )
        yield _encode_csv_row(
            [
                "Filtro Disciplina (UUID)",
                str(params.subject_id) if params.subject_id else "Todas",
                "Filtro Módulo (UUID)",
                str(params.module_id) if params.module_id else "Todos",
            ]
        )
        yield _encode_csv_row([])

        yield _encode_csv_row(["INDICADORES GERAIS DA TURMA"])
        yield _encode_csv_row(
            [
                "Total de Alunos",
                "Média Geral da Turma",
                "Frequência Média (%)",
                "Entregas no Prazo (%)",
                "Entregas Concluídas (%)",
                "Alunos em Risco",
                "Alunos em Risco Crítico",
                "Alertas Ativos",
            ]
        )
        yield _encode_csv_row(
            [
                kpis.total_students,
                kpis.class_average_grade,
                kpis.average_attendance_rate,
                kpis.on_time_tasks_percentage,
                kpis.completed_tasks_percentage,
                kpis.at_risk_students_count,
                kpis.critical_students_count,
                kpis.active_alerts_count,
            ]
        )
        yield _encode_csv_row([])

        # 2. Evolução por módulo prático
        yield _encode_csv_row(["EVOLUÇÃO POR MÓDULO"])
        yield _encode_csv_row(
            [
                "Código Disciplina",
                "Disciplina",
                "Ordem",
                "Módulo",
                "Carga Prática (h)",
                "Nota de Corte",
                "Média do Módulo",
                "Mediana do Módulo",
                "Frequência Média (%)",
                "Conclusão de Tarefas (%)",
                "Entregas no Prazo (%)",
                "Nível Médio de Habilidade",
                "Alunos em Risco no Módulo",
            ]
        )
        for mod in dashboard.modules_distribution:
            yield _encode_csv_row(
                [
                    mod.subject_code,
                    mod.subject_name,
                    mod.order_index,
                    mod.module_title,
                    mod.practical_hours,
                    mod.passing_score,
                    mod.average_grade,
                    mod.median_grade,
                    mod.average_attendance_rate,
                    mod.completion_rate,
                    mod.on_time_completion_rate,
                    mod.average_skill_level,
                    mod.at_risk_students_count,
                ]
            )
        yield _encode_csv_row([])

        # 3. Desempenho individual consolidado dos estudantes (sem observações confidenciais)
        yield _encode_csv_row(["DESEMPENHO CONSOLIDADO DOS ESTUDANTES"])
        yield _encode_csv_row(
            [
                "Matrícula",
                "Nome Completo",
                "E-mail Institucional",
                "Status da Matrícula",
                "Média Geral",
                "Frequência (%)",
                "Tarefas Atribuídas",
                "Tarefas Concluídas",
                "Tarefas Pendentes",
                "Tarefas em Atraso",
                "Entregas no Prazo (%)",
                "Alertas Ativos",
                "Situação Acadêmica",
                "Nível de Risco",
                "Em Risco",
            ]
        )
        for student in dashboard.students:
            yield _encode_csv_row(
                [
                    student.registration_number,
                    student.student_full_name,
                    student.student_email,
                    student.enrollment_status,
                    student.overall_average,
                    student.attendance_percentage,
                    student.total_tasks_count,
                    student.completed_tasks_count,
                    student.pending_tasks_count,
                    student.late_tasks_count,
                    student.on_time_tasks_percentage,
                    student.active_alerts_count,
                    student.standing_status,
                    student.risk_level,
                    student.is_at_risk,
                ]
            )

    @staticmethod
    def stream_performance_json(
        report: PerformanceReportJsonResponseSchema,
    ) -> Iterator[bytes]:
        """Gera o relatório consolidado em streaming JSON UTF-8."""
        yield report.model_dump_json(indent=2).encode("utf-8")


def get_report_service(dashboard_service: DashboardServiceDep) -> ReportService:
    """Provedor de injeção de dependência para ReportService."""
    return ReportService(dashboard_service=dashboard_service)


ReportServiceDep = Annotated[ReportService, Depends(get_report_service)]

__all__ = [
    "ReportService",
    "ReportServiceDep",
    "get_report_service",
]
