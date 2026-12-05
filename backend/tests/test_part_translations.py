"""Noms des pièces par langue : catalogue → estimations enregistrées → API.

Base SQLite en mémoire : on vérifie le vrai repository SQL et la mise à
niveau d'une base créée avant l'ajout de la colonne name_en."""
from datetime import datetime

import pytest
from sqlalchemy import select, text
from sqlalchemy.ext.asyncio import async_sessionmaker, create_async_engine

from app.core.database import Base
from app.domain.entities.damage import DetectedDamage
from app.domain.entities.estimation import Estimation, EstimationLine
from app.infrastructure.database import models  # noqa: F401
from app.infrastructure.database.estimation_repository import SqlEstimationRepository
from app.infrastructure.database.models import PartModel, UserModel
from app.infrastructure.database.seed import (
    ensure_part_columns,
    PARTS_DATA,
    seed_parts,
    sync_catalog,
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
        await sync_catalog(s)
        part = await s.get(PartModel, "p1")
    assert part.name_en == "Hood"
    assert part.price_new == 9999  # les prix existants ne sont pas écrasés


async def test_side_is_saved_and_shown_in_three_languages(engine):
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
            lines=[EstimationLine("Porte avant (côté gauche)",
                                  DetectedDamage("front_door", 0.9, side="left"), 4500.0, 1500.0)],
        ))
        [est] = await repo.get_by_user("u1")
    line = est.lines[0]
    assert line.damage.side == "left"
    assert line.part_names == {
        "fr": "Porte avant (côté gauche)",
        "ar": "الباب الأمامي (الجانب الأيسر)",
        "en": "Front door (left side)",
    }


async def test_catalog_sync_adds_v2_parts_and_removes_obsolete_ones(engine):
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    Session = async_sessionmaker(engine, expire_on_commit=False)
    async with Session() as s:
        s.add(PartModel(id="old", name="Porte avant gauche", name_ar="x", category="c",
                        price_new=1, price_used=1, yolo_label="front_door_left"))
        s.add(PartModel(id="p1", name="Capot", name_ar="x", category="c",
                        price_new=9999, price_used=1, yolo_label="hood"))
        await s.commit()
        await sync_catalog(s)
        await sync_catalog(s)  # idempotent
        labels = {p.yolo_label: p for p in (await s.execute(select(PartModel))).scalars()}
    assert set(labels) == {d["yolo_label"] for d in PARTS_DATA}
    assert len(labels) == 13
    assert labels["hood"].price_new == 9999  # prix conservé
    assert labels["hood"].name_en == "Hood"
