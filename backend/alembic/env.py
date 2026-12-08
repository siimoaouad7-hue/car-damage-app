"""Environnement Alembic.

Deux façons d'être lancé :
- par le serveur au démarrage (infrastructure/database/migrations.py), qui
  passe sa propre connexion dans config.attributes["connection"] ;
- en ligne de commande (`alembic …`), qui se connecte avec DATABASE_URL."""
import asyncio

from alembic import context
from sqlalchemy.ext.asyncio import create_async_engine

from app.core.database import Base
from app.infrastructure.database import models  # noqa: F401 — enregistre les modèles

target_metadata = Base.metadata


def _run(connection) -> None:
    # render_as_batch : SQLite ne sait pas modifier une colonne sans recréer la table.
    context.configure(connection=connection, target_metadata=target_metadata,
                      render_as_batch=True)
    with context.begin_transaction():
        context.run_migrations()


async def _run_from_cli() -> None:
    from app.core.config import settings

    engine = create_async_engine(settings.DATABASE_URL)
    async with engine.begin() as conn:
        await conn.run_sync(_run)
    await engine.dispose()


connection = context.config.attributes.get("connection")
if connection is not None:
    _run(connection)
else:
    asyncio.run(_run_from_cli())
