"""Catalogue des pièces (prix neuf / occasion en MAD)."""
from typing import List, Optional

from app.domain.entities.part import Part
from app.domain.exceptions import NotFoundError
from app.domain.repositories.part_repository import AbstractPartRepository


class ListPartsUseCase:
    def __init__(self, parts: AbstractPartRepository):
        self._parts = parts

    async def execute(self, search: Optional[str] = None) -> List[Part]:
        return await (self._parts.search(search) if search else self._parts.get_all())


class GetPartUseCase:
    def __init__(self, parts: AbstractPartRepository):
        self._parts = parts

    async def execute(self, part_id: str) -> Part:
        part = await self._parts.get_by_id(part_id)
        if not part:
            raise NotFoundError(part_id)
        return part
