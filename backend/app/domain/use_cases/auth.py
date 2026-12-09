"""Comptes : Firebase prouve QUI est l'utilisateur ; le serveur décide de son rôle."""
import logging

from app.domain.entities.user import ROLE_CLIENT, ROLE_GARAGIST_PENDING, User
from app.domain.exceptions import (
    EmailNotVerifiedError,
    ProfileAlreadyExistsError,
    ProfileMissingError,
)
from app.domain.repositories.user_repository import AbstractUserRepository
from app.domain.services.image_storage import ImageStorage
from app.domain.services.security import VerifiedIdentity

logger = logging.getLogger(__name__)

# Seuls types de compte qu'un utilisateur peut choisir ; jamais « garagiste »
# validé ni « admin » (donnés par un admin, côté serveur).
ROLE_FOR_ACCOUNT_TYPE = {"client": ROLE_CLIENT, "garagiste": ROLE_GARAGIST_PENDING}


def _require_verified(identity: VerifiedIdentity) -> None:
    if not identity.email_verified:
        raise EmailNotVerifiedError()


class GetCurrentUserUseCase:
    """Retrouve le compte MaScan d'un jeton vérifié."""

    def __init__(self, users: AbstractUserRepository):
        self._users = users

    async def execute(self, identity: VerifiedIdentity) -> User:
        _require_verified(identity)
        user = await self._users.get_by_firebase_uid(identity.uid)
        if user:
            return user
        # Compte créé avant Firebase : même adresse, confirmée par Firebase,
        # donc on le rattache et on garde ses estimations.
        legacy = await self._users.get_by_email(identity.email)
        if legacy and legacy.firebase_uid is None:
            return await self._users.link_firebase_uid(legacy.id, identity.uid)
        raise ProfileMissingError()


class CreateProfileUseCase:
    """Crée le compte MaScan une seule fois, avec le type choisi à l'accueil."""

    def __init__(self, users: AbstractUserRepository):
        self._users = users

    async def execute(self, identity: VerifiedIdentity, full_name: str, account_type: str) -> User:
        _require_verified(identity)
        if await self._users.get_by_firebase_uid(identity.uid) or await self._users.get_by_email(identity.email):
            raise ProfileAlreadyExistsError()
        return await self._users.create(
            firebase_uid=identity.uid,
            email=identity.email,
            full_name=full_name.strip(),
            role=ROLE_FOR_ACCOUNT_TYPE[account_type],
        )


class DeleteAccountUseCase:
    """Supprime le compte MaScan et ses données (loi 09-08, Google Play, App Store).

    Le compte Firebase est supprimé ensuite par l'app : le serveur n'a pas de clé
    de compte de service et n'en a pas besoin.
    """

    def __init__(self, users: AbstractUserRepository, storage: ImageStorage):
        self._users = users
        self._storage = storage

    async def execute(self, user_id: str) -> None:
        for url in await self._users.delete_with_data(user_id):
            try:
                await self._storage.delete(url)
            except Exception:  # la base est déjà effacée : on note la photo restée
                logger.exception("Photo non effacée après suppression de compte : %s", url)
