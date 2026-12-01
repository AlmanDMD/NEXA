from functools import lru_cache
import os
from typing import Annotated, Literal, Self

from dotenv import load_dotenv
from fastapi import Depends
from pydantic import Field, field_validator, model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

load_dotenv()

_DEFAULT_DEV_JWT_ACCESS_SECRET = "nexa-dev-jwt-access-secret-key-min-32-bytes-2026"
_DEFAULT_DEV_JWT_REFRESH_SECRET = "nexa-dev-jwt-refresh-secret-key-min-32-bytes-2026"
_DEFAULT_DEV_ENCRYPTION_KEY = (
    "nexa-dev-pedagogical-notes-encryption-secret-key-aes256-2026"
)


class Settings(BaseSettings):
    """Configurações da aplicação carregadas via variáveis de ambiente e .env."""

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )

    APP_NAME: str = "NEXA Backend API"
    APP_VERSION: str = "0.1.0"
    ENVIRONMENT: str = "development"
    DEBUG: bool = True
    EXPOSE_API_DOCS: bool = True
    SECURITY_HEADERS_ENABLED: bool = True

    HOST: str = "127.0.0.1"
    PORT: int = 8000

    LOG_LEVEL: str = "INFO"
    LOG_JSON: bool = True

    DATABASE_URL: str = "sqlite:///./nexa.db"

    BCRYPT_ROUNDS: int = Field(default=12, ge=4, le=31)

    JWT_ACCESS_SECRET: str = Field(
        default=_DEFAULT_DEV_JWT_ACCESS_SECRET,
        min_length=16,
    )
    JWT_REFRESH_SECRET: str = Field(
        default=_DEFAULT_DEV_JWT_REFRESH_SECRET,
        min_length=16,
    )
    PEDAGOGICAL_NOTE_ENCRYPTION_KEY: str = Field(
        default=_DEFAULT_DEV_ENCRYPTION_KEY,
        min_length=16,
    )
    JWT_ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = Field(default=15, ge=1)
    REFRESH_TOKEN_EXPIRE_DAYS: int = Field(default=7, ge=1)

    REFRESH_COOKIE_NAME: str = "refresh_token"
    REFRESH_COOKIE_HTTPONLY: bool = True
    REFRESH_COOKIE_SECURE: bool = True
    REFRESH_COOKIE_SAMESITE: Literal["lax", "strict", "none"] = "lax"
    REFRESH_COOKIE_PATH: str = "/"

    CORS_ORIGINS: list[str] = ["http://localhost:5173", "http://127.0.0.1:5173"]
    CORS_ALLOW_CREDENTIALS: bool = True
    CORS_ALLOW_METHODS: list[str] = [
        "GET",
        "POST",
        "PUT",
        "PATCH",
        "DELETE",
        "OPTIONS",
    ]
    CORS_ALLOW_HEADERS: list[str] = [
        "Authorization",
        "Content-Type",
        "Accept",
        "X-Requested-With",
    ]

    @field_validator(
        "CORS_ORIGINS",
        "CORS_ALLOW_METHODS",
        "CORS_ALLOW_HEADERS",
        mode="before",
    )
    @classmethod
    def parse_comma_separated_list(cls, value: str | list[str]) -> list[str]:
        if isinstance(value, str) and not value.strip().startswith("["):
            return [item.strip() for item in value.split(",") if item.strip()]
        return value

    @model_validator(mode="after")
    def validate_security_and_vercel_origins(self) -> Self:
        """Registra automaticamente a origem Vercel e bloqueia segredos padrão em produção."""
        vercel_url = os.getenv("VERCEL_URL", "").strip()
        if vercel_url:
            origin = (
                vercel_url
                if vercel_url.startswith(("http://", "https://"))
                else f"https://{vercel_url}"
            )
            if origin not in self.CORS_ORIGINS and "*" not in self.CORS_ORIGINS:
                self.CORS_ORIGINS = [*self.CORS_ORIGINS, origin]

        env_normalized = self.ENVIRONMENT.strip().lower()
        if env_normalized in {"production", "staging"}:
            if self.DEBUG:
                raise ValueError(
                    "DEBUG não pode permanecer True quando ENVIRONMENT está em production/staging."
                )
            if (
                self.JWT_ACCESS_SECRET == _DEFAULT_DEV_JWT_ACCESS_SECRET
                or self.JWT_REFRESH_SECRET == _DEFAULT_DEV_JWT_REFRESH_SECRET
                or self.PEDAGOGICAL_NOTE_ENCRYPTION_KEY == _DEFAULT_DEV_ENCRYPTION_KEY
            ):
                raise ValueError(
                    "Segredos padrão de desenvolvimento não são permitidos em production/staging. "
                    "Configure JWT_ACCESS_SECRET, JWT_REFRESH_SECRET e PEDAGOGICAL_NOTE_ENCRYPTION_KEY."
                )
            if self.JWT_ACCESS_SECRET == self.JWT_REFRESH_SECRET:
                raise ValueError(
                    "JWT_ACCESS_SECRET e JWT_REFRESH_SECRET devem ser chaves distintas em produção."
                )
            if self.CORS_ALLOW_CREDENTIALS and "*" in self.CORS_ORIGINS:
                raise ValueError(
                    "CORS_ORIGINS não pode usar '*' quando CORS_ALLOW_CREDENTIALS=True."
                )

        return self


@lru_cache
def get_settings() -> Settings:
    """Provedor de dependência com cache para as configurações da aplicação."""
    return Settings()


SettingsDep = Annotated[Settings, Depends(get_settings)]
