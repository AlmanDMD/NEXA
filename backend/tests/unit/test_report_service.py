"""Testes unitários para o serviço de exportação de relatórios (ReportService - BE-049)."""

from datetime import date, datetime, timezone
from decimal import Decimal
from uuid import uuid4

from app.schemas.dashboard import (
    DashboardStudent360SummaryItemSchema,
    ModuleDashboardPerformanceSchema,
    TeacherClassDashboardResponseSchema,
    TeacherDashboardKpisSchema,
)
from app.schemas.enrollment import EnrollmentClassSummarySchema
from app.schemas.enums import (
    AcademicStandingStatus,
    ClassStatus,
    EnrollmentStatus,
    RiskLevel,
    Shift,
)
from app.schemas.report import PerformanceReportQueryParams, ReportExportFormat
from app.services.report_service import ReportService


def _build_sample_dashboard() -> TeacherClassDashboardResponseSchema:
    class_id = uuid4()
    course_id = uuid4()
    return TeacherClassDashboardResponseSchema(
        class_id=class_id,
        academic_class=EnrollmentClassSummarySchema(
            id=class_id,
            course_id=course_id,
            code="MEC-2026-1T",
            period="2026.1",
            shift=Shift.MORNING,
            max_students=30,
            status=ClassStatus.ACTIVE,
            start_date=date(2026, 2, 1),
            end_date=date(2026, 12, 15),
        ),
        course_code="TEC-MEC-01",
        course_name="Técnico em Mecânica Industrial",
        generated_at=datetime(2026, 11, 28, 15, 0, 0, tzinfo=timezone.utc),
        kpis=TeacherDashboardKpisSchema(
            total_students=1,
            class_average_grade=Decimal("8.50"),
            average_attendance_rate=Decimal("92.50"),
            on_time_tasks_percentage=Decimal("100.00"),
            completed_tasks_percentage=Decimal("100.00"),
            at_risk_students_count=0,
            critical_students_count=0,
            active_alerts_count=0,
        ),
        modules_distribution=[
            ModuleDashboardPerformanceSchema(
                module_id=uuid4(),
                subject_id=uuid4(),
                subject_code="MEC-DES-01",
                subject_name="Desenho Técnico Mecânico",
                module_title="Leitura e Interpretação de Desenhos",
                order_index=1,
                practical_hours=40,
                passing_score=Decimal("6.00"),
                average_grade=Decimal("8.50"),
                median_grade=Decimal("8.50"),
                average_attendance_rate=Decimal("92.50"),
                completion_rate=Decimal("100.00"),
                on_time_completion_rate=Decimal("100.00"),
                total_tasks_assigned=2,
                completed_tasks_count=2,
                late_tasks_count=0,
                average_skill_level=Decimal("4.25"),
                at_risk_students_count=0,
            )
        ],
        students=[
            DashboardStudent360SummaryItemSchema(
                enrollment_id=uuid4(),
                student_id=uuid4(),
                student_email="joao.silva@senai.br",
                student_full_name="João da Conceição",
                registration_number="SENAI-2026-001",
                avatar_url=None,
                class_id=class_id,
                class_code="MEC-2026-1T",
                class_period="2026.1",
                enrollment_status=EnrollmentStatus.ACTIVE,
                enrollment_date=date(2026, 2, 1),
                overall_average=Decimal("8.50"),
                attendance_percentage=Decimal("92.50"),
                total_tasks_count=2,
                pending_tasks_count=0,
                late_tasks_count=0,
                submitted_tasks_count=0,
                evaluated_tasks_count=2,
                completed_tasks_count=2,
                on_time_completed_tasks_count=2,
                on_time_tasks_percentage=Decimal("100.00"),
                active_alerts_count=0,
                standing_status=AcademicStandingStatus.APPROVED,
                risk_level=RiskLevel.LOW,
                is_at_risk=False,
            )
        ],
    )


class TestReportServiceCsvStreaming:
    """Testes unitários para geração de CSV UTF-8 com BOM e metadados."""

    def test_csv_starts_with_utf8_bom_once_and_preserves_accents(self) -> None:
        dashboard = _build_sample_dashboard()
        params = PerformanceReportQueryParams(
            class_id=dashboard.class_id,
            format=ReportExportFormat.CSV,
        )

        raw_bytes = b"".join(
            ReportService.stream_performance_csv(dashboard, params=params)
        )

        # Deve iniciar exatamente com o BOM UTF-8 (EF BB BF) para Excel
        assert raw_bytes.startswith(b"\xef\xbb\xbf")
        # Não deve repetir BOM no meio do arquivo
        assert raw_bytes.count(b"\xef\xbb\xbf") == 1

        decoded = raw_bytes.decode("utf-8-sig")
        assert "RELATÓRIO CONSOLIDADO DE DESEMPENHO DA TURMA" in decoded
        assert "Técnico em Mecânica Industrial" in decoded
        assert "João da Conceição" in decoded
        assert "Desenho Técnico Mecânico" in decoded
        assert "SENAI-2026-001" in decoded
        assert "8.50" in decoded
        assert "92.50" in decoded
        assert "APPROVED" in decoded

    def test_build_export_filename_sanitizes_class_code(self) -> None:
        dashboard = _build_sample_dashboard()
        csv_name = ReportService.build_export_filename(
            dashboard,
            export_format=ReportExportFormat.CSV,
        )
        json_name = ReportService.build_export_filename(
            dashboard,
            export_format=ReportExportFormat.JSON,
        )

        assert csv_name.startswith("relatorio_desempenho_MEC-2026-1T_")
        assert csv_name.endswith(".csv")
        assert json_name.endswith(".json")

    def test_build_json_report_preserves_consolidated_metrics(self) -> None:
        dashboard = _build_sample_dashboard()
        params = PerformanceReportQueryParams(
            class_id=dashboard.class_id,
            format=ReportExportFormat.JSON,
        )

        report = ReportService.build_json_report(dashboard, params=params)
        assert report.class_id == dashboard.class_id
        assert report.class_code == "MEC-2026-1T"
        assert report.kpis.total_students == 1
        assert len(report.modules_distribution) == 1
        assert len(report.students) == 1
        assert report.students[0].student_full_name == "João da Conceição"
