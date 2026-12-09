"""Suppression du compte : base effacée d'un bloc, photos effacées ensuite."""
from datetime import date

import pytest
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import async_sessionmaker, create_async_engine

from app.core.database import Base
from app.domain.use_cases.auth import DeleteAccountUseCase
from app.infrastructure.database.models import (
    ChatUsageModel,
    ErrorReportModel,
    EstimationLineModel,
    EstimationModel,
    UserModel,
)
from app.infrastructure.database.user_repository import SqlUserRepository
from app.infrastructure.storage.cloudinary_storage import public_id_from_url
from tests.fakes import FakeStorage, FakeUsers, user


async def test_photos_effacees_meme_si_une_echoue():
    class Flaky(FakeStorage):
        async def delete(self, url):
            raise RuntimeError("cloudinary en panne")

    users = FakeUsers(user("u1"))
    await DeleteAccountUseCase(users, Flaky()).execute("u1")  # pas d'erreur pour l'utilisateur
    assert users.users == []

    storage = FakeStorage()
    await DeleteAccountUseCase(FakeUsers(user("u2")), storage).execute("u2")
    assert storage.deleted == ["https://img.test/u2.jpg"]


@pytest.fixture
async def session(tmp_path):
    engine = create_async_engine(f"sqlite+aiosqlite:///{tmp_path / 't.db'}")
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    async with async_sessionmaker(engine, expire_on_commit=False)() as s:
        yield s
    await engine.dispose()


def _account(uid):
    est = f"e-{uid}"
    return [
        UserModel(id=uid, email=f"{uid}@b.ma", full_name="A", role="client"),
        EstimationModel(id=est, user_id=uid, image_url=f"https://img/{uid}.jpg"),
        EstimationLineModel(estimation_id=est, part_name="p", part_label="p", confidence=1,
                            severity="minor", price_new=1, price_used=1),
        ErrorReportModel(estimation_id=est, user_id=uid, kinds=[], points=[], photo_url=f"https://img/r-{uid}.jpg"),
        ChatUsageModel(user_id=uid, day=date(2026, 12, 9), count=3),
    ]


async def test_sql_efface_tout_le_compte_et_rien_d_autre(session):
    session.add_all(_account("a") + _account("b"))
    await session.commit()

    photos = await SqlUserRepository(session).delete_with_data("a")

    assert sorted(photos) == ["https://img/a.jpg", "https://img/r-a.jpg"]
    for model in (UserModel, EstimationModel, EstimationLineModel, ErrorReportModel, ChatUsageModel):
        assert await session.scalar(select(func.count()).select_from(model)) == 1, model  # reste « b »


def test_identifiant_cloudinary():
    url = "https://res.cloudinary.com/demo/image/upload/v1712345/car_damages/abc123.jpg"
    assert public_id_from_url(url) == "car_damages/abc123"
    assert public_id_from_url("https://res.cloudinary.com/d/image/upload/car_damages/x.png") == "car_damages/x"


def test_route_delete_me():
    from fastapi import FastAPI
    from fastapi.testclient import TestClient

    from app.api.v1.dependencies import get_current_user_use_case, get_delete_account_use_case, get_services
    from app.api.v1.error_handlers import register_error_handlers
    from app.api.v1.routes.auth import router
    from app.domain.use_cases.auth import GetCurrentUserUseCase
    from tests.fakes import FakeTokens

    class _Services:
        token_verifier = FakeTokens()

    users, storage = FakeUsers(user("42")), FakeStorage()
    app = FastAPI()
    register_error_handlers(app)
    app.include_router(router, prefix="/auth")
    app.dependency_overrides[get_services] = lambda: _Services()
    app.dependency_overrides[get_current_user_use_case] = lambda: GetCurrentUserUseCase(users)
    app.dependency_overrides[get_delete_account_use_case] = lambda: DeleteAccountUseCase(users, storage)
    c = TestClient(app)

    assert c.delete("/auth/me").status_code == 401  # jamais sans jeton
    assert c.delete("/auth/me", headers={"Authorization": "Bearer tok-42"}).status_code == 204
    assert users.users == [] and storage.deleted == ["https://img.test/42.jpg"]
    assert c.delete("/auth/me", headers={"Authorization": "Bearer tok-42"}).status_code == 404
