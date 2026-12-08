from typing import Literal

from pydantic import BaseModel, ConfigDict, field_validator
from pydantic_core import PydanticCustomError

from app.core import validation as rules


class ProfileRequest(BaseModel):
    """Création du compte MaScan. L'e-mail et l'identité viennent du jeton
    Firebase vérifié, jamais de ce corps ; le rôle est déduit par le serveur."""
    full_name: str
    account_type: Literal["client", "garagiste"] = "client"

    @field_validator("full_name")
    @classmethod
    def _name(cls, v: str) -> str:
        try:
            return rules.normalize_name(v)
        except rules.FieldRuleError as e:
            # Son code devient le type d'erreur, renvoyé tel quel au mobile (422).
            raise PydanticCustomError(e.code, e.code) from None


class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    email: str
    full_name: str
    role: str
