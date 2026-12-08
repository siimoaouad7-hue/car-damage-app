"""Catalogue des pièces (prix indicatifs en MAD, neuf / bonne occasion).

Une entrée par classe du modèle de détection v2 (13 classes, sans côté :
le côté gauche / droit est déduit à l'analyse et ne change pas le prix).
"""
from uuid import uuid4

from sqlalchemy import delete, inspect, select, text
from sqlalchemy.ext.asyncio import AsyncConnection, AsyncSession

from app.infrastructure.database.models import PartModel


def _part(label, fr, ar, en, category, new, used):
    return {"yolo_label": label, "name": fr, "name_ar": ar, "name_en": en,
            "category": category, "price_new": new, "price_used": used}


PARTS_DATA = [
    _part("front_bumper", "Pare-choc avant", "البامبر الأمامي", "Front bumper", "carrosserie", 2500.0, 800.0),
    _part("back_bumper", "Pare-choc arrière", "البامبر الخلفي", "Rear bumper", "carrosserie", 2200.0, 700.0),
    _part("hood", "Capot", "الكاباو", "Hood", "carrosserie", 3500.0, 1200.0),
    _part("front_door", "Porte avant", "الباب الأمامي", "Front door", "carrosserie", 4500.0, 1500.0),
    _part("back_door", "Porte arrière", "الباب الخلفي", "Rear door", "carrosserie", 4000.0, 1200.0),
    _part("trunk", "Coffre", "الصندوق الخلفي", "Trunk lid", "carrosserie", 3500.0, 1200.0),
    _part("tailgate", "Hayon", "باب الصندوق الخلفي", "Tailgate", "carrosserie", 3800.0, 1300.0),
    _part("front_glass", "Pare-brise", "الزجاج الأمامي", "Windshield", "vitrage", 2800.0, 1000.0),
    _part("back_glass", "Lunette arrière", "الزجاج الخلفي", "Rear window", "vitrage", 1800.0, 700.0),
    _part("front_light", "Phare avant", "المصباح الأمامي", "Headlight", "éclairage", 2500.0, 800.0),
    _part("back_light", "Feu arrière", "الفانوس الخلفي", "Taillight", "éclairage", 1500.0, 500.0),
    _part("mirror", "Rétroviseur", "المرآة الجانبية", "Side mirror", "accessoire", 800.0, 300.0),
    _part("wheel", "Jante", "الجنط", "Wheel rim", "roues", 1200.0, 400.0),
]


async def seed_parts(session: AsyncSession) -> None:
    result = await session.execute(select(PartModel).limit(1))
    if result.scalars().first():
        return  # déjà seedé

    for data in PARTS_DATA:
        session.add(PartModel(id=str(uuid4()), **data))
    await session.commit()


async def _add_missing_column(conn: AsyncConnection, table: str, column: str) -> None:
    def existing_columns(sync):
        insp = inspect(sync)
        if not insp.has_table(table):
            return None  # table absente : create_all la créera complète
        return {c["name"] for c in insp.get_columns(table)}

    columns = await conn.run_sync(existing_columns)
    if columns is not None and column not in columns:
        await conn.execute(text(f"ALTER TABLE {table} ADD COLUMN {column} VARCHAR"))


async def ensure_part_columns(conn: AsyncConnection) -> None:
    """Complète une base créée avant Alembic pour qu'elle corresponde à la
    migration 0001 (sans perte de données). Les nouveaux changements de
    schéma passent par une migration Alembic, plus par ici."""
    await _add_missing_column(conn, "parts", "name_en")
    await _add_missing_column(conn, "estimation_lines", "side")


async def sync_catalog(session: AsyncSession) -> None:
    """Aligne le catalogue sur les classes du modèle :
    - ajoute les pièces manquantes ;
    - met à jour les noms FR / AR / EN (les prix existants sont conservés) ;
    - retire les pièces que le modèle ne sait plus détecter.
    Les anciennes estimations gardent leur nom enregistré."""
    by_label = {d["yolo_label"]: d for d in PARTS_DATA}
    result = await session.execute(select(PartModel))
    existing = {p.yolo_label: p for p in result.scalars().all()}
    for label, data in by_label.items():
        part = existing.get(label)
        if part is None:
            session.add(PartModel(id=str(uuid4()), **data))
        else:
            part.name, part.name_ar, part.name_en = data["name"], data["name_ar"], data["name_en"]
    obsolete = set(existing) - set(by_label)
    if obsolete:
        await session.execute(delete(PartModel).where(PartModel.yolo_label.in_(obsolete)))
    await session.commit()
