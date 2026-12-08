from abc import ABC, abstractmethod
from datetime import date


class AbstractChatQuotaRepository(ABC):
    @abstractmethod
    async def try_consume(self, user_id: str, day: date, limit: int) -> bool:
        """Compte un message de plus pour ce jour ; False si le plafond est déjà atteint."""
