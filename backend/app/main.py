from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.responses import ORJSONResponse
import uvicorn

from app.core.config import get_settings
from app.core.exception_handlers import register_exception_handlers
from app.core.logging import logger, setup_logging
from app.core.openapi import (
    OPENAPI_DESCRIPTION,
    OPENAPI_SUMMARY,
    OPENAPI_TAGS_METADATA,
    OPENAPI_TITLE,
    configure_openapi,
)
from app.middlewares.cors import setup_cors_middleware
from app.middlewares.security_headers import setup_security_headers_middleware
from app.routers.announcements import router as announcements_router
from app.routers.audit_logs import router as audit_logs_router
from app.routers.assessments import router as assessments_router
from app.routers.auth import router as auth_router
from app.routers.classes import router as classes_router
from app.routers.competencies import router as competencies_router
from app.routers.courses import router as courses_router
from app.routers.dashboard import router as dashboard_router
from app.routers.enrollments import router as enrollments_router
from app.routers.gamification import router as gamification_router
from app.routers.health import router as health_router
from app.routers.help_requests import router as help_requests_router
from app.routers.learning_modules import router as learning_modules_router
from app.routers.lessons import router as lessons_router
from app.routers.pedagogical_notes import router as pedagogical_notes_router
from app.routers.practical_tasks import router as practical_tasks_router
from app.routers.reports import router as reports_router
from app.routers.self_assessments import router as self_assessments_router
from app.routers.subjects import router as subjects_router
from app.routers.teacher_assignments import router as teacher_assignments_router


@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncIterator[None]:
    """Gerencia o ciclo de vida (startup e shutdown) da aplicação."""
    settings = get_settings()
    logger.bind(
        app_name=settings.APP_NAME,
        version=settings.APP_VERSION,
        environment=settings.ENVIRONMENT,
    ).info(
        f"Iniciando {settings.APP_NAME} v{settings.APP_VERSION} [{settings.ENVIRONMENT}]"
    )
    app.state.settings = settings
    yield
    logger.bind(app_name=settings.APP_NAME).info(f"Encerrando {settings.APP_NAME}")


def create_app() -> FastAPI:
    """Factory de criação e configuração da instância FastAPI."""
    settings = get_settings()
    setup_logging(settings)

    application = FastAPI(
        title=OPENAPI_TITLE if settings.APP_NAME == "NEXA Backend API" else settings.APP_NAME,
        summary=OPENAPI_SUMMARY,
        description=OPENAPI_DESCRIPTION,
        version=settings.APP_VERSION,
        debug=settings.DEBUG,
        openapi_tags=OPENAPI_TAGS_METADATA,
        docs_url="/docs" if settings.EXPOSE_API_DOCS else None,
        redoc_url="/redoc" if settings.EXPOSE_API_DOCS else None,
        openapi_url="/openapi.json" if settings.EXPOSE_API_DOCS else None,
        contact={"name": "Equipe NEXA — Engenharia de Software SENAI"},
        license_info={"name": "Uso Acadêmico e Institucional SENAI"},
        default_response_class=ORJSONResponse,
        lifespan=lifespan,
    )

    register_exception_handlers(application)
    setup_security_headers_middleware(application, settings)
    setup_cors_middleware(application, settings)
    application.include_router(health_router)
    application.include_router(auth_router)
    application.include_router(courses_router)
    application.include_router(classes_router)
    application.include_router(subjects_router)
    application.include_router(learning_modules_router)
    application.include_router(lessons_router)
    application.include_router(practical_tasks_router)
    application.include_router(self_assessments_router)
    application.include_router(assessments_router)
    application.include_router(dashboard_router)
    application.include_router(competencies_router)
    application.include_router(enrollments_router)
    application.include_router(teacher_assignments_router)
    application.include_router(announcements_router)
    application.include_router(help_requests_router)
    application.include_router(pedagogical_notes_router)
    application.include_router(gamification_router)
    application.include_router(audit_logs_router)
    application.include_router(reports_router)

    configure_openapi(application)

    return application


app = create_app()


if __name__ == "__main__":
    settings = get_settings()
    uvicorn.run(
        "app.main:app",
        host=settings.HOST,
        port=settings.PORT,
        reload=settings.DEBUG,
    )
