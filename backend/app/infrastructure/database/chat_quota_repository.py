from datetime import date

from sqlalchemy import update
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.domain.repositories.chat_quota_repository import AbstractChatQuotaRepository
from app.infrastructure.database.models import ChatUsageModel


class SqlChatQuotaRepository(AbstractChatQuotaRepository):
    """Compteur en base (partagé entre tous les processus du serveur).
    Chaque étape est une seule requête atomique : deux messages envoyés en
    même temps ne peuvent pas dépasser le plafond."""

    def __init__(self, session: AsyncSession):
        self._session = session

    async def try_consume(self, user_id: str, day: date, limit: int) -> bool:
        if await self._increment(user_id, day, limit):
            return True
        if limit < 1:
            return False
        try:
            self._session.add(ChatUsageModel(user_id=user_id, day=day, count=1))
            await self._session.commit()
            return True
        except IntegrityError:
            # Ligne créée entre-temps (message envoyé en même temps) : on réessaie.
            await self._session.rollback()
            return await self._increment(user_id, day, limit)

    async def _increment(self, user_id: str, day: date, limit: int) -> bool:
        result = await self._session.execute(
            update(ChatUsageModel)
            .where(ChatUsageModel.user_id == user_id, ChatUsageModel.day == day,
                   ChatUsageModel.count < limit)
            .values(count=ChatUsageModel.count + 1)
        )
        await self._session.commit()
        return result.rowcount == 1
