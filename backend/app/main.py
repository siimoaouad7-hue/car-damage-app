from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.v1.routes import auth, estimation, chat, parts
from app.api.v1.error_handlers import register_error_handlers
from app.core.config import settings
from app.core.container import build_services
from app.core.database import engine, AsyncSessionLocal
from app.infrastructure.database.migrations import run_migrations
from app.infrastructure.database.seed import (
    ensure_part_columns,
    seed_parts,
    sync_catalog,
)


@asynccontextmanager
async def lifespan(app: FastAPI):
    # Services lourds (YOLO, clients Claude / Cloudinary) créés une seule fois.
    app.state.services = build_services(settings)
    async with engine.begin() as conn:
        # Base d'avant Alembic : compléter les colonnes, puis migrer (sans perte).
        await ensure_part_columns(conn)
        await conn.run_sync(run_migrations)
    async with AsyncSessionLocal() as session:
        await seed_parts(session)
        await sync_catalog(session)
    yield


app = FastAPI(
    title=settings.PROJECT_NAME,
    version="1.0.0",
    description="Car Damage Estimation API",
    lifespan=lifespan,
)

register_error_handlers(app)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.ALLOWED_ORIGINS,
    # Regex localhost uniquement en développement : jamais de « * » en production.
    allow_origin_regex=(
        settings.DEV_ORIGIN_REGEX if settings.ENVIRONMENT == "development" else None
    ),
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router,       prefix="/api/v1/auth",        tags=["Auth"])
app.include_router(estimation.router, prefix="/api/v1/estimations",  tags=["Estimation"])
app.include_router(chat.router,       prefix="/api/v1/chat",         tags=["Chat"])
app.include_router(parts.router,      prefix="/api/v1/parts",        tags=["Parts"])


@app.get("/health")
def health_check():
    # Indique quel détecteur répond réellement (yolo | mock).
    return {"status": "ok", "detector": app.state.services.detector_name}
