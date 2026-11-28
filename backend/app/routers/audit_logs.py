"""Router administrativo para consulta do log de auditoria de ações sensíveis (BE-048).

Endpoint:
    GET /api/v1/admin/audit-logs — acesso restrito a ADMIN e COORDINATOR.
"""

from fastapi import APIRouter, Depends, status

from app.core.security import require_role
from app.schemas.audit_log import (
    AuditLogListParamsDep,
    AuditLogPaginatedResponseSchema,
)
from app.schemas.enums import UserRole
from app.services.audit_service import AuditServiceDep

router = APIRouter(
    prefix="/api/v1/admin",
    tags=["Audit Logs"],
)


@router.get(
    "/audit-logs",
    response_model=AuditLogPaginatedResponseSchema,
    status_code=status.HTTP_200_OK,
    dependencies=[Depends(require_role(UserRole.ADMIN, UserRole.COORDINATOR))],
    summary="Listar log de auditoria de ações sensíveis com paginação e filtros",
    description=(
        "Retorna registros paginados de **audit_logs** (DB-009) com filtragem opcional "
        "por entidade de domínio e intervalo de datas. Acesso restrito a ADMIN e COORDINATOR. "
        "Campos sensíveis (password, tokens) são mascarados automaticamente antes da persistência."
    ),
)
async def list_audit_logs(
    params: AuditLogListParamsDep,
    audit_service: AuditServiceDep,
) -> AuditLogPaginatedResponseSchema:
    """Consulta paginada de audit_logs filtrada por entidade e/ou período."""
    return audit_service.list_audit_logs(params)


__all__ = ["router"]
