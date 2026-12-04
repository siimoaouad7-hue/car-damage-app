"""Use cases d'authentification (inscription, connexion)."""
from dataclasses import dataclass

from app.domain.entities.user import User
from app.domain.exceptions import EmailAlreadyUsedError, InvalidCredentialsError
from app.domain.repositories.user_repository import AbstractUserRepository
from app.domain.services.security import PasswordHasher, TokenIssuer


@dataclass
class AuthResult:
    user: User
    access_token: str


class RegisterUserUseCase:
    def __init__(self, users: AbstractUserRepository, hasher: PasswordHasher, tokens: TokenIssuer):
        self._users = users
        self._hasher = hasher
        self._tokens = tokens

    async def execute(self, email: str, password: str, full_name: str) -> AuthResult:
        if await self._users.get_by_email(email):
            raise EmailAlreadyUsedError(email)
        user = await self._users.create(
            email=email,
            full_name=full_name.strip(),
            hashed_password=self._hasher.hash(password),
        )
        return AuthResult(user=user, access_token=self._tokens.issue(user.id))


class LoginUserUseCase:
    def __init__(self, users: AbstractUserRepository, hasher: PasswordHasher, tokens: TokenIssuer):
        self._users = users
        self._hasher = hasher
        self._tokens = tokens

    async def execute(self, email: str, password: str) -> AuthResult:
        user = await self._users.get_by_email(email)
        if not user or not self._hasher.verify(password, user.hashed_password):
            raise InvalidCredentialsError()
        return AuthResult(user=user, access_token=self._tokens.issue(user.id))
