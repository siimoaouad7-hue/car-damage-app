from dataclasses import dataclass, field
from typing import List


@dataclass
class DetectedDamage:
    part_label: str     # label YOLO
    confidence: float   # 0.0 → 1.0
    bbox: List[float]   # [x1, y1, x2, y2]
    severity: str       # "light" | "moderate" | "severe"
