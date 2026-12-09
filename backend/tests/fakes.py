"""Fausses implémentations en mémoire des interfaces du domain.

Grâce à l'inversion des dépendances, les use cases se testent sans base de
données, sans YOLO, sans Cloudinary et sans Claude."""
from app.domain.entities.error_report import ErrorReport
from app.domain.repositories.error_report_repository import AbstractErrorReportRepository
from datetime import datetime
from typing import Dict, List, Optional

from app.domain.entities.damage import DetectedDamage
from app.domain.entities.estimation import Estimation
from app.domain.entities.part import Part
from app.domain.entities.user import User
from app.domain.exceptions import InvalidTokenError
from app.domain.repositories.chat_quota_repository import AbstractChatQuotaRepository
from app.domain.repositories.estimation_repository import AbstractEstimationRepository
from app.domain.repositories.part_repository import AbstractPartRepository
from app.domain.repositories.user_repository import AbstractUserRepository
from app.domain.services.chat_assistant import ChatAssistant
from app.domain.services.damage_detector import DamageDetector
from app.domain.services.image_storage import ImageStorage
from app.domain.services.security import TokenVerifier, VerifiedIdentity


class FakeUsers(AbstractUserRepository):
    def __init__(self, *users: User):
        self.users: List[User] = list(users)

    async def create(self, firebase_uid, email, full_name, role):
        user = User(str(len(self.users) + 1), email, full_name, role, firebase_uid, True, datetime(2026, 1, 1))
        self.users.append(user)
        return user

    async def get_by_firebase_uid(self, firebase_uid):
        return next((u for u in self.users if u.firebase_uid == firebase_uid), None)

    async def get_by_email(self, email):
        return next((u for u in self.users if u.email == email), None)

    async def link_firebase_uid(self, user_id, firebase_uid):
        user = next(u for u in self.users if u.id == user_id)
        user.firebase_uid = firebase_uid
        return user

    async def delete_with_data(self, user_id):
        self.users = [u for u in self.users if u.id != user_id]
        return [f"https://img.test/{user_id}.jpg"]


def user(uid: str, role: str = "client") -> User:
    """Compte MaScan déjà créé, d'identifiant = uid Firebase (pratique en test)."""
    return User(uid, f"{uid}@b.ma", "Ali", role, uid, True, datetime(2026, 1, 1))


def identity(uid: str = "u1", verified: bool = True, email: str = "") -> VerifiedIdentity:
    return VerifiedIdentity(uid=uid, email=email or f"{uid}@b.ma", email_verified=verified)


class FakeTokens(TokenVerifier):
    """« tok-<uid> » est un jeton valide ; « tok-unverified-<uid> » : e-mail non confirmé."""

    def verify(self, token):
        if not token.startswith("tok-"):
            raise InvalidTokenError()
        uid = token[4:]
        return identity(uid.removeprefix("unverified-"), verified=not uid.startswith("unverified-"))


class FakeParts(AbstractPartRepository):
    def __init__(self, parts: List[Part]):
        self._parts = parts

    async def get_by_yolo_label(self, label):
        return next((p for p in self._parts if p.yolo_label == label), None)

    async def get_by_id(self, part_id):
        return next((p for p in self._parts if p.id == part_id), None)

    async def get_all(self):
        return list(self._parts)

    async def search(self, query):
        return [p for p in self._parts if query.lower() in p.name.lower()]


class FakeEstimations(AbstractEstimationRepository):
    def __init__(self):
        self.saved: List[Estimation] = []

    async def save(self, estimation):
        self.saved.append(estimation)
        return estimation

    async def get_by_id(self, estimation_id) -> Optional[Estimation]:
        return next((e for e in self.saved if e.id == estimation_id), None)

    async def get_by_user(self, user_id):
        return [e for e in self.saved if e.user_id == user_id]


class FakeDetector(DamageDetector):
    def __init__(self, damages: List[DetectedDamage]):
        self._damages = damages

    def detect(self, image_bytes):
        return list(self._damages)


class FakeStorage(ImageStorage):
    def __init__(self):
        self.uploads = 0
        self.deleted: list = []

    async def upload(self, image_bytes):
        self.uploads += 1
        return "https://img.test/1.jpg"

    async def delete(self, url):
        self.deleted.append(url)


# Débuts de fichiers valides (signatures) pour les tests d'analyse.
JPEG = b"\xff\xd8\xff\xe0" + b"0" * 16
PNG = b"\x89PNG\r\n\x1a\n" + b"0" * 16
WEBP = b"RIFF\x00\x00\x00\x00WEBPVP8 "


class FakeAssistant(ChatAssistant):
    def __init__(self):
        self.calls = []

    async def reply(self, user_message, history, estimation_context="", language="fr"):
        self.calls.append((user_message, history, estimation_context))
        self.language = language
        return "ok"


class FakeReports(AbstractErrorReportRepository):
    def __init__(self):
        self.saved: List[ErrorReport] = []

    async def save(self, report):
        self.saved.append(report)
        return report

    async def exists_for_estimation(self, estimation_id):
        return any(r.estimation_id == estimation_id for r in self.saved)


class FakeQuota(AbstractChatQuotaRepository):
    def __init__(self):
        self.counts = {}

    async def try_consume(self, user_id, day, limit):
        key = (user_id, day)
        if self.counts.get(key, 0) >= limit:
            return False
        self.counts[key] = self.counts.get(key, 0) + 1
        return True
