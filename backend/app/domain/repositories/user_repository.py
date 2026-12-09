from abc import ABC, abstractmethod
from typing import Optional

from app.domain.entities.user import User


class AbstractUserRepository(ABC):
    @abstractmethod
    async def create(self, firebase_uid: str, email: str, full_name: str, role: str) -> User: ...

    @abstractmethod
    async def get_by_firebase_uid(self, firebase_uid: str) -> Optional[User]: ...

    @abstractmethod
    async def get_by_email(self, email: str) -> Optional[User]: ...

    @abstractmethod
    async def link_firebase_uid(self, user_id: str, firebase_uid: str) -> User: ...

    @abstractmethod
    async def delete_with_data(self, user_id: str) -> list[str]:
        """Efface le compte et toutes ses données ; rend les URL des photos à effacer."""
