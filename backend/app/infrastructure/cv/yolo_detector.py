import threading
from typing import List

from app.domain.entities.damage import DetectedDamage, classify_severity
from app.domain.exceptions import InvalidImageError
from app.domain.services.damage_detector import DamageDetector


class YoloDamageDetector(DamageDetector):
    """Détection réelle des pièces avec un modèle YOLOv8 (13 classes v2).

    Le modèle est chargé UNE fois (au démarrage, voir core/container.py),
    puis « réchauffé » pour que la première analyse ne soit pas lente."""

    def __init__(self, model_path: str, confidence: float = 0.35):
        import cv2
        import numpy as np
        import torch
        from ultralytics import YOLO

        self._cv2 = cv2
        self._np = np
        self._conf = confidence
        self.device = "cuda:0" if torch.cuda.is_available() else "cpu"
        self._model = YOLO(model_path)
        # Les analyses tournent dans des threads (voir AnalyzeDamageUseCase) ;
        # un même modèle YOLO n'est pas garanti sûr en parallèle : une
        # analyse à la fois, le reste du serveur continue de répondre.
        self._lock = threading.Lock()
        self._warmup()

    def _warmup(self) -> None:
        blank = self._np.zeros((640, 640, 3), dtype=self._np.uint8)
        self._model.predict(blank, device=self.device, verbose=False)

    def detect(self, image_bytes: bytes) -> List[DetectedDamage]:
        buffer = self._np.frombuffer(image_bytes, self._np.uint8)
        img = self._cv2.imdecode(buffer, self._cv2.IMREAD_COLOR)
        if img is None:
            raise InvalidImageError("image_unreadable")  # fichier corrompu
        with self._lock:
            result = self._model.predict(
                img, conf=self._conf, device=self.device, verbose=False
            )[0]
        damages = []
        for box in result.boxes:
            conf = float(box.conf)
            damages.append(DetectedDamage(
                part_label=result.names[int(box.cls)],
                confidence=round(conf, 3),
                bbox=[round(v, 1) for v in box.xyxy[0].tolist()],
                bbox_norm=[round(v, 4) for v in box.xyxyn[0].tolist()],
                severity=classify_severity(conf),
            ))
        return damages
