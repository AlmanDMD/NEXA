"""Testes de segurança (OWASP headers, validação de segredos em produção) e entrypoint Vercel."""

from collections.abc import AsyncIterator
import importlib.util
from pathlib import Path
import tomllib

from fastapi import FastAPI, status
from httpx import ASGITransport, AsyncClient
from pydantic import ValidationError
import pytest

from app.core.config import Settings
from app.main import create_app


@pytest.fixture
async def security_client() -> AsyncIterator[AsyncClient]:
    application = create_app()
    transport = ASGITransport(app=application)
    async with AsyncClient(transport=transport, base_url="https://testserver") as client:
        yield client


@pytest.mark.anyio
class TestSecurityHeadersMiddleware:
    """Valida a injeção automática de cabeçalhos de segurança HTTP nas respostas."""

    async def test_health_endpoint_returns_owasp_security_headers(
        self,
        security_client: AsyncClient,
    ) -> None:
        response = await security_client.get("/health")
        assert response.status_code == status.HTTP_200_OK
        assert response.headers["x-content-type-options"] == "nosniff"
        assert response.headers["x-frame-options"] == "DENY"
        assert response.headers["referrer-policy"] == "strict-origin-when-cross-origin"
        assert "camera=()" in response.headers["permissions-policy"]

    async def test_auth_routes_enforce_no_store_cache_control(
        self,
        security_client: AsyncClient,
    ) -> None:
        response = await security_client.post(
            "/api/v1/auth/login",
            json={"email": "inexistente@senai.br", "password": "wrong"},
        )
        assert "no-store" in response.headers.get("cache-control", "")
        assert response.headers.get("pragma") == "no-cache"
        assert response.headers["content-security-policy"] == (
            "default-src 'none'; frame-ancestors 'none'"
        )


class TestProductionSecuritySettings:
    """Valida bloqueios de configuração insegura quando ENVIRONMENT=production."""

    def test_production_rejects_default_dev_secrets(self) -> None:
        with pytest.raises(ValidationError, match="Segredos padrão de desenvolvimento"):
            Settings(
                ENVIRONMENT="production",
                DEBUG=False,
            )

    def test_production_rejects_debug_true(self) -> None:
        with pytest.raises(ValidationError, match="DEBUG não pode permanecer True"):
            Settings(
                ENVIRONMENT="production",
                DEBUG=True,
                JWT_ACCESS_SECRET="prod-access-secret-key-min-32-chars-abc",
                JWT_REFRESH_SECRET="prod-refresh-secret-key-min-32-chars-xyz",
                PEDAGOGICAL_NOTE_ENCRYPTION_KEY="prod-aes-secret-key-min-32-chars-123",
            )

    def test_production_rejects_identical_access_and_refresh_secrets(self) -> None:
        same_secret = "shared-secret-that-should-not-be-reused-32"
        with pytest.raises(ValidationError, match="chaves distintas"):
            Settings(
                ENVIRONMENT="production",
                DEBUG=False,
                JWT_ACCESS_SECRET=same_secret,
                JWT_REFRESH_SECRET=same_secret,
                PEDAGOGICAL_NOTE_ENCRYPTION_KEY="prod-aes-secret-key-min-32-chars-123",
            )

    def test_production_rejects_wildcard_cors_with_credentials(self) -> None:
        with pytest.raises(ValidationError, match="CORS_ORIGINS"):
            Settings(
                ENVIRONMENT="production",
                DEBUG=False,
                JWT_ACCESS_SECRET="prod-access-secret-key-min-32-chars-abc",
                JWT_REFRESH_SECRET="prod-refresh-secret-key-min-32-chars-xyz",
                PEDAGOGICAL_NOTE_ENCRYPTION_KEY="prod-aes-secret-key-min-32-chars-123",
                CORS_ORIGINS=["*"],
                CORS_ALLOW_CREDENTIALS=True,
            )

    def test_production_accepts_hardened_configuration_and_vercel_url(
        self,
        monkeypatch: pytest.MonkeyPatch,
    ) -> None:
        monkeypatch.setenv("VERCEL_URL", "nexa-senai.vercel.app")
        settings = Settings(
            ENVIRONMENT="production",
            DEBUG=False,
            JWT_ACCESS_SECRET="prod-access-secret-key-min-32-chars-abc",
            JWT_REFRESH_SECRET="prod-refresh-secret-key-min-32-chars-xyz",
            PEDAGOGICAL_NOTE_ENCRYPTION_KEY="prod-aes-secret-key-min-32-chars-123",
            CORS_ORIGINS=["https://nexa.senai.br"],
        )
        assert "https://nexa-senai.vercel.app" in settings.CORS_ORIGINS
        assert "https://nexa.senai.br" in settings.CORS_ORIGINS


class TestVercelEntrypoint:
    """Garante que os entrypoints Serverless da Vercel exportam a instância FastAPI."""

    @pytest.mark.parametrize(
        "relative_path",
        [
            "api/index.py",
            "backend/api/index.py",
        ],
    )
    def test_vercel_entrypoint_exports_fastapi_app(self, relative_path: str) -> None:
        repo_root = Path(__file__).resolve().parents[2]
        entrypoint = repo_root / relative_path
        assert entrypoint.exists(), f"Entrypoint não encontrado: {entrypoint}"

        spec = importlib.util.spec_from_file_location("vercel_app_module", entrypoint)
        assert spec is not None and spec.loader is not None
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        assert isinstance(module.app, FastAPI)

    def test_root_requirements_has_no_include_flag_or_bom(self) -> None:
        repo_root = Path(__file__).resolve().parents[2]
        raw = (repo_root / "requirements.txt").read_bytes()
        assert not raw.startswith(b"\xef\xbb\xbf")
        content = raw.decode("utf-8")
        assert "-r " not in content
        assert "fastapi" in content
        assert "psycopg2-binary" in content

    def test_pyproject_toml_declares_vercel_entrypoint_and_dependencies(self) -> None:
        repo_root = Path(__file__).resolve().parents[2]
        data = tomllib.loads((repo_root / "pyproject.toml").read_text(encoding="utf-8"))
        assert data["tool"]["vercel"]["entrypoint"] == "api.index:app"
        deps = "\n".join(data["project"]["dependencies"])
        assert "fastapi" in deps
        assert "psycopg2-binary" in deps
