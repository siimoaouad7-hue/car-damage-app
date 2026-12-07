"""Règles de saisie côté serveur (mêmes règles et mêmes codes que l'app)."""
import re
from pathlib import Path

import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.api.v1.error_handlers import register_error_handlers
from app.api.v1.schemas.auth import LoginRequest, RegisterRequest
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


# ── Mot de passe ──────────────────────────────────────────────────────────
def test_new_password_rules():
    assert v.check_new_password("abcdefg1") == "abcdefg1"
    assert v.check_new_password("tigrebleu") == "tigrebleu"  # plus de règle lettre + chiffre
    assert v.check_new_password("93710582") == "93710582"
    assert _code(v.check_new_password, "") == "required"
    assert _code(v.check_new_password, "abc1234") == "password_too_short"
    assert _code(v.check_new_password, "123456789") == "password_common"
    assert _code(v.check_new_password, "Azerty123") == "password_common"  # sans tenir compte des majuscules
    assert _code(v.check_new_password, " abcdefg1") == "password_edge_spaces"
    assert _code(v.check_new_password, "a1" + "b" * 63) == "password_too_long"


def test_password_bcrypt_byte_limit():
    # 40 lettres arabes = 80 octets : au-delà des 72 octets de bcrypt.
    assert _code(v.check_new_password, "ب" * 40 + "1") == "password_too_long"


def test_login_password_only_required():
    assert v.check_login_password("123456") == "123456"
    assert _code(v.check_login_password, "") == "required"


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

    @app.post("/register")
    def register(data: RegisterRequest):
        return data.model_dump()

    @app.post("/login")
    def login(data: LoginRequest):
        return {"email": data.email}

    @app.post("/chat")
    def chat(data: ChatRequest):
        return {"message": data.message}

    return TestClient(app)


def test_register_valid_is_normalized():
    r = _client().post("/register", json={
        "email": " Ali@Site.MA ", "password": "abcdefg1", "full_name": " Ali   Ben ",
    })
    assert r.status_code == 200
    assert r.json() == {"email": "ali@site.ma", "password": "abcdefg1", "full_name": "Ali Ben"}


def test_register_invalid_returns_codes_without_echoing_input():
    r = _client().post("/register", json={
        "email": "ali@site", "password": "secret", "full_name": "A2",
    })
    assert r.status_code == 422
    body = r.json()
    assert body["detail"] == "Données invalides"
    assert {e["field"]: e["code"] for e in body["errors"]} == {
        "email": "email_invalid", "password": "password_too_short", "full_name": "name_invalid_chars",
    }
    assert "secret" not in r.text  # le mot de passe saisi n'est jamais renvoyé


def test_missing_field_is_required():
    r = _client().post("/login", json={"email": "ali@site.ma"})
    assert r.status_code == 422
    assert r.json()["errors"] == [{"field": "password", "code": "required"}]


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


def test_common_passwords_match_the_app():
    """La liste des mots de passe trop courants est la même des deux côtés."""
    dart = Path(__file__).resolve().parents[2] / "mobile/lib/features/auth/domain/validation/common_passwords.dart"
    app_list = set(re.findall(r"'([^']+)'", dart.read_text(encoding="utf-8").split("{", 1)[1]))
    assert len(v.COMMON_PASSWORDS) >= 200
    assert v.COMMON_PASSWORDS == app_list
