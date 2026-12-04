"""Noms des pièces par langue : catalogue → estimations enregistrées → API.

Base SQLite en mémoire : on vérifie le vrai repository SQL et la mise à
niveau d'une base créée avant l'ajout de la colonne name_en."""
from datetime import datetime

import pytest
from sqlalchemy import text
from sqlalchemy.ext.asyncio import async_sessionmaker, create_async_engine

from app.core.database import Base
from app.domain.entities.damage import DetectedDamage
from app.domain.entities.estimation import Estimation, EstimationLine
from app.infrastructure.database import models  # noqa: F401
from app.infrastructure.database.estimation_repository import SqlEstimationRepository
from app.infrastructure.database.models import PartModel, UserModel
from app.infrastructure.database.seed import (
    ensure_part_columns,
    seed_parts,
    sync_part_translations,
)


@pytest.fixture
async def engine():
    eng = create_async_engine("sqlite+aiosqlite:///:memory:")
    yield eng
    await eng.dispose()


async def test_saved_estimation_returns_names_in_three_languages(engine):
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    Session = async_sessionmaker(engine, expire_on_commit=False)
    async with Session() as s:
        await seed_parts(s)
        s.add(UserModel(id="u1", email="a@b.ma", full_name="A", hashed_password="x",
                        is_active=True, created_at=datetime(2026, 1, 1)))
        await s.commit()
        repo = SqlEstimationRepository(s)
        await repo.save(Estimation(
            id="e1", user_id="u1", image_url="x",
            lines=[EstimationLine("Capot", DetectedDamage("hood", 0.9), 3500.0, 1200.0)],
        ))
        [est] = await repo.get_by_user("u1")
    assert est.lines[0].part_names == {"fr": "Capot", "ar": "الكاباو", "en": "Hood"}


async def test_old_database_is_upgraded_without_data_loss(engine):
    async with engine.begin() as conn:
        await conn.execute(text(
            "CREATE TABLE parts (id VARCHAR PRIMARY KEY, name VARCHAR NOT NULL, "
            "name_ar VARCHAR NOT NULL, category VARCHAR NOT NULL, price_new FLOAT NOT NULL, "
            "price_used FLOAT NOT NULL, yolo_label VARCHAR NOT NULL UNIQUE)"))
        await conn.execute(text(
            "INSERT INTO parts VALUES ('p1', 'Capot', 'الكاباو', 'carrosserie', 9999, 1, 'hood')"))
        await ensure_part_columns(conn)
        await ensure_part_columns(conn)  # idempotent
    Session = async_sessionmaker(engine, expire_on_commit=False)
    async with Session() as s:
        await sync_part_translations(s)
        part = await s.get(PartModel, "p1")
    assert part.name_en == "Hood"
    assert part.price_new == 9999  # les prix existants ne sont pas écrasés
