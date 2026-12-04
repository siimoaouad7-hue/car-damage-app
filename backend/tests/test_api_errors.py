"""Les erreurs du domain deviennent les bons codes HTTP (contrat avec le mobile)."""
from fastapi import Depends, FastAPI
from fastapi.testclient import TestClient

from app.api.v1.dependencies import get_current_user, get_services
from app.api.v1.error_handlers import register_error_handlers
from app.domain.exceptions import EmailAlreadyUsedError, InvalidCredentialsError, NotFoundError
from tests.fakes import FakeTokens


class _Services:
    token_verifier = FakeTokens()


def _client() -> TestClient:
    app = FastAPI()
    register_error_handlers(app)
    app.dependency_overrides[get_services] = lambda: _Services()

    @app.get("/conflict")
    def conflict():
        raise EmailAlreadyUsedError("a@b.ma")

    @app.get("/bad-login")
    def bad_login():
        raise InvalidCredentialsError()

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
    r = c.get("/bad-login")
    assert r.status_code == 401 and r.json() == {"detail": "Email ou mot de passe incorrect"}
    assert c.get("/missing").status_code == 404


def test_current_user_requires_valid_token():
    c = _client()
    assert c.get("/me").status_code == 401
    assert c.get("/me", headers={"Authorization": "Bearer nope"}).status_code == 401
    ok = c.get("/me", headers={"Authorization": "Bearer tok-42"})
    assert ok.status_code == 200 and ok.json() == {"user_id": "42"}
