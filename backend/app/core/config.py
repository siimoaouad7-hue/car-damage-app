from pathlib import Path
from typing import List, Literal

from pydantic_settings import BaseSettings

# Racine du dépôt (car-damage-app/) : les chemins relatifs du modèle partent d'ici,
# quel que soit le dossier depuis lequel uvicorn est lancé.
REPO_ROOT = Path(__file__).resolve().parents[3]


class Settings(BaseSettings):
    PROJECT_NAME: str = "Car Damage Estimator"
    DATABASE_URL: str
    # Projet Firebase dont le serveur accepte les jetons (pas un secret).
    FIREBASE_PROJECT_ID: str = "mascan-b1549"

    CLOUDINARY_CLOUD_NAME: str
    CLOUDINARY_API_KEY: str
    CLOUDINARY_API_SECRET: str

    # Assistant : "ollama" (gratuit, local, pour le développement) ou "claude".
    IA_CHATBOT: Literal["ollama", "claude"] = "ollama"
    OLLAMA_URL: str = "http://localhost:11434"
    OLLAMA_MODEL: str = "qwen2.5:7b"
    ANTHROPIC_API_KEY: str = ""
    CLAUDE_MODEL: str = "claude-sonnet-4-6"
    # Messages à l'assistant par utilisateur et par jour (limite le coût de Claude).
    CHAT_DAILY_LIMIT: int = 30

    # Ancien réglage (modèle de dégâts jamais livré) : conservé pour ne pas casser
    # un .env existant, mais plus utilisé.
    YOLO_MODEL_PATH: str = ""

    # Détecteur de pièces : "auto" = YOLO si le modèle existe, sinon mock (repli) ;
    # "yolo" = YOLO obligatoire (erreur au démarrage s'il manque) ; "mock" = factice.
    DAMAGE_DETECTOR: Literal["auto", "yolo", "mock"] = "auto"
    # Modèle YOLOv8 de segmentation des pièces (13 classes), relatif à la racine du dépôt.
    PARTS_MODEL_PATH: str = "ml/models/parts/run_v2/weights/best.pt"
    # Seuil de confiance : en dessous, une détection est ignorée.
    YOLO_CONFIDENCE: float = 0.35

    # Émulateur Firebase local (ex. "localhost:9099") : jetons non signés acceptés.
    # Développement seulement : refusé au démarrage si ENVIRONMENT=production.
    FIREBASE_AUTH_EMULATOR_HOST: str = ""

    # Environnement : "development" ou "production"
    ENVIRONMENT: str = "development"

    # Origines autorisées explicitement (production : domaine(s) de l'app web)
    ALLOWED_ORIGINS: List[str] = []

    # En développement seulement : toute origine localhost / 127.0.0.1, quel que
    # soit le port (Flutter Web choisit un port différent à chaque lancement).
    DEV_ORIGIN_REGEX: str = r"^https?://(localhost|127\.0\.0\.1)(:\d+)?$"

    class Config:
        env_file = ".env"
        extra = "ignore"

    def resolved_parts_model_path(self) -> Path:
        path = Path(self.PARTS_MODEL_PATH)
        return path if path.is_absolute() else REPO_ROOT / path


settings = Settings()
