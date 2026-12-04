from typing import List

from app.domain.entities.damage import DetectedDamage, classify_severity
from app.domain.services.damage_detector import DamageDetector


class YoloDamageDetector(DamageDetector):
    """Détection réelle avec un modèle YOLOv8.

    Le modèle est chargé UNE fois (au démarrage, voir core/container.py),
    pas à chaque requête."""

    def __init__(self, model_path: str):
        from ultralytics import YOLO
        import cv2
        import numpy as np

        self._model = YOLO(model_path)
        self._cv2 = cv2
        self._np = np

    def detect(self, image_bytes: bytes) -> List[DetectedDamage]:
        buffer = self._np.frombuffer(image_bytes, self._np.uint8)
        img = self._cv2.imdecode(buffer, self._cv2.IMREAD_COLOR)
        results = self._model(img)[0]
        damages = []
        for box in results.boxes:
            conf = float(box.conf)
            damages.append(DetectedDamage(
                part_label=results.names[int(box.cls)],
                confidence=conf,
                bbox=box.xyxy[0].tolist(),
                severity=classify_severity(conf),
            ))
        return damages
