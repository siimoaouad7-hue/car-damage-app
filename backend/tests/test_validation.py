"""Règles de saisie côté serveur (mêmes règles et mêmes codes que l'app)."""
import re
from pathlib import Path

import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.api.v1.error_handlers import register_error_handlers
from app.api.v1.schemas.auth import ProfileRequest
from app.api.v1.schemas.chat import ChatRequest
from app.core import validation as v


def _code(fn, value):
    with pytest.raises(v.FieldRuleError) as e:
        fn(value)
    return e.value.code


# ── Email ─────────────────────────────────────────────────────────────────
@pytest.mark.parametrize("ok", ["ali@site.ma", " Ali.Ben@Gmail.COM ", "a+tag@sub.domaine.co"])
def test_email_ok(ok):
    assert v.normalize_email(ok) == ok.strip().lower()


@pytest.mark.parametrize("bad", [
    "ali", "ali@", "ali@site", "a li@site.ma", ".ali@site.ma", "a..li@site.ma",
    "ali@-site.ma", "ali@site.m", "ali@@site.ma", "ali@site.123",
])
def test_email_invalid(bad):
    assert _code(v.normalize_email, bad) == "email_invalid"


def test_email_limits():
    assert _code(v.normalize_email, "  ") == "required"
    assert _code(v.normalize_email, "a" * 65 + "@site.ma") == "email_invalid"
    assert _code(v.normalize_email, "a" * 250 + "@site.ma") == "email_too_long"


# ── Nom ───────────────────────────────────────────────────────────────────
@pytest.mark.parametrize("ok", ["Ali", "Jean-Pierre", "O'Brien", "Hélène Dubois", "محمد العلوي", "مُحَمَّد"])
def test_name_ok(ok):
    assert v.normalize_name(ok) == ok


def test_name_rules():
    assert v.normalize_name("  Ali   Ben ") == "Ali Ben"
    assert _code(v.normalize_name, " ") == "required"
    assert _code(v.normalize_name, "A") == "name_too_short"
    assert _code(v.normalize_name, "A'") == "name_too_short"
    assert _code(v.normalize_name, "Ali2") == "name_invalid_chars"
    assert _code(v.normalize_name, "Ali 😀") == "name_invalid_chars"
    assert _code(v.normalize_name, "a" * 51) == "name_too_long"


# ── Téléphone et OTP ──────────────────────────────────────────────────────
@pytest.mark.parametrize("raw", ["0612345678", "+212 6 12 34 56 78", "612345678", "06-12-34-56-78"])
def test_phone_ok(raw):
    assert v.normalize_moroccan_phone(raw) == "+212612345678"


@pytest.mark.parametrize("raw", ["0812345678", "061234567", "06123456789"])
def test_phone_invalid(raw):
    assert _code(v.normalize_moroccan_phone, raw) == "phone_invalid"


def test_otp():
    assert v.check_otp("123456") == "123456"
    for bad in ["12345", "1234567", "12a456"]:
        assert _code(v.check_otp, bad) == "otp_invalid"


# ── API : réponse 422 ─────────────────────────────────────────────────────
def _client() -> TestClient:
    app = FastAPI()
    register_error_handlers(app)

    @app.post("/profile")
    def profile(data: ProfileRequest):
        return data.model_dump()

    @app.post("/chat")
    def chat(data: ChatRequest):
        return {"message": data.message}

    return TestClient(app)


def test_profile_valid_is_normalized():
    r = _client().post("/profile", json={"full_name": " Ali   Ben ", "account_type": "garagiste"})
    assert r.status_code == 200
    assert r.json() == {"full_name": "Ali Ben", "account_type": "garagiste"}
    assert _client().post("/profile", json={"full_name": "Ali"}).json()["account_type"] == "client"


def test_profile_invalid_returns_codes():
    r = _client().post("/profile", json={"full_name": "A2", "account_type": "admin"})
    assert r.status_code == 422
    body = r.json()
    assert body["detail"] == "Données invalides"
    # On ne peut pas se donner le rôle admin (ni garagiste validé) soi-même.
    assert {e["field"]: e["code"] for e in body["errors"]} == {
        "full_name": "name_invalid_chars", "account_type": "account_type_invalid",
    }


def test_missing_field_is_required():
    r = _client().post("/profile", json={})
    assert r.status_code == 422
    assert r.json()["errors"] == [{"field": "full_name", "code": "required"}]


def test_chat_message_rules():
    c = _client()
    assert c.post("/chat", json={"message": "  Bonjour  "}).json() == {"message": "Bonjour"}
    assert c.post("/chat", json={"message": "   "}).status_code == 422
    assert c.post("/chat", json={"message": "a" * 1001}).status_code == 422


def test_codes_match_the_app():
    """Une seule liste de règles : chaque code du serveur existe dans l'app."""
    dart = Path(__file__).resolve().parents[2] / "mobile/lib/features/auth/domain/validation/auth_field_error.dart"
    app_codes = set(re.findall(r"\w+\('([a-z_]+)'\)", dart.read_text(encoding="utf-8")))
    assert v.RULE_CODES <= app_codes
