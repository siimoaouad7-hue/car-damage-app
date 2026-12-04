"""Lecture des estimations d'un utilisateur."""
from typing import List

from app.domain.entities.estimation import Estimation
from app.domain.exceptions import NotFoundError
from app.domain.repositories.estimation_repository import AbstractEstimationRepository


class GetUserEstimationsUseCase:
    def __init__(self, estimations: AbstractEstimationRepository):
        self._estimations = estimations

    async def execute(self, user_id: str) -> List[Estimation]:
        return await self._estimations.get_by_user(user_id)


class GetEstimationUseCase:
    def __init__(self, estimations: AbstractEstimationRepository):
        self._estimations = estimations

    async def execute(self, user_id: str, estimation_id: str) -> Estimation:
        estimation = await self._estimations.get_by_id(estimation_id)
        # Une estimation d'un autre utilisateur est traitée comme introuvable.
        if not estimation or estimation.user_id != user_id:
            raise NotFoundError(estimation_id)
        return estimation
