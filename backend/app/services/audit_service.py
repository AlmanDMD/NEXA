"""Serviço de auditoria centralizada (AuditService) — BE-048.

Responsável por:
- Registrar operações sensíveis em audit_logs (DB-009) com sanitização de campos secretos.
- Consultar logs paginados com filtros por entidade e período (GET /api/v1/admin/audit-logs).
"""

from datetime import datetime
from typing import Annotated, Any, Final
from uuid import UUID

from fastapi import Depends

from app.core.logging import logger
from app.models.audit_log import AuditLog
from app.repositories.audit_repository import AuditRepository, AuditRepositoryDep
from app.schemas.audit_log import AuditLogListQueryParams, AuditLogPaginatedResponseSchema

# ---------------------------------------------------------------------------
# Campos sensíveis que devem ser mascarados antes de persistir em JSON
# ---------------------------------------------------------------------------
_SENSITIVE_FIELDS: Final[frozenset[str]] = frozenset(
    {
        "password",
        "password_hash",
        "hashed_password",
        "plain_password",
        "new_password",
        "old_password",
        "confirm_password",
        "secret",
        "token",
        "access_token",
        "refresh_token",
        "api_key",
        "private_key",
        "client_secret",
        "authorization",
        "credential",
        "credentials",
    }
)

_MASK: Final[str] = "***REDACTED***"


def sanitize_payload(payload: dict[str, Any] | None) -> dict[str, Any] | None:
    """Remove recursivamente campos sensíveis de um payload antes de persistir em audit_logs.

    Aplica mascaramento em profundidade (nested dicts) e nunca lança exceção — em caso de
    tipo inesperado o valor é convertido para string antes de ser retornado intacto.

    Args:
        payload: Dicionário com estado anterior ou novo de uma entidade auditada.

    Returns:
        Novo dicionário com campos sensíveis substituídos por ``_MASK``, ou ``None``.
    """
    if payload is None:
        return None
    if not isinstance(payload, dict):
        return payload  # type: ignore[return-value]

    sanitized: dict[str, Any] = {}
    for key, value in payload.items():
        if isinstance(key, str) and key.lower() in _SENSITIVE_FIELDS:
            sanitized[key] = _MASK
        elif isinstance(value, dict):
            sanitized[key] = sanitize_payload(value)
        elif isinstance(value, list):
            sanitized[key] = [
                sanitize_payload(item) if isinstance(item, dict) else item
                for item in value
            ]
        else:
            sanitized[key] = value
    return sanitized


class AuditService:
    """Serviço de aplicação para registro e consulta estruturada da trilha de auditoria."""

    def __init__(self, repository: AuditRepository) -> None:
        self._repository = repository

    # ------------------------------------------------------------------
    # Escrita — log de ação sensível
    # ------------------------------------------------------------------

    def log_action(
        self,
        *,
        user_id: UUID | None,
        action: str,
        entity: str,
        entity_id: str | UUID,
        old_values: dict[str, Any] | None = None,
        new_values: dict[str, Any] | None = None,
        ip_address: str | None = None,
        commit: bool = False,
    ) -> AuditLog:
        """Grava registro imutável de auditoria com estado anterior e novo sanitizados.

        Sanitiza automaticamente ``old_values`` e ``new_values`` antes de persistir,
        garantindo que senhas e tokens nunca sejam gravados em texto puro.

        Args:
            user_id: UUID do usuário que executou a ação (pode ser ``None`` para sistema).
            action: Verbo da ação executada (ex: ``"enrollment.status_updated"``).
            entity: Nome da entidade afetada (ex: ``"Enrollment"``).
            entity_id: Identificador da instância afetada (string ou UUID).
            old_values: Estado anterior da entidade antes da operação.
            new_values: Estado resultante da entidade após a operação.
            ip_address: Endereço IP do cliente que originou a requisição.
            commit: Se ``True`` realiza commit imediato; caso contrário apenas flush.

        Returns:
            Instância ``AuditLog`` persistida.
        """
        safe_old = sanitize_payload(old_values)
        safe_new = sanitize_payload(new_values)

        audit_entry = self._repository.create_log(
            user_id=user_id,
            action=action,
            entity=entity,
            entity_id=str(entity_id),
            old_values=safe_old,
            new_values=safe_new,
            ip_address=ip_address,
            commit=commit,
        )
        logger.bind(
            audit_id=str(audit_entry.id),
            actor_id=str(user_id) if user_id is not None else None,
            action=audit_entry.action,
            entity=audit_entry.entity,
            entity_id=audit_entry.entity_id,
        ).info("Evento de auditoria registrado em audit_logs.")
        return audit_entry

    # ------------------------------------------------------------------
    # Leitura — listagem paginada e filtrada (admin/coordinator)
    # ------------------------------------------------------------------

    def list_audit_logs(
        self,
        params: AuditLogListQueryParams,
    ) -> AuditLogPaginatedResponseSchema:
        """Consulta paginada de audit_logs filtrada por entidade e/ou intervalo de datas.

        Args:
            params: Parâmetros de consulta validados pelo Pydantic v2 (página, tamanho,
                    filtro de entidade, data de início e data de fim).

        Returns:
            Resposta paginada com lista de ``AuditLogResponseSchema`` e metadados.
        """
        from app.schemas.audit_log import AuditLogPaginatedResponseSchema, AuditLogResponseSchema

        logs, total = self._repository.list_logs(
            entity=params.entity,
            start_date=params.start_date,
            end_date=params.end_date,
            page=params.page,
            page_size=params.page_size,
        )

        items = [AuditLogResponseSchema.model_validate(log) for log in logs]
        return AuditLogPaginatedResponseSchema.create(
            items=items,
            total=total,
            params=params,
        )


def get_audit_service(repository: AuditRepositoryDep) -> AuditService:
    """Provedor de injeção de dependência para AuditService."""
    return AuditService(repository=repository)


AuditServiceDep = Annotated[AuditService, Depends(get_audit_service)]

__all__ = [
    "AuditService",
    "AuditServiceDep",
    "get_audit_service",
    "sanitize_payload",
]
