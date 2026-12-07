from datetime import datetime
from typing import Annotated, Dict, List, Literal, Tuple

from pydantic import BaseModel, ConfigDict, Field

from app.domain.entities.error_report import MAX_COMMENT, MAX_POINTS


class DamageOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    part_label: str
    confidence: float
    bbox: List[float]
    bbox_norm: List[float] = []  # même zone de 0 à 1 : l'écran la place quelle que soit sa taille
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


class ErrorReportIn(BaseModel):
    """Signalement « Ce n'est pas correct » envoyé par l'app."""
    kinds: List[Literal["false_damage", "missing_damage", "wrong_part"]] = Field(min_length=1)
    points: List[Tuple[Annotated[float, Field(ge=0, le=1)], Annotated[float, Field(ge=0, le=1)]]] = Field(
        default=[], max_length=MAX_POINTS
    )
    comment: str = Field(default="", max_length=MAX_COMMENT)
    photo_consent: bool = False


class ErrorReportOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: str
    estimation_id: str
    kinds: List[str]
    status: str
