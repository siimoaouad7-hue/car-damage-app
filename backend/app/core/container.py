"""Composition root du backend : crée UNE fois les services lourds ou
partagés (modèle YOLO, clients Cloudinary / Claude, sécurité) au démarrage.

Choix réel / mock (Strategy) fait ici, en un seul endroit, selon la config.
"""
import logging
from dataclasses import dataclass

from app.core.config import Settings
from app.domain.services.chat_assistant import ChatAssistant
from app.domain.services.damage_detector import DamageDetector
from app.domain.services.image_storage import ImageStorage
from app.domain.services.security import PasswordHasher, TokenIssuer, TokenVerifier

_PLACEHOLDERS = {"", "placeholder", "your-anthropic-api-key-here", None}

logger = logging.getLogger("autoscan")


@dataclass(frozen=True)
class Services:
    detector: DamageDetector
    detector_name: str  # "yolo" | "mock" (exposé par /health)
    storage: ImageStorage
    assistant: ChatAssistant
    hasher: PasswordHasher
    token_issuer: TokenIssuer
    token_verifier: TokenVerifier


def build_services(settings: Settings) -> Services:
    from app.infrastructure.security.bcrypt_hasher import BcryptPasswordHasher
    from app.infrastructure.security.jwt_tokens import JwtTokenService

    detector, detector_name = build_detector(settings)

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
        detector_name=detector_name,
        storage=storage,
        assistant=assistant,
        hasher=BcryptPasswordHasher(),
        token_issuer=tokens,
        token_verifier=tokens,
    )


def build_detector(settings: Settings) -> tuple[DamageDetector, str]:
    """Choisit le détecteur (Strategy) et logue clairement lequel est actif.

    Le mock n'est qu'un repli explicite : en mode "auto", il n'est utilisé que si
    le modèle est introuvable ; en mode "yolo", l'absence du modèle est une erreur."""
    mode = settings.DAMAGE_DETECTOR
    model_path = settings.resolved_parts_model_path()

    if mode != "mock":
        if model_path.exists():
            from app.infrastructure.cv.yolo_detector import YoloDamageDetector
            detector = YoloDamageDetector(str(model_path), settings.YOLO_CONFIDENCE)
            logger.warning(
                "Détecteur actif : YOLO (%s, %s, seuil %.2f)",
                model_path, detector.device, settings.YOLO_CONFIDENCE,
            )
            return detector, "yolo"
        if mode == "yolo":
            raise FileNotFoundError(f"Modèle YOLO introuvable : {model_path}")
        logger.warning("Modèle YOLO introuvable (%s) : repli sur le détecteur MOCK.", model_path)

    from app.infrastructure.cv.mock_detector import MockDamageDetector
    logger.warning("Détecteur actif : MOCK (résultats factices, pas d'analyse réelle)")
    return MockDamageDetector(), "mock"
