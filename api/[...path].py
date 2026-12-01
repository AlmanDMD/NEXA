"""Entrypoint Serverless catch-all da Vercel (/api/*) para a API FastAPI do projeto NEXA."""

from pathlib import Path
import sys

_BACKEND_DIR = Path(__file__).resolve().parent.parent / "backend"
if str(_BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(_BACKEND_DIR))

from app.main import app  # noqa: E402

__all__ = ["app"]
