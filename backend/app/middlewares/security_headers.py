"""Middleware de cabeçalhos de segurança HTTP (OWASP) para respostas da API FastAPI."""

from fastapi import FastAPI, Request, Response
from starlette.middleware.base import BaseHTTPMiddleware, RequestResponseEndpoint

from app.core.config import Settings

_PRODUCTION_ENVS = frozenset({"production", "staging"})


class SecurityHeadersMiddleware(BaseHTTPMiddleware):
    """Injeta cabeçalhos de proteção contra XSS, Clickjacking, MIME sniffing e cache de credenciais."""

    def __init__(self, app: FastAPI, *, environment: str) -> None:
        super().__init__(app)
        self._is_production = environment.strip().lower() in _PRODUCTION_ENVS

    async def dispatch(
        self,
        request: Request,
        call_next: RequestResponseEndpoint,
    ) -> Response:
        response = await call_next(request)

        response.headers.setdefault("X-Content-Type-Options", "nosniff")
        response.headers.setdefault("X-Frame-Options", "DENY")
        response.headers.setdefault(
            "Referrer-Policy",
            "strict-origin-when-cross-origin",
        )
        response.headers.setdefault(
            "Permissions-Policy",
            "camera=(), microphone=(), geolocation=()",
        )

        path = request.url.path
        if path.startswith("/api/v1/auth"):
            response.headers["Cache-Control"] = "no-store, no-cache, must-revalidate"
            response.headers["Pragma"] = "no-cache"

        if path.startswith("/api/"):
            response.headers.setdefault(
                "Content-Security-Policy",
                "default-src 'none'; frame-ancestors 'none'",
            )

        if self._is_production:
            response.headers.setdefault(
                "Strict-Transport-Security",
                "max-age=31536000; includeSubDomains",
            )

        return response


def setup_security_headers_middleware(app: FastAPI, settings: Settings) -> None:
    """Registra o middleware de cabeçalhos de segurança quando habilitado nas configurações."""
    if not settings.SECURITY_HEADERS_ENABLED:
        return
    app.add_middleware(
        SecurityHeadersMiddleware,
        environment=settings.ENVIRONMENT,
    )


__all__ = ["SecurityHeadersMiddleware", "setup_security_headers_middleware"]
