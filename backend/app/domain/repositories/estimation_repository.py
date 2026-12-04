from abc import ABC, abstractmethod
from typing import List, Optional
from app.domain.entities.estimation import Estimation


class AbstractEstimationRepository(ABC):
    @abstractmethod
    async def save(self, estimation: Estimation) -> Estimation:
        ...

    @abstractmethod
    async def get_by_id(self, estimation_id: str) -> Optional[Estimation]:
        ...

    @abstractmethod
    async def get_by_user(self, user_id: str) -> List[Estimation]:
        ...
