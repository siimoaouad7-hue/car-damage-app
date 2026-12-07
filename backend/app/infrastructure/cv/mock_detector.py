import random
from typing import List

from app.domain.entities.damage import DetectedDamage, classify_severity
from app.domain.services.damage_detector import DamageDetector

# Mêmes libellés que le modèle v2 (13 classes) : le catalogue les connaît tous.
MOCK_LABELS = [
    "front_bumper", "back_bumper", "hood", "front_door", "back_door", "trunk",
    "front_glass", "back_glass", "front_light", "back_light", "mirror", "wheel",
]


class MockDamageDetector(DamageDetector):
    """Détecteur factice (Strategy) utilisé tant qu'aucun modèle n'est disponible."""

    def __init__(self, rng: random.Random | None = None):
        self._rng = rng or random.Random()

    def detect(self, image_bytes: bytes) -> List[DetectedDamage]:
        labels = self._rng.sample(MOCK_LABELS, k=self._rng.randint(1, 3))
        damages = []
        for label in labels:
            # Au-dessus du seuil de 0,7 (keep_reliable) : le mode mock donne toujours un résultat.
            conf = round(self._rng.uniform(0.7, 0.95), 2)
            damages.append(DetectedDamage(
                part_label=label,
                confidence=conf,
                bbox=[50.0, 50.0, 300.0, 300.0],
                bbox_norm=[0.1, 0.1, 0.6, 0.6],
                severity=classify_severity(conf),
            ))
        return damages
