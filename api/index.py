"""Entrypoint Serverless da Vercel para a API FastAPI e fallback SPA do projeto NEXA."""

from pathlib import Path
import sys

from fastapi import HTTPException, status
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles

_ROOT_DIR = Path(__file__).resolve().parent.parent
_BACKEND_DIR = _ROOT_DIR / "backend"
if str(_BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(_BACKEND_DIR))

from app.main import app  # noqa: E402

_FRONTEND_DIST_DIR = _ROOT_DIR / "frontend" / "dist"
_FRONTEND_ASSETS_DIR = _FRONTEND_DIST_DIR / "assets"
_FRONTEND_INDEX = _FRONTEND_DIST_DIR / "index.html"

if _FRONTEND_DIST_DIR.is_dir() and _FRONTEND_INDEX.is_file():
    if _FRONTEND_ASSETS_DIR.is_dir():
        app.mount(
            "/assets",
            StaticFiles(directory=str(_FRONTEND_ASSETS_DIR)),
            name="frontend-assets",
        )

    _DIST_RESOLVED = _FRONTEND_DIST_DIR.resolve()

    @app.get("/{full_path:path}", include_in_schema=False)
    async def serve_spa_fallback(full_path: str) -> FileResponse:
        """Serve arquivos estáticos do front-end ou index.html para rotas SPA do React."""
        if full_path.startswith("api/") or full_path == "api":
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Endpoint não encontrado.",
            )

        if full_path:
            candidate = (_FRONTEND_DIST_DIR / full_path).resolve()
            if candidate.is_relative_to(_DIST_RESOLVED) and candidate.is_file():
                return FileResponse(candidate)

        return FileResponse(_FRONTEND_INDEX)


__all__ = ["app"]
