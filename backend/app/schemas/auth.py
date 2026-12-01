"""Schemas Pydantic v2 para fluxos de Autenticação e Sessão (EPIC-01)."""

from typing import Any, Literal

from pydantic import EmailStr, Field, field_validator, model_validator
from pydantic_core import PydanticCustomError

from app.schemas.base import BaseResponseSchema, StrictRequestSchema
from app.schemas.enums import UserRole
from app.schemas.user import UserResponseSchema
from app.schemas.validators import (
    validate_email_pt,
    validate_login_password_pt,
    validate_strong_password_pt,
)

_ROLE_ALIASES: dict[str, UserRole] = {
    "ALUNO": UserRole.STUDENT,
    "ESTUDANTE": UserRole.STUDENT,
    "STUDENT": UserRole.STUDENT,
    "PROFESSOR": UserRole.TEACHER,
    "DOCENTE": UserRole.TEACHER,
    "TEACHER": UserRole.TEACHER,
    "COORDENADOR": UserRole.COORDINATOR,
    "COORDINATOR": UserRole.COORDINATOR,
    "ADMIN": UserRole.ADMIN,
}


def _normalize_role_input(value: Any) -> Any:
    """Normaliza papéis enviados em português ou inglês para UserRole."""
    if value is None or isinstance(value, UserRole):
        return value
    if isinstance(value, str):
        normalized = value.strip().upper()
        if normalized in _ROLE_ALIASES:
            return _ROLE_ALIASES[normalized]
    return value


class LoginRequestSchema(StrictRequestSchema):
    """Schema de entrada para credenciais de autenticação (POST /api/v1/auth/login)."""

    email: EmailStr = Field(
        description="Endereço de e-mail institucional do usuário",
        examples=["docente@nexa.edu.br"],
    )
    password: str = Field(
        description="Senha de acesso (mínimo de 8 caracteres)",
        examples=["Nexa@2026"],
    )
    expected_role: UserRole | None = Field(
        default=None,
        description="Perfil selecionado na interface (STUDENT/ALUNO ou TEACHER/PROFESSOR) validado contra a base oficial",
        examples=[UserRole.STUDENT],
    )

    @field_validator("email", mode="before")
    @classmethod
    def validate_email(cls, value: Any) -> str:
        return validate_email_pt(value)

    @field_validator("password", mode="before")
    @classmethod
    def validate_password(cls, value: Any) -> str:
        return validate_login_password_pt(value)

    @field_validator("expected_role", mode="before")
    @classmethod
    def validate_expected_role(cls, value: Any) -> Any:
        return _normalize_role_input(value)


class InstitutionalRegisterRequestSchema(StrictRequestSchema):
    """Schema de cadastro/ativação institucional sem campo Nome Completo (dados recuperados da base)."""

    email: EmailStr = Field(
        description="Endereço de e-mail institucional previamente cadastrado pela instituição",
        examples=["aluno@nexa.edu.br"],
    )
    password: str = Field(
        description="Senha institucional de acesso (mínimo 8 caracteres com maiúscula, minúscula, número e símbolo)",
        examples=["Nexa@2026"],
    )
    confirm_password: str = Field(
        description="Confirmação da senha institucional",
        examples=["Nexa@2026"],
    )
    role: Literal[UserRole.STUDENT, UserRole.TEACHER] = Field(
        description="Perfil selecionado para o cadastro (STUDENT/ALUNO ou TEACHER/PROFESSOR)",
        examples=[UserRole.STUDENT],
    )

    @field_validator("email", mode="before")
    @classmethod
    def validate_email(cls, value: Any) -> str:
        return validate_email_pt(value)

    @field_validator("password", mode="before")
    @classmethod
    def validate_password(cls, value: Any) -> str:
        return validate_strong_password_pt(value)

    @field_validator("role", mode="before")
    @classmethod
    def validate_role(cls, value: Any) -> Any:
        return _normalize_role_input(value)

    @model_validator(mode="after")
    def validate_password_confirmation(self) -> "InstitutionalRegisterRequestSchema":
        if self.password != self.confirm_password:
            raise PydanticCustomError(
                "password_mismatch",
                "A confirmação de senha não confere com a senha informada.",
            )
        return self


class TokenResponseSchema(BaseResponseSchema):
    """Schema de resposta de autenticação bem-sucedida com token JWT e dados do usuário."""

    user: UserResponseSchema = Field(
        description="Dados públicos do usuário autenticado e seu perfil",
    )
    access_token: str = Field(
        min_length=1,
        description="Token JWT de acesso de curta duração",
        examples=["eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."],
    )
    token_type: Literal["bearer"] = Field(
        default="bearer",
        description="Tipo do token de autenticação OAuth2",
        examples=["bearer"],
    )


class RefreshTokenResponseSchema(BaseResponseSchema):
    """Schema de resposta para renovação de Access Token via Refresh Token."""

    access_token: str = Field(
        min_length=1,
        description="Novo token JWT de acesso emitido",
        examples=["eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."],
    )
    token_type: Literal["bearer"] = Field(
        default="bearer",
        description="Tipo do token de autenticação OAuth2",
        examples=["bearer"],
    )


class LogoutResponseSchema(BaseResponseSchema):
    """Schema de resposta para encerramento de sessão."""

    message: str = Field(
        default="Sessão encerrada com sucesso",
        description="Mensagem de confirmação do encerramento da sessão",
        examples=["Sessão encerrada com sucesso"],
    )


class UserMeResponse(UserResponseSchema):
    """Schema de resposta para consulta do usuário autenticado atual (GET /api/v1/auth/me)."""


__all__ = [
    "InstitutionalRegisterRequestSchema",
    "LoginRequestSchema",
    "LogoutResponseSchema",
    "RefreshTokenResponseSchema",
    "TokenResponseSchema",
    "UserMeResponse",
]
