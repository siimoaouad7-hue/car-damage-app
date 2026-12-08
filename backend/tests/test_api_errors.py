"""Les erreurs du domain deviennent les bons codes HTTP (contrat avec le mobile)."""
from fastapi import Depends, FastAPI
from fastapi.testclient import TestClient

from app.api.v1.dependencies import get_current_user, get_current_user_use_case, get_services
from app.api.v1.error_handlers import register_error_handlers
from app.domain.exceptions import NotFoundError, ProfileAlreadyExistsError
from app.domain.use_cases.auth import GetCurrentUserUseCase
from tests.fakes import FakeTokens, FakeUsers, user


class _Services:
    token_verifier = FakeTokens()


def _client() -> TestClient:
    app = FastAPI()
    register_error_handlers(app)
    app.dependency_overrides[get_services] = lambda: _Services()
    app.dependency_overrides[get_current_user_use_case] = lambda: GetCurrentUserUseCase(FakeUsers(user("42")))

    @app.get("/conflict")
    def conflict():
        raise ProfileAlreadyExistsError()

    @app.get("/missing")
    def missing():
        raise NotFoundError("x")

    @app.get("/me")
    def me(user_id: str = Depends(get_current_user)):
        return {"user_id": user_id}

    return TestClient(app)


def test_domain_errors_map_to_http_codes():
    c = _client()
    assert c.get("/conflict").status_code == 409
    assert c.get("/missing").status_code == 404


def test_current_user_requires_valid_token_verified_email_and_profile():
    c = _client()
    assert c.get("/me").status_code == 401
    assert c.get("/me", headers={"Authorization": "Bearer nope"}).status_code == 401
    assert c.get("/me", headers={"Authorization": "Bearer tok-unverified-42"}).status_code == 403
    assert c.get("/me", headers={"Authorization": "Bearer tok-7"}).status_code == 404  # compte à créer
    ok = c.get("/me", headers={"Authorization": "Bearer tok-42"})
    assert ok.status_code == 200 and ok.json() == {"user_id": "42"}
