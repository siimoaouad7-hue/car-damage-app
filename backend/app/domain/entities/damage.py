from dataclasses import dataclass, field
from typing import List

SEVERE_THRESHOLD = 0.8
MODERATE_THRESHOLD = 0.5


@dataclass
class DetectedDamage:
    part_label: str                                  # label YOLO
    confidence: float                                # 0.0 → 1.0
    bbox: List[float] = field(default_factory=list)  # [x1, y1, x2, y2]
    severity: str = "moderate"                       # "light" | "moderate" | "severe"


def classify_severity(confidence: float) -> str:
    """Règle métier provisoire : gravité déduite de la confiance du modèle."""
    if confidence >= SEVERE_THRESHOLD:
        return "severe"
    if confidence >= MODERATE_THRESHOLD:
        return "moderate"
    return "light"
