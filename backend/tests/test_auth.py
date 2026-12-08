"""Comptes : le serveur décide du rôle, jamais l'app."""
import pytest

from app.domain.entities.user import User
from app.domain.exceptions import EmailNotVerifiedError, ProfileAlreadyExistsError, ProfileMissingError
from app.domain.use_cases.auth import CreateProfileUseCase, GetCurrentUserUseCase
from tests.fakes import FakeUsers, identity, user


async def test_client_and_garagist_accounts():
    users = FakeUsers()
    client = await CreateProfileUseCase(users).execute(identity("a"), " Ali ", "client")
    garage = await CreateProfileUseCase(users).execute(identity("b"), "Omar", "garagiste")
    assert (client.full_name, client.role) == ("Ali", "client")
    assert garage.role == "garagiste_pending"  # en attente de la validation admin
    assert (await GetCurrentUserUseCase(users).execute(identity("b"))).id == garage.id


async def test_profile_is_created_once_and_role_cannot_change():
    users = FakeUsers()
    await CreateProfileUseCase(users).execute(identity("a"), "Ali", "client")
    with pytest.raises(ProfileAlreadyExistsError):
        await CreateProfileUseCase(users).execute(identity("a"), "Ali", "garagiste")
    assert users.users[0].role == "client"


async def test_unverified_email_is_refused():
    users = FakeUsers(user("a"))
    with pytest.raises(EmailNotVerifiedError):
        await GetCurrentUserUseCase(users).execute(identity("a", verified=False))
    with pytest.raises(EmailNotVerifiedError):
        await CreateProfileUseCase(users).execute(identity("b", verified=False), "Ali", "client")


async def test_missing_profile():
    with pytest.raises(ProfileMissingError):
        await GetCurrentUserUseCase(FakeUsers()).execute(identity("a"))


async def test_account_from_before_firebase_is_linked_by_confirmed_email():
    from datetime import datetime

    old = User("old-id", "ali@b.ma", "Ali", "client", None, True, datetime(2026, 1, 1))
    users = FakeUsers(old)
    found = await GetCurrentUserUseCase(users).execute(identity("fb-1", email="ali@b.ma"))
    assert found.id == "old-id" and found.firebase_uid == "fb-1"  # estimations gardées
