"""Migrations Alembic : base neuve, base d'avant Alembic, et modèles à jour."""
import pytest
from alembic.autogenerate import compare_metadata
from alembic.migration import MigrationContext
from sqlalchemy import inspect, text
from sqlalchemy.ext.asyncio import create_async_engine

from app.core.database import Base
from app.infrastructure.database import models  # noqa: F401
from app.infrastructure.database.migrations import run_migrations
from app.infrastructure.database.seed import ensure_part_columns


@pytest.fixture
async def engine(tmp_path):
    eng = create_async_engine(f"sqlite+aiosqlite:///{tmp_path / 'test.db'}")
    yield eng
    await eng.dispose()


async def _migrate(engine):
    async with engine.begin() as conn:
        await ensure_part_columns(conn)
        await conn.run_sync(run_migrations)


def _differences(connection):
    return compare_metadata(MigrationContext.configure(connection), Base.metadata)


async def test_new_database_matches_the_models(engine):
    await _migrate(engine)
    await _migrate(engine)  # deuxième démarrage : rien à refaire
    async with engine.connect() as conn:
        # Échoue si un modèle a changé sans migration (`alembic revision --autogenerate`).
        assert await conn.run_sync(_differences) == []


def _schema_before_alembic(connection):
    """Base telle que create_all la produisait avant Alembic (schéma 0001)."""
    from alembic import command
    from alembic.config import Config

    from app.infrastructure.database.migrations import _BACKEND_DIR

    cfg = Config()
    cfg.set_main_option("script_location", str(_BACKEND_DIR / "alembic"))
    cfg.attributes["connection"] = connection
    command.upgrade(cfg, "0001")


async def test_database_from_before_alembic_keeps_its_data(engine):
    async with engine.begin() as conn:
        await conn.run_sync(_schema_before_alembic)
        await conn.execute(text("DROP TABLE alembic_version"))
        await conn.execute(text("ALTER TABLE parts DROP COLUMN name_en"))  # base encore plus ancienne
        await conn.execute(text(
            "INSERT INTO users (id, email, full_name, hashed_password) VALUES ('u1', 'a@b.ma', 'A', 'x')"
        ))
    await _migrate(engine)
    async with engine.connect() as conn:
        users = (await conn.execute(text("SELECT email, role FROM users"))).all()
        assert users == [("a@b.ma", "client")]  # ancien compte gardé, rôle client par défaut
        assert "alembic_version" in await conn.run_sync(lambda c: inspect(c).get_table_names())
        assert await conn.run_sync(_differences) == []
