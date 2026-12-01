"""Repositório SQLAlchemy 2.0 para registro e consulta imutável de logs de auditoria (BE-048 / DB-009)."""

from datetime import datetime
from typing import Annotated, Any
from uuid import UUID

from fastapi import Depends
from fastapi.encoders import jsonable_encoder
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.core.database import DbSessionDep
from app.models.audit_log import AuditLog


class AuditRepository:
    """Repositório SQLAlchemy 2.0 responsável por persistir e consultar eventos em audit_logs."""

    def __init__(self, session: Session) -> None:
        self._session = session

    @property
    def session(self) -> Session:
        """Retorna a sessão SQLAlchemy ativa."""
        return self._session

    @staticmethod
    def _encode_json_payload(payload: dict[str, Any] | None) -> dict[str, Any] | None:
        """Serializa tipos Python (UUID, Decimal, date, Enum) em dicionário JSON compatível."""
        if payload is None:
            return None
        encoded: dict[str, Any] = jsonable_encoder(payload)
        return encoded

    def create_log(
        self,
        *,
        user_id: UUID | None,
        action: str,
        entity: str,
        entity_id: str,
        old_values: dict[str, Any] | None = None,
        new_values: dict[str, Any] | None = None,
        ip_address: str | None = None,
        commit: bool = False,
    ) -> AuditLog:
        """Registra um evento de auditoria com opção de flush ou commit direto."""
        audit_entry = AuditLog(
            user_id=user_id,
            action=action,
            entity=entity,
            entity_id=entity_id,
            old_values=self._encode_json_payload(old_values),
            new_values=self._encode_json_payload(new_values),
            ip_address=ip_address,
        )
        self._session.add(audit_entry)
        self._session.flush()
        if commit:
            self._session.commit()
            self._session.refresh(audit_entry)
        return audit_entry

    def list_logs(
        self,
        *,
        entity: str | None = None,
        start_date: datetime | None = None,
        end_date: datetime | None = None,
        page: int = 1,
        page_size: int = 20,
    ) -> tuple[list[AuditLog], int]:
        """Consulta paginada de audit_logs com filtros opcionais por entidade e período.

        Args:
            entity: Filtra por nome de entidade (correspondência exata, case-insensitive).
            start_date: Limite inferior do intervalo de ``created_at`` (UTC).
            end_date: Limite superior do intervalo de ``created_at`` (UTC).
            page: Número da página (inicia em 1).
            page_size: Quantidade de itens por página.

        Returns:
            Tupla ``(lista de AuditLog, total de registros)``.
        """
        offset = (page - 1) * page_size

        base_stmt = select(AuditLog)

        if entity is not None and entity.strip():
            base_stmt = base_stmt.where(
                func.lower(AuditLog.entity) == entity.strip().lower()
            )
        if start_date is not None:
            base_stmt = base_stmt.where(AuditLog.created_at >= start_date)
        if end_date is not None:
            base_stmt = base_stmt.where(AuditLog.created_at <= end_date)

        # Contagem total antes de paginar
        count_stmt = select(func.count()).select_from(base_stmt.subquery())
        total: int = self._session.execute(count_stmt).scalar_one()

        # Dados paginados, ordenados por mais recente primeiro
        data_stmt = (
            base_stmt.order_by(AuditLog.created_at.desc())
            .offset(offset)
            .limit(page_size)
        )
        logs: list[AuditLog] = list(self._session.execute(data_stmt).scalars().all())

        return logs, total


def get_audit_repository(session: DbSessionDep) -> AuditRepository:
    """Provedor de injeção de dependência para AuditRepository."""
    return AuditRepository(session=session)


AuditRepositoryDep = Annotated[AuditRepository, Depends(get_audit_repository)]

__all__ = [
    "AuditRepository",
    "AuditRepositoryDep",
    "get_audit_repository",
]
