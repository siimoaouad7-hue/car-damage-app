from abc import ABC, abstractmethod

from app.domain.entities.error_report import ErrorReport


class AbstractErrorReportRepository(ABC):
    @abstractmethod
    async def save(self, report: ErrorReport) -> ErrorReport: ...

    @abstractmethod
    async def exists_for_estimation(self, estimation_id: str) -> bool: ...
