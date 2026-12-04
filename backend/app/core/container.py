"""Composition root du backend : crée UNE fois les services lourds ou
partagés (modèle YOLO, clients Cloudinary / Claude, sécurité) au démarrage.

Choix réel / mock (Strategy) fait ici, en un seul endroit, selon la config.
"""
import os
from dataclasses import dataclass

from app.core.config import Settings
from app.domain.services.chat_assistant import ChatAssistant
from app.domain.services.damage_detector import DamageDetector
from app.domain.services.image_storage import ImageStorage
from app.domain.services.security import PasswordHasher, TokenIssuer, TokenVerifier

_PLACEHOLDERS = {"", "placeholder", "your-anthropic-api-key-here", None}


@dataclass(frozen=True)
class Services:
    detector: DamageDetector
    storage: ImageStorage
    assistant: ChatAssistant
    hasher: PasswordHasher
    token_issuer: TokenIssuer
    token_verifier: TokenVerifier


def build_services(settings: Settings) -> Services:
    from app.infrastructure.security.bcrypt_hasher import BcryptPasswordHasher
    from app.infrastructure.security.jwt_tokens import JwtTokenService

    if os.path.exists(settings.YOLO_MODEL_PATH):
        from app.infrastructure.cv.yolo_detector import YoloDamageDetector
        detector: DamageDetector = YoloDamageDetector(settings.YOLO_MODEL_PATH)
    else:
        from app.infrastructure.cv.mock_detector import MockDamageDetector
        detector = MockDamageDetector()

    if settings.CLOUDINARY_API_KEY in _PLACEHOLDERS:
        from app.infrastructure.storage.local_storage import LocalImageStorage
        storage: ImageStorage = LocalImageStorage()
    else:
        from app.infrastructure.storage.cloudinary_storage import CloudinaryImageStorage
        storage = CloudinaryImageStorage(
            settings.CLOUDINARY_CLOUD_NAME,
            settings.CLOUDINARY_API_KEY,
            settings.CLOUDINARY_API_SECRET,
        )

    if settings.ANTHROPIC_API_KEY in _PLACEHOLDERS:
        from app.infrastructure.ai.mock_assistant import MockChatAssistant
        assistant: ChatAssistant = MockChatAssistant()
    else:
        from app.infrastructure.ai.claude_assistant import ClaudeChatAssistant
        assistant = ClaudeChatAssistant(settings.ANTHROPIC_API_KEY, settings.CLAUDE_MODEL)

    tokens = JwtTokenService(
        settings.SECRET_KEY, settings.ALGORITHM, settings.ACCESS_TOKEN_EXPIRE_MINUTES
    )
    return Services(
        detector=detector,
        storage=storage,
        assistant=assistant,
        hasher=BcryptPasswordHasher(),
        token_issuer=tokens,
        token_verifier=tokens,
    )
