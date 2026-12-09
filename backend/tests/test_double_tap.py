"""Double appui : la contrainte unique de la base répond 409, jamais 500."""
import pytest
from sqlalchemy.ext.asyncio import async_sessionmaker, create_async_engine

from app.core.database import Base
from app.domain.entities.error_report import ErrorReport
from app.domain.exceptions import AlreadyReportedError, ProfileAlreadyExistsError
from app.infrastructure.database.error_report_repository import SqlErrorReportRepository
from app.infrastructure.database.models import EstimationModel, UserModel
from app.infrastructure.database.user_repository import SqlUserRepository


@pytest.fixture
async def session(tmp_path):
    engine = create_async_engine(f"sqlite+aiosqlite:///{tmp_path / 't.db'}")
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    async with async_sessionmaker(engine, expire_on_commit=False)() as s:
        yield s
    await engine.dispose()


async def test_profil_cree_deux_fois(session):
    users = SqlUserRepository(session)
    await users.create("uid-1", "a@b.ma", "Ali", "client")
    with pytest.raises(ProfileAlreadyExistsError):
        await users.create("uid-1", "a@b.ma", "Ali", "client")
    assert await users.get_by_email("a@b.ma")  # la session reste utilisable


async def test_signalement_envoye_deux_fois(session):
    session.add_all([UserModel(id="u", email="u@b.ma", full_name="U"),
                     EstimationModel(id="e", user_id="u", image_url="x")])
    await session.commit()
    reports = SqlErrorReportRepository(session)

    def report(i):
        return ErrorReport(id=f"r{i}", estimation_id="e", user_id="u", kinds=["other"],
                           points=[], comment="", photo_url=None)

    await reports.save(report(1))
    with pytest.raises(AlreadyReportedError):
        await reports.save(report(2))
