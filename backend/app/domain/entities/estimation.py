from dataclasses import dataclass, field
from typing import List
from datetime import datetime
from app.domain.entities.damage import DetectedDamage


@dataclass
class EstimationLine:
    part_name: str
    damage: DetectedDamage
    price_new: float
    price_used: float


@dataclass
class Estimation:
    id: str
    user_id: str
    image_url: str
    lines: List[EstimationLine] = field(default_factory=list)
    total_new: float = 0.0
    total_used: float = 0.0
    created_at: datetime = field(default_factory=datetime.utcnow)
