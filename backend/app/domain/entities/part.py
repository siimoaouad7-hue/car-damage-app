from dataclasses import dataclass
from typing import Dict, Optional


@dataclass
class Part:
    id: str
    name: str           # ex: "Pare-choc avant" (français = langue de référence)
    name_ar: str        # ex: "البامبر الأمامي"
    category: str       # ex: "carrosserie"
    price_new: float    # prix neuf en DH
    price_used: float   # prix bonne occasion en DH
    yolo_label: str     # label utilisé par le modèle YOLO
    name_en: Optional[str] = None  # ex: "Front bumper"

    @property
    def names(self) -> Dict[str, str]:
        """Nom de la pièce par langue (le client choisit, repli sur « fr »)."""
        names = {"fr": self.name, "ar": self.name_ar, "en": self.name_en}
        return {lang: n for lang, n in names.items() if n}
