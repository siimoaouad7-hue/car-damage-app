"""Signalement « Ce n'est pas correct » : règles métier et contrat HTTP."""
import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.api.v1.dependencies import get_report_error_use_case, get_services
from app.api.v1.error_handlers import register_error_handlers
from app.api.v1.routes import estimation
from app.domain.entities.estimation import Estimation
from app.domain.exceptions import AlreadyReportedError, InvalidReportError, NotFoundError
from app.domain.use_cases.estimations import GetEstimationUseCase
from app.domain.use_cases.report_error import ReportEstimationErrorUseCase
from app.api.v1.dependencies import get_current_user_use_case
from app.domain.use_cases.auth import GetCurrentUserUseCase
from tests.fakes import FakeEstimations, FakeReports, FakeTokens, FakeUsers, user


def _uc():
    estimations, reports = FakeEstimations(), FakeReports()
    estimations.saved.append(Estimation("e1", "u1", "https://img/e1.jpg"))
    return ReportEstimationErrorUseCase(GetEstimationUseCase(estimations), reports), reports


async def test_report_keeps_photo_only_with_consent():
    uc, reports = _uc()
    r = await uc.execute("u1", "e1", ["missing_damage"], [(0.4, 0.6)], " porte ", photo_consent=True)
    assert r.photo_url == "https://img/e1.jpg"
    assert r.points == [(0.4, 0.6)] and r.comment == "porte" and r.status == "pending"

    uc, reports = _uc()
    r = await uc.execute("u1", "e1", ["false_damage"], [(0.4, 0.6)], "", photo_consent=False)
    assert r.photo_url is None
    assert r.points == []  # les points ne servent qu'à un dégât oublié
    assert reports.saved == [r]


async def test_one_report_per_estimation():
    uc, _ = _uc()
    await uc.execute("u1", "e1", ["wrong_part"], [], "", False)
    with pytest.raises(AlreadyReportedError):
        await uc.execute("u1", "e1", ["false_damage"], [], "", False)


async def test_report_refused_for_other_user_or_without_kind():
    uc, reports = _uc()
    with pytest.raises(NotFoundError):
        await uc.execute("u2", "e1", ["wrong_part"], [], "", False)
    with pytest.raises(InvalidReportError):
        await uc.execute("u1", "e1", ["unknown"], [], "", False)
    assert reports.saved == []


class _Services:
    token_verifier = FakeTokens()


def _client() -> TestClient:
    uc, _ = _uc()
    app = FastAPI()
    register_error_handlers(app)
    app.include_router(estimation.router, prefix="/estimations")
    app.dependency_overrides[get_services] = lambda: _Services()
    app.dependency_overrides[get_report_error_use_case] = lambda: uc
    app.dependency_overrides[get_current_user_use_case] = lambda: GetCurrentUserUseCase(FakeUsers(user("u1")))
    return TestClient(app)


def test_report_route_contract():
    c, auth = _client(), {"Authorization": "Bearer tok-u1"}
    body = {"kinds": ["missing_damage"], "points": [[0.5, 0.5]], "photo_consent": True}
    r = c.post("/estimations/e1/reports", json=body, headers=auth)
    assert r.status_code == 201 and r.json()["status"] == "pending"
    assert c.post("/estimations/e1/reports", json=body, headers=auth).status_code == 409
    assert c.post("/estimations/e1/reports", json={"kinds": []}, headers=auth).status_code == 422
    bad_point = {"kinds": ["missing_damage"], "points": [[1.5, 0.2]]}
    assert c.post("/estimations/e1/reports", json=bad_point, headers=auth).status_code == 422
    too_many = {"kinds": ["missing_damage"], "points": [[0.1, 0.1]] * 6}
    assert c.post("/estimations/e1/reports", json=too_many, headers=auth).status_code == 422
    assert c.post("/estimations/e1/reports", json=body).status_code == 401
