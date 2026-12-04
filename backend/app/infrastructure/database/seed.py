from sqlalchemy.ext.asyncio import AsyncConnection, AsyncSession
from sqlalchemy import inspect, select, text
from app.infrastructure.database.models import PartModel
from uuid import uuid4

PARTS_DATA = [
    {"name": "Pare-choc avant",       "name_ar": "البامبر الأمامي",      "category": "carrosserie", "price_new": 2500.0, "price_used": 800.0,  "yolo_label": "front_bumper", "name_en": "Front bumper"},
    {"name": "Pare-choc arrière",      "name_ar": "البامبر الخلفي",       "category": "carrosserie", "price_new": 2200.0, "price_used": 700.0,  "yolo_label": "rear_bumper", "name_en": "Rear bumper"},
    {"name": "Capot",                  "name_ar": "الكاباو",              "category": "carrosserie", "price_new": 3500.0, "price_used": 1200.0, "yolo_label": "hood", "name_en": "Hood"},
    {"name": "Aile avant gauche",      "name_ar": "الجناح الأمامي الأيسر", "category": "carrosserie", "price_new": 1800.0, "price_used": 600.0,  "yolo_label": "front_fender_left", "name_en": "Front left fender"},
    {"name": "Aile avant droite",      "name_ar": "الجناح الأمامي الأيمن", "category": "carrosserie", "price_new": 1800.0, "price_used": 600.0,  "yolo_label": "front_fender_right", "name_en": "Front right fender"},
    {"name": "Porte avant gauche",     "name_ar": "الباب الأمامي الأيسر", "category": "carrosserie", "price_new": 4500.0, "price_used": 1500.0, "yolo_label": "front_door_left", "name_en": "Front left door"},
    {"name": "Porte avant droite",     "name_ar": "الباب الأمامي الأيمن", "category": "carrosserie", "price_new": 4500.0, "price_used": 1500.0, "yolo_label": "front_door_right", "name_en": "Front right door"},
    {"name": "Porte arrière gauche",   "name_ar": "الباب الخلفي الأيسر",  "category": "carrosserie", "price_new": 4000.0, "price_used": 1200.0, "yolo_label": "rear_door_left", "name_en": "Rear left door"},
    {"name": "Porte arrière droite",   "name_ar": "الباب الخلفي الأيمن",  "category": "carrosserie", "price_new": 4000.0, "price_used": 1200.0, "yolo_label": "rear_door_right", "name_en": "Rear right door"},
    {"name": "Coffre / Hayon",         "name_ar": "الصندوق الخلفي",       "category": "carrosserie", "price_new": 3500.0, "price_used": 1200.0, "yolo_label": "trunk", "name_en": "Trunk / Tailgate"},
    {"name": "Toit",                   "name_ar": "السقف",                "category": "carrosserie", "price_new": 6000.0, "price_used": 2000.0, "yolo_label": "roof", "name_en": "Roof"},
    {"name": "Pare-brise",             "name_ar": "الزجاج الأمامي",       "category": "vitrage",     "price_new": 2800.0, "price_used": 1000.0, "yolo_label": "windshield", "name_en": "Windshield"},
    {"name": "Rétroviseur gauche",     "name_ar": "المرآة الجانبية اليسرى", "category": "accessoire",  "price_new": 800.0,  "price_used": 300.0,  "yolo_label": "mirror_left", "name_en": "Left mirror"},
    {"name": "Rétroviseur droit",      "name_ar": "المرآة الجانبية اليمنى", "category": "accessoire",  "price_new": 800.0,  "price_used": 300.0,  "yolo_label": "mirror_right", "name_en": "Right mirror"},
    {"name": "Phare avant gauche",     "name_ar": "المصباح الأمامي الأيسر", "category": "éclairage",  "price_new": 2500.0, "price_used": 800.0,  "yolo_label": "headlight_left", "name_en": "Left headlight"},
    {"name": "Phare avant droit",      "name_ar": "المصباح الأمامي الأيمن", "category": "éclairage",  "price_new": 2500.0, "price_used": 800.0,  "yolo_label": "headlight_right", "name_en": "Right headlight"},
    {"name": "Feux arrière gauche",    "name_ar": "الفانوس الخلفي الأيسر", "category": "éclairage",  "price_new": 1500.0, "price_used": 500.0,  "yolo_label": "taillight_left", "name_en": "Left taillight"},
    {"name": "Feux arrière droit",     "name_ar": "الفانوس الخلفي الأيمن", "category": "éclairage",  "price_new": 1500.0, "price_used": 500.0,  "yolo_label": "taillight_right", "name_en": "Right taillight"},
    {"name": "Jante avant gauche",     "name_ar": "الجنط الأمامي الأيسر",  "category": "roues",       "price_new": 1200.0, "price_used": 400.0,  "yolo_label": "wheel_front_left", "name_en": "Front left wheel"},
    {"name": "Jante avant droite",     "name_ar": "الجنط الأمامي الأيمن",  "category": "roues",       "price_new": 1200.0, "price_used": 400.0,  "yolo_label": "wheel_front_right", "name_en": "Front right wheel"},
]


async def seed_parts(session: AsyncSession) -> None:
    result = await session.execute(select(PartModel).limit(1))
    if result.scalars().first():
        return  # déjà seedé

    for data in PARTS_DATA:
        session.add(PartModel(id=str(uuid4()), **data))
    await session.commit()


async def ensure_part_columns(conn: AsyncConnection) -> None:
    """Ajoute la colonne name_en à une base créée avant son introduction
    (create_all ne modifie pas une table existante). Sans perte de données."""
    columns = await conn.run_sync(
        lambda sync: {c["name"] for c in inspect(sync).get_columns("parts")}
    )
    if "name_en" not in columns:
        await conn.execute(text("ALTER TABLE parts ADD COLUMN name_en VARCHAR"))


async def sync_part_translations(session: AsyncSession) -> None:
    """Complète les traductions manquantes du catalogue (sans toucher aux prix)."""
    by_label = {d["yolo_label"]: d for d in PARTS_DATA}
    result = await session.execute(select(PartModel).where(PartModel.name_en.is_(None)))
    for part in result.scalars().all():
        data = by_label.get(part.yolo_label)
        if data:
            part.name_en = data["name_en"]
    await session.commit()
