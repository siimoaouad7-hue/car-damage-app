from typing import Callable

from pydantic import BaseModel, field_validator
from pydantic_core import PydanticCustomError

from app.core import validation as rules


def _apply(rule: Callable[[str], str], value: str) -> str:
    """Applique une règle pure ; son code devient le type d'erreur Pydantic,
    renvoyé tel quel au mobile dans la réponse 422."""
    try:
        return rule(value)
    except rules.FieldRuleError as e:
        raise PydanticCustomError(e.code, e.code) from None


class RegisterRequest(BaseModel):
    email: str
    password: str
    full_name: str

    @field_validator("email")
    @classmethod
    def _email(cls, v: str) -> str:
        return _apply(rules.normalize_email, v)

    @field_validator("password")
    @classmethod
    def _password(cls, v: str) -> str:
        return _apply(rules.check_new_password, v)

    @field_validator("full_name")
    @classmethod
    def _name(cls, v: str) -> str:
        return _apply(rules.normalize_name, v)


class LoginRequest(BaseModel):
    email: str
    password: str

    @field_validator("email")
    @classmethod
    def _email(cls, v: str) -> str:
        return _apply(rules.normalize_email, v)

    @field_validator("password")
    @classmethod
    def _password(cls, v: str) -> str:
        return _apply(rules.check_login_password, v)


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user_id: str
    full_name: str
    email: str
