import os
import random
from app.domain.entities.damage import DetectedDamage
from app.core.config import settings
from typing import List


MOCK_LABELS = [
    "front_bumper", "rear_bumper", "hood", "front_fender_left", "front_fender_right",
    "front_door_left", "front_door_right", "headlight_left", "headlight_right",
    "windshield", "mirror_left", "trunk",
]


class YoloDetector:
    def __init__(self):
        self._use_mock = not os.path.exists(settings.YOLO_MODEL_PATH)
        if not self._use_mock:
            from ultralytics import YOLO
            import cv2
            import numpy as np
            self._model = YOLO(settings.YOLO_MODEL_PATH)
            self._cv2 = cv2
            self._np = np

    def detect(self, image_bytes: bytes) -> List[DetectedDamage]:
        if self._use_mock:
            return self._mock_detect()

        nparr = self._np.frombuffer(image_bytes, self._np.uint8)
        img = self._cv2.imdecode(nparr, self._cv2.IMREAD_COLOR)
        results = self._model(img)[0]
        damages = []
        for box in results.boxes:
            label = results.names[int(box.cls)]
            conf = float(box.conf)
            damages.append(DetectedDamage(
                part_label=label,
                confidence=conf,
                bbox=box.xyxy[0].tolist(),
                severity=self._classify_severity(conf),
            ))
        return damages

    def _mock_detect(self) -> List[DetectedDamage]:
        selected = random.sample(MOCK_LABELS, k=random.randint(1, 3))
        return [
            DetectedDamage(
                part_label=label,
                confidence=round(random.uniform(0.55, 0.95), 2),
                bbox=[50.0, 50.0, 300.0, 300.0],
                severity=self._classify_severity(random.uniform(0.55, 0.95)),
            )
            for label in selected
        ]

    @staticmethod
    def _classify_severity(confidence: float) -> str:
        if confidence >= 0.8:
            return "severe"
        if confidence >= 0.5:
            return "moderate"
        return "light"
