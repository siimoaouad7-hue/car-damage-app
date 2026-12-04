from pydantic_settings import BaseSettings
from typing import List


class Settings(BaseSettings):
    PROJECT_NAME: str = "Car Damage Estimator"
    DATABASE_URL: str
    SECRET_KEY: str
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60 * 24 * 7  # 7 jours

    CLOUDINARY_CLOUD_NAME: str
    CLOUDINARY_API_KEY: str
    CLOUDINARY_API_SECRET: str

    ANTHROPIC_API_KEY: str
    CLAUDE_MODEL: str = "claude-sonnet-4-6"

    YOLO_MODEL_PATH: str = "ml/models/car_damage.pt"

    # Environnement : "development" ou "production"
    ENVIRONMENT: str = "development"

    # Origines autorisées explicitement (production : domaine(s) de l'app web)
    ALLOWED_ORIGINS: List[str] = []

    # En développement seulement : toute origine localhost / 127.0.0.1, quel que
    # soit le port (Flutter Web choisit un port différent à chaque lancement).
    DEV_ORIGIN_REGEX: str = r"^https?://(localhost|127\.0\.0\.1)(:\d+)?$"

    class Config:
        env_file = ".env"


settings = Settings()
