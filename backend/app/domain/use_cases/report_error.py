"""Signalement d'une erreur d'estimation par l'utilisateur."""
import uuid
from typing import List, Tuple

from app.domain.entities.error_report import ERROR_KINDS, ErrorReport
from app.domain.exceptions import AlreadyReportedError, InvalidReportError
from app.domain.repositories.error_report_repository import AbstractErrorReportRepository
from app.domain.use_cases.estimations import GetEstimationUseCase


class ReportEstimationErrorUseCase:
    def __init__(self, get_estimation: GetEstimationUseCase, reports: AbstractErrorReportRepository):
        self._get_estimation = get_estimation
        self._reports = reports

    async def execute(
        self,
        user_id: str,
        estimation_id: str,
        kinds: List[str],
        points: List[Tuple[float, float]],
        comment: str,
        photo_consent: bool,
    ) -> ErrorReport:
        # Introuvable si l'estimation n'existe pas ou appartient à un autre utilisateur.
        estimation = await self._get_estimation.execute(user_id, estimation_id)
        kinds = [k for k in ERROR_KINDS if k in kinds]  # sans doublon, ordre stable
        if not kinds:
            raise InvalidReportError("report_kind_required")
        # Un seul signalement par estimation, pour éviter les abus.
        if await self._reports.exists_for_estimation(estimation_id):
            raise AlreadyReportedError(estimation_id)
        report = ErrorReport(
            id=str(uuid.uuid4()),
            estimation_id=estimation_id,
            user_id=user_id,
            kinds=kinds,
            # Les points ne servent qu'à montrer un dégât oublié.
            points=list(points) if "missing_damage" in kinds else [],
            comment=comment.strip(),
            # Sans accord, la photo n'est pas rattachée au signalement.
            photo_url=estimation.image_url if photo_consent else None,
        )
        return await self._reports.save(report)
