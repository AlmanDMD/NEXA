"""Configuração centralizada da especificação OpenAPI 3.x / Swagger UI do projeto NEXA (BE-050)."""

import json
from pathlib import Path
from typing import Any, Final

from fastapi import FastAPI
from fastapi.openapi.utils import get_openapi

OPENAPI_TITLE: Final[str] = "NEXA — Plataforma de Gestão Pedagógica e Acompanhamento 360° (SENAI)"

OPENAPI_SUMMARY: Final[str] = (
    "API RESTful em Python/FastAPI para Gestão Acadêmica, Diário Eletrônico, "
    "Tarefas Práticas, Dashboard 360°, Diagnóstico Explicável, Comunicação Confidencial, "
    "Gamificação e Governança LGPD."
)

OPENAPI_DESCRIPTION: Final[str] = """
API oficial da plataforma **NEXA** (SENAI) consolidando todos os **50 cards de Back-end (BE-001 a BE-050)**
em **Python 3.12+ / FastAPI / Pydantic v2 / SQLAlchemy 2.0**.

### Autenticação e Segurança
- **Access Token (JWT Bearer)**: vida útil de 15 minutos (`Authorization: Bearer <token>`), compatível com o fluxo OAuth2 Password (`/api/v1/auth/login`) no Swagger UI.
- **Refresh Token (HttpOnly Cookie)**: rotação automática de tokens com revogação em caso de reuso (`/api/v1/auth/refresh` e `/api/v1/auth/logout`).
- **Controle de Acesso Baseado em Papéis (RBAC)**:
  - `ADMIN`: administração irrestrita, auditoria e governança.
  - `COORDINATOR`: gestão acadêmica, acompanhamento multidisciplinar e relatórios.
  - `TEACHER`: diário eletrônico, tarefas práticas, diagnósticos e dashboard das turmas atribuídas.
  - `STUDENT`: portal de autonomia, entrega de atividades, autoavaliação, pedidos de ajuda e gamificação.

### Views Analíticas & Governança LGPD
- Consultas de alta performance apoiadas pelas views `vw_student_360_performance`, `vw_module_attendance_risk` e `vw_self_eval_discrepancy`.
- Criptografia de observações pedagógicas restritas (`pedagogical_notes`) e trilha de auditoria imutável (`audit_logs`) com mascaramento automático de segredos.
- Padronização de erros HTTP (`400`, `401`, `403`, `404`, `409`, `422`) via handlers globais.
""".strip()

OPENAPI_TAGS_METADATA: Final[list[dict[str, Any]]] = [
    {
        "name": "Auth",
        "description": (
            "Autenticação JWT, rotação de Refresh Token via cookie HttpOnly, "
            "encerramento de sessão e consulta do usuário autenticado (`/api/v1/auth/me`)."
        ),
    },
    {
        "name": "Academic",
        "description": (
            "Gestão acadêmica de cursos técnicos, turmas, disciplinas, módulos de aprendizagem prática, "
            "competências SENAI, matrículas de estudantes e alocação de docentes."
        ),
    },
    {
        "name": "Diary",
        "description": (
            "Diário eletrônico docente: registro de aulas, chamada em lote, apuração de frequência "
            "(limite legal de 75%) e lançamento/retificação de avaliações formativas e recuperação."
        ),
    },
    {
        "name": "PracticalTasks",
        "description": (
            "Tarefas práticas de oficina/bancada, rubricas e critérios técnicos, listagem de pendências "
            "discentes e avaliação docente com geração automática de evidências de habilidade."
        ),
    },
    {
        "name": "Dashboard",
        "description": (
            "Dashboard Híbrido do Professor, Ficha 360° do Estudante, Motor Explicável de Risco Acadêmico, "
            "resolução e histórico de alertas e Portal de Autonomia do Aluno."
        ),
    },
    {
        "name": "Diagnostics",
        "description": (
            "Formulários de autoavaliação de competências, submissão discente, Motor de Cruzamento "
            "Diagnóstico Explicável e mapa comparativo de discrepâncias."
        ),
    },
    {
        "name": "Communication",
        "description": (
            "Mural de comunicados da turma, canal confidencial de pedidos de ajuda pedagógica "
            "e observações pedagógicas restritas criptografadas."
        ),
    },
    {
        "name": "Gamification",
        "description": (
            "Catálogo de conquistas (badges SENAI), progressão transparente de níveis de habilidade "
            "(`BEGINNER` a `SPECIALIST`) e histórico de marcos acadêmicos."
        ),
    },
    {
        "name": "Reports",
        "description": (
            "Exportação em streaming (`CSV` UTF-8 com BOM e `JSON`) de relatórios consolidados de "
            "desempenho da turma e consulta administrativa de logs de auditoria (`audit_logs`)."
        ),
    },
    {
        "name": "Health",
        "description": "Monitoramento de disponibilidade e integridade do serviço (`/api/v1/health`).",
    },
]

_DEFAULT_OPENAPI_OUTPUT: Final[Path] = (
    Path(__file__).resolve().parents[3] / "docs" / "api" / "openapi.json"
)


def configure_openapi(application: FastAPI) -> None:
    """Configura gerador OpenAPI customizado preservando OAuth2PasswordBearer e adicionando BearerAuth."""

    def custom_openapi() -> dict[str, Any]:
        if application.openapi_schema is not None:
            return application.openapi_schema

        openapi_schema = get_openapi(
            title=application.title,
            version=application.version,
            summary=application.summary,
            description=application.description,
            routes=application.routes,
            tags=application.openapi_tags,
            contact=application.contact,
            license_info=application.license_info,
        )

        components = openapi_schema.setdefault("components", {})
        security_schemes = components.setdefault("securitySchemes", {})

        # Preserva OAuth2PasswordBearer gerado pelas rotas protegidas e adiciona BearerAuth para JWT direto
        if "BearerAuth" not in security_schemes:
            security_schemes["BearerAuth"] = {
                "type": "http",
                "scheme": "bearer",
                "bearerFormat": "JWT",
                "description": "Token JWT de acesso obtido em POST /api/v1/auth/login.",
            }

        application.openapi_schema = openapi_schema
        return application.openapi_schema

    application.openapi = custom_openapi  # type: ignore[method-assign]


def export_openapi_schema(
    output_path: Path | str | None = None,
    *,
    application: FastAPI | None = None,
) -> Path:
    """Gera e exporta o arquivo openapi.json formatado para consumo por DOC-013 e FE-050."""
    target_path = Path(output_path) if output_path is not None else _DEFAULT_OPENAPI_OUTPUT
    target_path.parent.mkdir(parents=True, exist_ok=True)

    if application is None:
        from app.main import create_app

        application = create_app()

    schema = application.openapi()
    target_path.write_text(
        json.dumps(schema, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    return target_path


__all__ = [
    "OPENAPI_DESCRIPTION",
    "OPENAPI_SUMMARY",
    "OPENAPI_TAGS_METADATA",
    "OPENAPI_TITLE",
    "configure_openapi",
    "export_openapi_schema",
]
