from datetime import datetime
from typing import Optional
from uuid import uuid4

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.domain.entities.user import User
from app.domain.repositories.user_repository import AbstractUserRepository
from app.infrastructure.database.models import UserModel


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
        await self._session.commit()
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
