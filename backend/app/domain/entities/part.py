from dataclasses import dataclass


@dataclass
class Part:
    id: str
    name: str           # ex: "Pare-choc avant"
    name_ar: str        # ex: "البامبر الأمامي"
    category: str       # ex: "carrosserie"
    price_new: float    # prix neuf en DH
    price_used: float   # prix bonne occasion en DH
    yolo_label: str     # label utilisé par le modèle YOLO
