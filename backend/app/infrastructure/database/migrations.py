"""Met la base au dernier schéma (Alembic) au démarrage du serveur."""
from pathlib import Path

from alembic import command
from alembic.config import Config
from sqlalchemy import inspect

_BACKEND_DIR = Path(__file__).resolve().parents[3]
# Première migration : le schéma tel que create_all le produisait avant Alembic.
BASELINE = "0001"


def run_migrations(connection) -> None:
    """À appeler via `await conn.run_sync(run_migrations)`.

    Une base créée avant Alembic (tables présentes, pas de table
    alembic_version) est d'abord marquée « au niveau 0001 » sans rien
    recréer : ses données sont gardées."""
    cfg = Config()
    cfg.set_main_option("script_location", str(_BACKEND_DIR / "alembic"))
    cfg.attributes["connection"] = connection
    tables = set(inspect(connection).get_table_names())
    if "users" in tables and "alembic_version" not in tables:
        command.stamp(cfg, BASELINE)
    command.upgrade(cfg, "head")
