from abc import ABC, abstractmethod
from typing import List, Optional
from app.domain.entities.part import Part


class AbstractPartRepository(ABC):
    @abstractmethod
    async def get_by_yolo_label(self, label: str) -> Optional[Part]: ...

    @abstractmethod
    async def get_by_id(self, part_id: str) -> Optional[Part]: ...

    @abstractmethod
    async def get_all(self) -> List[Part]: ...

    @abstractmethod
    async def search(self, query: str) -> List[Part]: ...
