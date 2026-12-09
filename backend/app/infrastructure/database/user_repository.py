from datetime import datetime
from typing import Optional
from uuid import uuid4

from sqlalchemy import delete, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.domain.entities.user import User
from app.domain.exceptions import ProfileAlreadyExistsError
from app.domain.repositories.user_repository import AbstractUserRepository
from app.infrastructure.database.models import (
    ChatUsageModel,
    ErrorReportModel,
    EstimationLineModel,
    EstimationModel,
    UserModel,
)


class SqlUserRepository(AbstractUserRepository):
    def __init__(self, session: AsyncSession):
        self._session = session

    async def create(self, firebase_uid: str, email: str, full_name: str, role: str) -> User:
        model = UserModel(
            id=str(uuid4()),
            firebase_uid=firebase_uid,
            email=email,
            full_name=full_name,
            role=role,
            is_active=True,
            created_at=datetime.utcnow(),
        )
        self._session.add(model)
        try:
            await self._session.commit()
        except IntegrityError:  # double appui : même uid ou même e-mail en même temps
            await self._session.rollback()
            raise ProfileAlreadyExistsError()
        return self._to_entity(model)

    async def get_by_firebase_uid(self, firebase_uid: str) -> Optional[User]:
        return await self._first(UserModel.firebase_uid == firebase_uid)

    async def get_by_email(self, email: str) -> Optional[User]:
        return await self._first(UserModel.email == email)

    async def link_firebase_uid(self, user_id: str, firebase_uid: str) -> User:
        model = await self._session.get(UserModel, user_id)
        model.firebase_uid = firebase_uid
        await self._session.commit()
        return self._to_entity(model)

    async def delete_with_data(self, user_id: str) -> list[str]:
        estimations = select(EstimationModel.id).where(EstimationModel.user_id == user_id)
        photos = list((await self._session.execute(
            select(EstimationModel.image_url).where(EstimationModel.user_id == user_id))).scalars())
        photos += [u for u in (await self._session.execute(
            select(ErrorReportModel.photo_url).where(ErrorReportModel.user_id == user_id))).scalars() if u]
        # Une seule transaction : tout ou rien.
        await self._session.execute(delete(ErrorReportModel).where(ErrorReportModel.user_id == user_id))
        await self._session.execute(delete(EstimationLineModel).where(EstimationLineModel.estimation_id.in_(estimations)))
        await self._session.execute(delete(EstimationModel).where(EstimationModel.user_id == user_id))
        await self._session.execute(delete(ChatUsageModel).where(ChatUsageModel.user_id == user_id))
        await self._session.execute(delete(UserModel).where(UserModel.id == user_id))
        await self._session.commit()
        return photos

    async def _first(self, condition) -> Optional[User]:
        result = await self._session.execute(select(UserModel).where(condition))
        model = result.scalars().first()
        return self._to_entity(model) if model else None

    @staticmethod
    def _to_entity(m: UserModel) -> User:
        return User(
            id=m.id,
            email=m.email,
            full_name=m.full_name,
            role=m.role,
            firebase_uid=m.firebase_uid,
            is_active=m.is_active,
            created_at=m.created_at,
        )
