from typing import Optional

from pydantic import BaseModel, ConfigDict


class PartOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: str
    name: str
    name_ar: str
    category: str
    price_new: float
    price_used: float
    yolo_label: str
    name_en: Optional[str] = None
