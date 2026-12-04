from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from typing import Optional
from uuid import uuid4
from datetime import datetime

from app.domain.entities.user import User
from app.domain.repositories.user_repository import AbstractUserRepository
from app.infrastructure.database.models import UserModel


class SqlUserRepository(AbstractUserRepository):
    def __init__(self, session: AsyncSession):
        self._session = session

    async def create(self, email: str, full_name: str, hashed_password: str) -> User:
        model = UserModel(
            id=str(uuid4()),
            email=email,
            full_name=full_name,
            hashed_password=hashed_password,
            is_active=True,
            created_at=datetime.utcnow(),
        )
        self._session.add(model)
        await self._session.commit()
        await self._session.refresh(model)
        return self._to_entity(model)

    async def get_by_email(self, email: str) -> Optional[User]:
        result = await self._session.execute(select(UserModel).where(UserModel.email == email))
        model = result.scalars().first()
        return self._to_entity(model) if model else None

    async def get_by_id(self, user_id: str) -> Optional[User]:
        result = await self._session.execute(select(UserModel).where(UserModel.id == user_id))
        model = result.scalars().first()
        return self._to_entity(model) if model else None

    @staticmethod
    def _to_entity(m: UserModel) -> User:
        return User(
            id=m.id,
            email=m.email,
            full_name=m.full_name,
            hashed_password=m.hashed_password,
            is_active=m.is_active,
            created_at=m.created_at,
        )
