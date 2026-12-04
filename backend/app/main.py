from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.v1.routes import auth, estimation, chat, parts
from app.core.config import settings
from app.core.database import engine, AsyncSessionLocal, Base
from app.infrastructure.database import models  # noqa: F401 — enregistre les modèles ORM
from app.infrastructure.database.seed import seed_parts


@asynccontextmanager
async def lifespan(app: FastAPI):
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    async with AsyncSessionLocal() as session:
        await seed_parts(session)
    yield


app = FastAPI(
    title=settings.PROJECT_NAME,
    version="1.0.0",
    description="Car Damage Estimation API",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.ALLOWED_ORIGINS,
    # Regex localhost uniquement en développement : jamais de « * » en production.
    allow_origin_regex=(
        settings.DEV_ORIGIN_REGEX if settings.ENVIRONMENT == "development" else None
    ),
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router,       prefix="/api/v1/auth",        tags=["Auth"])
app.include_router(estimation.router, prefix="/api/v1/estimations",  tags=["Estimation"])
app.include_router(chat.router,       prefix="/api/v1/chat",         tags=["Chat"])
app.include_router(parts.router,      prefix="/api/v1/parts",        tags=["Parts"])


@app.get("/health")
def health_check():
    return {"status": "ok"}
