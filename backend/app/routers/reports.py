"""Router para Exportação de Relatórios Consolidados de Desempenho (EPIC-10 / BE-049)."""

from typing import Annotated

from fastapi import APIRouter, Depends, status
from fastapi.responses import StreamingResponse

from app.core.security import require_role
from app.models.user import User
from app.schemas.enums import UserRole
from app.schemas.report import (
    PerformanceReportJsonResponseSchema,
    PerformanceReportParamsDep,
    ReportExportFormat,
)
from app.services.report_service import ReportServiceDep

router = APIRouter(
    prefix="/api/v1/reports",
    tags=["Reports"],
)


@router.get(
    "/performance",
    status_code=status.HTTP_200_OK,
    response_class=StreamingResponse,
    responses={
        status.HTTP_200_OK: {
            "description": (
                "Relatório consolidado exportado em streaming (CSV UTF-8 com BOM ou JSON estruturado)."
            ),
            "content": {
                "text/csv; charset=utf-8": {},
                "application/json; charset=utf-8": {
                    "schema": PerformanceReportJsonResponseSchema.model_json_schema()
                },
            },
        }
    },
    summary="Exportar relatório consolidado de desempenho da turma (CSV ou JSON)",
    description=(
        "Exporta em streaming os indicadores consolidados da turma (notas, frequência, "
        "entregas práticas e evolução por módulo) utilizando a view vw_student_360_performance "
        "(DB-036) e os índices otimizados (DB-047). Não inclui observações pedagógicas "
        "confidenciais privadas. Acesso restrito a ADMIN, COORDINATOR e TEACHER atribuído à turma."
    ),
)
async def export_performance_report(
    params: PerformanceReportParamsDep,
    report_service: ReportServiceDep,
    current_user: Annotated[
        User,
        Depends(require_role(UserRole.ADMIN, UserRole.COORDINATOR, UserRole.TEACHER)),
    ],
) -> StreamingResponse:
    """Exporta relatório consolidado da turma em CSV (UTF-8 com BOM) ou JSON via StreamingResponse."""
    dashboard = report_service.get_consolidated_dashboard(
        params,
        current_user=current_user,
    )
    filename = report_service.build_export_filename(
        dashboard,
        export_format=params.format,
    )

    if params.format == ReportExportFormat.JSON:
        json_report = report_service.build_json_report(dashboard, params=params)
        return StreamingResponse(
            content=report_service.stream_performance_json(json_report),
            media_type="application/json; charset=utf-8",
            headers={
                "Content-Disposition": f'attachment; filename="{filename}"',
            },
        )

    return StreamingResponse(
        content=report_service.stream_performance_csv(dashboard, params=params),
        media_type="text/csv; charset=utf-8",
        headers={
            "Content-Disposition": f'attachment; filename="{filename}"',
        },
    )


__all__ = ["router"]
