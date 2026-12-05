from dataclasses import dataclass
from typing import Dict, Optional

# Précision du côté ajoutée au nom affiché (« Porte avant (côté gauche) »).
# Forme invariable en français pour éviter l'accord gauche / droit(e).
SIDE_LABELS: Dict[str, Dict[str, str]] = {
    "left": {"fr": "côté gauche", "ar": "الجانب الأيسر", "en": "left side"},
    "right": {"fr": "côté droit", "ar": "الجانب الأيمن", "en": "right side"},
}


@dataclass
class Part:
    id: str
    name: str           # ex: "Pare-choc avant" (français = langue de référence)
    name_ar: str        # ex: "البامبر الأمامي"
    category: str       # ex: "carrosserie"
    price_new: float    # prix neuf en DH
    price_used: float   # prix bonne occasion en DH
    yolo_label: str     # classe du modèle de détection
    name_en: Optional[str] = None  # ex: "Front bumper"

    @property
    def names(self) -> Dict[str, str]:
        """Nom de la pièce par langue (le client choisit, repli sur « fr »)."""
        names = {"fr": self.name, "ar": self.name_ar, "en": self.name_en}
        return {lang: n for lang, n in names.items() if n}


def names_with_side(names: Dict[str, str], side: Optional[str]) -> Dict[str, str]:
    """Ajoute le côté du véhicule au nom dans chaque langue, s'il est connu.
    Le prix ne change pas : une porte gauche coûte comme une porte droite."""
    labels = SIDE_LABELS.get(side or "")
    if not labels:
        return dict(names)
    return {lang: f"{n} ({labels.get(lang, labels['fr'])})" for lang, n in names.items()}
