from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from sqlalchemy.orm import selectinload
from typing import List, Optional

from app.domain.entities.estimation import Estimation, EstimationLine
from app.domain.entities.damage import DetectedDamage
from app.domain.repositories.estimation_repository import AbstractEstimationRepository
from app.infrastructure.database.models import EstimationModel, EstimationLineModel


class SqlEstimationRepository(AbstractEstimationRepository):
    def __init__(self, session: AsyncSession):
        self._session = session

    async def save(self, estimation: Estimation) -> Estimation:
        model = EstimationModel(
            id=estimation.id,
            user_id=estimation.user_id,
            image_url=estimation.image_url,
            total_new=estimation.total_new,
            total_used=estimation.total_used,
            created_at=estimation.created_at,
        )
        for line in estimation.lines:
            model.lines.append(EstimationLineModel(
                part_name=line.part_name,
                part_label=line.damage.part_label,
                confidence=line.damage.confidence,
                severity=line.damage.severity,
                price_new=line.price_new,
                price_used=line.price_used,
            ))
        self._session.add(model)
        await self._session.commit()
        await self._session.refresh(model)
        return estimation

    async def get_by_id(self, estimation_id: str) -> Optional[Estimation]:
        result = await self._session.execute(
            select(EstimationModel)
            .options(selectinload(EstimationModel.lines))
            .where(EstimationModel.id == estimation_id)
        )
        model = result.scalars().first()
        return self._to_entity(model) if model else None

    async def get_by_user(self, user_id: str) -> List[Estimation]:
        result = await self._session.execute(
            select(EstimationModel)
            .options(selectinload(EstimationModel.lines))
            .where(EstimationModel.user_id == user_id)
            .order_by(EstimationModel.created_at.desc())
        )
        return [self._to_entity(m) for m in result.scalars().all()]

    @staticmethod
    def _to_entity(m: EstimationModel) -> Estimation:
        lines = []
        for l in m.lines:
            lines.append(EstimationLine(
                part_name=l.part_name,
                damage=DetectedDamage(
                    part_label=l.part_label,
                    confidence=l.confidence,
                    bbox=[],
                    severity=l.severity,
                ),
                price_new=l.price_new,
                price_used=l.price_used,
            ))
        return Estimation(
            id=m.id,
            user_id=m.user_id,
            image_url=m.image_url,
            lines=lines,
            total_new=m.total_new,
            total_used=m.total_used,
            created_at=m.created_at,
        )
