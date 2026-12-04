from abc import ABC, abstractmethod


class PasswordHasher(ABC):
    @abstractmethod
    def hash(self, password: str) -> str: ...

    @abstractmethod
    def verify(self, password: str, hashed: str) -> bool: ...


class TokenIssuer(ABC):
    """Crée un jeton d'accès pour un utilisateur."""

    @abstractmethod
    def issue(self, user_id: str) -> str: ...


class TokenVerifier(ABC):
    """Vérifie un jeton et retourne l'identifiant utilisateur.
    Lève InvalidTokenError si le jeton est invalide ou expiré.
    (Phase 2 : implémentation Firebase ID token.)"""

    @abstractmethod
    def verify(self, token: str) -> str: ...
