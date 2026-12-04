from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, or_
from typing import List, Optional

from app.domain.entities.part import Part
from app.domain.repositories.part_repository import AbstractPartRepository
from app.infrastructure.database.models import PartModel


class SqlPartRepository(AbstractPartRepository):
    def __init__(self, session: AsyncSession):
        self._session = session

    async def get_by_yolo_label(self, label: str) -> Optional[Part]:
        result = await self._session.execute(
            select(PartModel).where(PartModel.yolo_label == label)
        )
        model = result.scalars().first()
        return self._to_entity(model) if model else None

    async def get_by_id(self, part_id: str) -> Optional[Part]:
        model = await self._session.get(PartModel, part_id)
        return self._to_entity(model) if model else None

    async def get_all(self) -> List[Part]:
        result = await self._session.execute(select(PartModel))
        return [self._to_entity(m) for m in result.scalars().all()]

    async def search(self, query: str) -> List[Part]:
        q = f"%{query}%"
        result = await self._session.execute(
            select(PartModel).where(
                or_(PartModel.name.ilike(q), PartModel.name_ar.ilike(q), PartModel.category.ilike(q))
            )
        )
        return [self._to_entity(m) for m in result.scalars().all()]

    @staticmethod
    def _to_entity(m: PartModel) -> Part:
        return Part(
            id=m.id,
            name=m.name,
            name_ar=m.name_ar,
            category=m.category,
            price_new=m.price_new,
            price_used=m.price_used,
            yolo_label=m.yolo_label,
            name_en=m.name_en,
        )
