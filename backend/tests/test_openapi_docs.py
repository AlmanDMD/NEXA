"""Testes de contrato e documentação nativa OpenAPI/Swagger do FastAPI (BE-050)."""

from collections.abc import AsyncIterator
import json
from pathlib import Path

from fastapi import status
from httpx import ASGITransport, AsyncClient
import pytest

from app.core.openapi import (
    OPENAPI_TAGS_METADATA,
    export_openapi_schema,
)
from app.main import create_app

REQUIRED_OPENAPI_TAGS = (
    "Auth",
    "Academic",
    "Diary",
    "PracticalTasks",
    "Dashboard",
    "Diagnostics",
    "Communication",
    "Gamification",
    "Reports",
)


@pytest.fixture
async def openapi_client() -> AsyncIterator[AsyncClient]:
    """Cliente HTTP assíncrono acoplado à aplicação FastAPI para validar /docs, /redoc e /openapi.json."""
    application = create_app()
    transport = ASGITransport(app=application)
    async with AsyncClient(transport=transport, base_url="https://testserver") as client:
        yield client


@pytest.mark.anyio
class TestOpenApiEndpoints:
    """Valida a disponibilidade das interfaces Swagger UI, ReDoc e do schema OpenAPI 3.x."""

    async def test_swagger_docs_endpoint_returns_200_html(
        self,
        openapi_client: AsyncClient,
    ) -> None:
        response = await openapi_client.get("/docs")
        assert response.status_code == status.HTTP_200_OK
        assert "text/html" in response.headers["content-type"]
        assert "swagger-ui" in response.text.lower()

    async def test_redoc_endpoint_returns_200_html(
        self,
        openapi_client: AsyncClient,
    ) -> None:
        response = await openapi_client.get("/redoc")
        assert response.status_code == status.HTTP_200_OK
        assert "text/html" in response.headers["content-type"]
        assert "redoc" in response.text.lower()

    async def test_openapi_json_endpoint_has_metadata_security_and_all_tags(
        self,
        openapi_client: AsyncClient,
    ) -> None:
        response = await openapi_client.get("/openapi.json")
        assert response.status_code == status.HTTP_200_OK
        schema = response.json()

        assert schema["openapi"].startswith("3.")
        info = schema["info"]
        assert info["title"]
        assert info["version"]
        assert info["description"]

        security_schemes = schema["components"]["securitySchemes"]
        assert "OAuth2PasswordBearer" in security_schemes
        assert (
            security_schemes["OAuth2PasswordBearer"]["flows"]["password"]["tokenUrl"]
            == "/api/v1/auth/login"
        )
        assert "BearerAuth" in security_schemes
        assert security_schemes["BearerAuth"]["type"] == "http"
        assert security_schemes["BearerAuth"]["scheme"] == "bearer"

        declared_tag_names = [tag["name"] for tag in schema["tags"]]
        expected_tag_names = [tag["name"] for tag in OPENAPI_TAGS_METADATA]
        assert declared_tag_names == expected_tag_names

        used_tags = {
            tag
            for path_item in schema["paths"].values()
            for operation in path_item.values()
            if isinstance(operation, dict)
            for tag in operation.get("tags", [])
        }
        for required_tag in REQUIRED_OPENAPI_TAGS:
            assert required_tag in declared_tag_names
            assert required_tag in used_tags

    async def test_all_operations_have_summary_and_description(
        self,
        openapi_client: AsyncClient,
    ) -> None:
        response = await openapi_client.get("/openapi.json")
        assert response.status_code == status.HTTP_200_OK
        schema = response.json()

        missing_docs: list[tuple[str, str]] = []
        for path, path_item in schema["paths"].items():
            for method, operation in path_item.items():
                if not isinstance(operation, dict):
                    continue
                if not operation.get("summary") or not operation.get("description"):
                    missing_docs.append((method.upper(), path))

        assert missing_docs == [], f"Operações sem summary/description: {missing_docs}"


class TestOpenApiFileExport:
    """Valida a exportação automatizada do contrato OpenAPI para docs/api/openapi.json (DOC-013)."""

    def test_export_openapi_schema_writes_valid_json_to_custom_path(
        self,
        tmp_path: Path,
    ) -> None:
        target = tmp_path / "api" / "openapi.json"
        exported_path = export_openapi_schema(target)

        assert exported_path == target
        assert target.exists()
        parsed = json.loads(target.read_text(encoding="utf-8"))
        assert parsed["openapi"].startswith("3.")
        assert len(parsed["paths"]) > 0

    def test_docs_api_openapi_json_exists_and_matches_current_app_contract(self) -> None:
        repo_root = Path(__file__).resolve().parents[2]
        spec_path = repo_root / "docs" / "api" / "openapi.json"
        assert spec_path.exists(), f"Arquivo esperado não encontrado: {spec_path}"

        on_disk = json.loads(spec_path.read_text(encoding="utf-8"))
        live_schema = create_app().openapi()

        assert on_disk == live_schema
