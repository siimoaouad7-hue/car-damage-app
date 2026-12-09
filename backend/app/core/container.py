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
from app.domain.services.security import TokenVerifier

_PLACEHOLDERS = {"", "placeholder", "your-anthropic-api-key-here", None}

logger = logging.getLogger("mascan")


@dataclass(frozen=True)
class Services:
    detector: DamageDetector
    detector_name: str  # "yolo" | "mock" (exposé par /health)
    storage: ImageStorage
    assistant: ChatAssistant
    token_verifier: TokenVerifier


def build_services(settings: Settings) -> Services:
    from app.infrastructure.security.firebase_verifier import FirebaseTokenVerifier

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

    if settings.IA_CHATBOT == "ollama":
        from app.infrastructure.ai.ollama_assistant import OllamaChatAssistant
        assistant: ChatAssistant = OllamaChatAssistant(settings.OLLAMA_URL, settings.OLLAMA_MODEL)
    elif settings.ANTHROPIC_API_KEY in _PLACEHOLDERS:
        from app.infrastructure.ai.mock_assistant import MockChatAssistant
        assistant = MockChatAssistant()
    else:
        from app.infrastructure.ai.claude_assistant import ClaudeChatAssistant
        assistant = ClaudeChatAssistant(settings.ANTHROPIC_API_KEY, settings.CLAUDE_MODEL)

    if settings.FIREBASE_AUTH_EMULATOR_HOST:
        if settings.ENVIRONMENT == "production":
            raise RuntimeError("FIREBASE_AUTH_EMULATOR_HOST interdit en production")
        from app.infrastructure.security.firebase_verifier import FirebaseEmulatorTokenVerifier
        logger.warning("Émulateur Firebase : jetons NON signés acceptés (développement seulement)")
        token_verifier: TokenVerifier = FirebaseEmulatorTokenVerifier(settings.FIREBASE_PROJECT_ID)
    else:
        token_verifier = FirebaseTokenVerifier(settings.FIREBASE_PROJECT_ID)

    return Services(
        detector=detector,
        detector_name=detector_name,
        storage=storage,
        assistant=assistant,
        token_verifier=token_verifier,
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
