"""Camada de middlewares da aplicação."""

from app.middlewares.cors import setup_cors_middleware
from app.middlewares.security_headers import (
    SecurityHeadersMiddleware,
    setup_security_headers_middleware,
)

__all__ = [
    "SecurityHeadersMiddleware",
    "setup_cors_middleware",
    "setup_security_headers_middleware",
]
