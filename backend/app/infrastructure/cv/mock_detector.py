import random
from typing import List

from app.domain.entities.damage import DetectedDamage, classify_severity
from app.domain.services.damage_detector import DamageDetector

MOCK_LABELS = [
    "front_bumper", "rear_bumper", "hood", "front_fender_left", "front_fender_right",
    "front_door_left", "front_door_right", "headlight_left", "headlight_right",
    "windshield", "mirror_left", "trunk",
]


class MockDamageDetector(DamageDetector):
    """Détecteur factice (Strategy) utilisé tant qu'aucun modèle n'est disponible."""

    def __init__(self, rng: random.Random | None = None):
        self._rng = rng or random.Random()

    def detect(self, image_bytes: bytes) -> List[DetectedDamage]:
        labels = self._rng.sample(MOCK_LABELS, k=self._rng.randint(1, 3))
        damages = []
        for label in labels:
            conf = round(self._rng.uniform(0.55, 0.95), 2)
            damages.append(DetectedDamage(
                part_label=label,
                confidence=conf,
                bbox=[50.0, 50.0, 300.0, 300.0],
                severity=classify_severity(conf),
            ))
        return damages
