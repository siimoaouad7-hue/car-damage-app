from dataclasses import dataclass, field
from datetime import datetime, timezone
from typing import List, Optional, Tuple

# Types d'erreur que l'utilisateur peut signaler (codes partagés avec l'app).
ERROR_KINDS = ("false_damage", "missing_damage", "wrong_part")
MAX_POINTS = 5          # points posés sur la photo pour un dégât oublié
MAX_COMMENT = 500


@dataclass
class ErrorReport:
    """Signalement « Ce n'est pas correct » sur une estimation.

    `photo_url` n'est rempli que si l'utilisateur a accepté que sa photo serve
    à améliorer MaScan ; chaque signalement est vérifié par un humain
    (`status` = "pending") avant d'entrer dans l'entraînement."""
    id: str
    estimation_id: str
    user_id: str
    kinds: List[str]
    points: List[Tuple[float, float]] = field(default_factory=list)  # (x, y) de 0 à 1
    comment: str = ""
    photo_url: Optional[str] = None
    status: str = "pending"
    created_at: datetime = field(
        default_factory=lambda: datetime.now(timezone.utc).replace(tzinfo=None)
    )
