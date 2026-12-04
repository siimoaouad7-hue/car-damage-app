from datetime import datetime
from typing import Dict, List

from pydantic import BaseModel, ConfigDict


class DamageOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    part_label: str
    confidence: float
    bbox: List[float]
    severity: str


class EstimationLineOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    part_name: str               # français (compatibilité)
    part_names: Dict[str, str]   # {"fr": …, "ar": …, "en": …} : le client choisit
    damage: DamageOut
    price_new: float
    price_used: float


class EstimationOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: str
    user_id: str
    image_url: str
    lines: List[EstimationLineOut]
    total_new: float
    total_used: float
    created_at: datetime
