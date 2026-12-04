from dataclasses import dataclass, field
from typing import Dict, List
from datetime import datetime
from app.domain.entities.damage import DetectedDamage


@dataclass
class EstimationLine:
    part_name: str                      # nom français (référence)
    damage: DetectedDamage
    price_new: float
    price_used: float
    part_names: Dict[str, str] = field(default_factory=dict)  # {"fr", "ar", "en"}


@dataclass
class Estimation:
    id: str
    user_id: str
    image_url: str
    lines: List[EstimationLine] = field(default_factory=list)
    total_new: float = 0.0
    total_used: float = 0.0
    created_at: datetime = field(default_factory=datetime.utcnow)
