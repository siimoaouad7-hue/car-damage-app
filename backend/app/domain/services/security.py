from abc import ABC, abstractmethod
from dataclasses import dataclass


@dataclass(frozen=True)
class VerifiedIdentity:
    """Ce que garantit un jeton vérifié (Firebase) : qui est l'utilisateur."""
    uid: str
    email: str
    email_verified: bool
    name: str = ""


class TokenVerifier(ABC):
    """Vérifie un jeton de connexion à chaque requête (jamais de confiance à l'app).
    Lève InvalidTokenError si le jeton est invalide, expiré ou révoqué."""

    @abstractmethod
    def verify(self, token: str) -> VerifiedIdentity: ...
