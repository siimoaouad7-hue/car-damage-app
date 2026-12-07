from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.domain.entities.error_report import ErrorReport
from app.domain.repositories.error_report_repository import AbstractErrorReportRepository
from app.infrastructure.database.models import ErrorReportModel


class SqlErrorReportRepository(AbstractErrorReportRepository):
    def __init__(self, session: AsyncSession):
        self._session = session

    async def save(self, report: ErrorReport) -> ErrorReport:
        self._session.add(ErrorReportModel(
            id=report.id,
            estimation_id=report.estimation_id,
            user_id=report.user_id,
            kinds=report.kinds,
            points=[list(p) for p in report.points],
            comment=report.comment,
            photo_url=report.photo_url,
            status=report.status,
            created_at=report.created_at,
        ))
        await self._session.commit()
        return report

    async def exists_for_estimation(self, estimation_id: str) -> bool:
        result = await self._session.execute(
            select(ErrorReportModel.id).where(ErrorReportModel.estimation_id == estimation_id)
        )
        return result.first() is not None
