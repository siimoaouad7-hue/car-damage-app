from abc import ABC, abstractmethod
from typing import List

from app.domain.entities.damage import DetectedDamage


class DamageDetector(ABC):
    """Détecte les pièces endommagées sur une photo (YOLO, mock…)."""

    @abstractmethod
    def detect(self, image_bytes: bytes) -> List[DetectedDamage]: ...
