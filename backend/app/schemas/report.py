"""Schemas Pydantic v2 para Exportação de Relatórios Consolidados de Desempenho (BE-049)."""

from datetime import datetime
from enum import StrEnum
from typing import Annotated
from uuid import UUID

from fastapi import Query
from pydantic import Field

from app.schemas.base import BaseResponseSchema, StrictRequestSchema
from app.schemas.dashboard import (
    DashboardStudent360SummaryItemSchema,
    ModuleDashboardPerformanceSchema,
    TeacherDashboardKpisSchema,
)


class ReportExportFormat(StrEnum):
    """Formatos suportados para exportação do relatório de desempenho (BE-049)."""

    CSV = "csv"
    JSON = "json"


class PerformanceReportQueryParams(StrictRequestSchema):
    """Parâmetros de consulta e filtragem para GET /api/v1/reports/performance."""

    class_id: UUID = Field(
        description="Identificador UUID obrigatório da turma acadêmica para consolidação do relatório",
    )
    subject_id: UUID | None = Field(
        default=None,
        description="Filtro opcional pelo UUID da disciplina técnica",
    )
    module_id: UUID | None = Field(
        default=None,
        description="Filtro opcional pelo UUID do módulo de aprendizagem prática",
    )
    format: ReportExportFormat = Field(
        default=ReportExportFormat.CSV,
        description="Formato de exportação do relatório ('csv' ou 'json')",
        examples=["csv"],
    )


type PerformanceReportParamsDep = Annotated[
    PerformanceReportQueryParams,
    Query(),
]


class PerformanceReportFiltersSchema(BaseResponseSchema):
    """Espelho dos filtros aplicados na geração do relatório de desempenho."""

    class_id: UUID = Field(description="UUID da turma acadêmica filtrada")
    subject_id: UUID | None = Field(
        default=None,
        description="UUID da disciplina técnica filtrada (se informado)",
    )
    module_id: UUID | None = Field(
        default=None,
        description="UUID do módulo prático filtrado (se informado)",
    )
    format: ReportExportFormat = Field(
        description="Formato solicitado para a exportação",
    )


class PerformanceReportJsonResponseSchema(BaseResponseSchema):
    """Contrato JSON estruturado para exportação do relatório consolidado da turma."""

    report_title: str = Field(
        description="Título institucional do relatório consolidado",
        examples=["Relatório Consolidado de Desempenho da Turma"],
    )
    generated_at: datetime = Field(
        description="Data e hora UTC de geração do relatório",
    )
    filters: PerformanceReportFiltersSchema = Field(
        description="Filtros aplicados na geração do relatório",
    )
    class_id: UUID = Field(description="Identificador UUID da turma acadêmica")
    class_code: str = Field(description="Código institucional da turma")
    academic_period: str = Field(description="Período letivo da turma")
    course_code: str = Field(description="Código do curso técnico")
    course_name: str = Field(description="Nome oficial do curso técnico")
    kpis: TeacherDashboardKpisSchema = Field(
        description="Indicadores globais consolidados da turma",
    )
    modules_distribution: list[ModuleDashboardPerformanceSchema] = Field(
        default_factory=list,
        description="Evolução de desempenho, notas e assiduidade por módulo prático",
    )
    students: list[DashboardStudent360SummaryItemSchema] = Field(
        default_factory=list,
        description="Desempenho consolidado dos estudantes via vw_student_360_performance",
    )


__all__ = [
    "PerformanceReportFiltersSchema",
    "PerformanceReportJsonResponseSchema",
    "PerformanceReportParamsDep",
    "PerformanceReportQueryParams",
    "ReportExportFormat",
]
