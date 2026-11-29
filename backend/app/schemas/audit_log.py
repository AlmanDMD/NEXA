"""Schemas Pydantic v2 para o módulo de Auditoria (BE-048 / DB-009).

Contém:
- ``AuditLogResponseSchema``: serialização de um registro de audit_log.
- ``AuditLogListQueryParams``: parâmetros de consulta para listagem paginada e filtrada.
- ``AuditLogPaginatedResponseSchema``: envelope de resposta paginada tipado.
"""

from datetime import datetime
from typing import Any
from uuid import UUID

from fastapi import Query
from pydantic import Field, field_validator
from typing import Annotated

from app.schemas.base import (
    BaseResponseSchema,
    PaginatedResponse,
    StrictRequestSchema,
    UUIDResponseMixin,
)


class AuditLogResponseSchema(BaseResponseSchema, UUIDResponseMixin):
    """Schema de serialização de um registro de audit_log retornado pela API."""

    user_id: UUID | None = Field(
        default=None,
        description="UUID do usuário que executou a ação (nulo para operações de sistema)",
    )
    action: str = Field(
        description="Verbo de domínio da ação auditada (ex: 'enrollment.status_updated')",
        examples=["enrollment.status_updated"],
    )
    entity: str = Field(
        description="Nome da entidade de domínio afetada pela ação",
        examples=["Enrollment"],
    )
    entity_id: str = Field(
        description="Identificador único da instância da entidade afetada",
        examples=["550e8400-e29b-41d4-a716-446655440000"],
    )
    old_values: dict[str, Any] | None = Field(
        default=None,
        description="Estado anterior da entidade em JSON (campos sensíveis mascarados)",
    )
    new_values: dict[str, Any] | None = Field(
        default=None,
        description="Estado resultante da entidade em JSON (campos sensíveis mascarados)",
    )
    ip_address: str | None = Field(
        default=None,
        description="Endereço IP do cliente que originou a requisição",
        examples=["192.168.1.100"],
    )
    created_at: datetime = Field(
        description="Carimbo de tempo (UTC) em que o evento foi registrado",
    )


class AuditLogListQueryParams(StrictRequestSchema):
    """Parâmetros de consulta para listagem paginada e filtrada de audit_logs."""

    page: int = Field(
        default=1,
        ge=1,
        description="Número da página (iniciando em 1)",
        examples=[1],
    )
    page_size: int = Field(
        default=20,
        ge=1,
        le=100,
        description="Quantidade máxima de registros por página (1 a 100)",
        examples=[20],
    )
    entity: str | None = Field(
        default=None,
        max_length=100,
        description="Filtra registros por nome de entidade (correspondência exata, case-insensitive)",
        examples=["Enrollment"],
    )
    start_date: datetime | None = Field(
        default=None,
        description="Data/hora de início do intervalo de busca (ISO 8601 UTC)",
        examples=["2026-01-01T00:00:00Z"],
    )
    end_date: datetime | None = Field(
        default=None,
        description="Data/hora de fim do intervalo de busca (ISO 8601 UTC)",
        examples=["2026-12-31T23:59:59Z"],
    )

    @field_validator("entity", mode="before")
    @classmethod
    def _strip_entity(cls, value: Any) -> str | None:
        if value is None:
            return None
        cleaned = str(value).strip()
        return cleaned if cleaned else None

    @property
    def offset(self) -> int:
        """Retorna o deslocamento (OFFSET) calculado para consultas SQLAlchemy."""
        return (self.page - 1) * self.page_size

    @property
    def limit(self) -> int:
        """Retorna o limite (LIMIT) para consultas SQLAlchemy."""
        return self.page_size


type AuditLogListParamsDep = Annotated[AuditLogListQueryParams, Query()]


class AuditLogPaginatedResponseSchema(PaginatedResponse[AuditLogResponseSchema]):
    """Envelope de resposta paginada para listagem de audit_logs."""


__all__ = [
    "AuditLogListParamsDep",
    "AuditLogListQueryParams",
    "AuditLogPaginatedResponseSchema",
    "AuditLogResponseSchema",
]
