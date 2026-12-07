import asyncio
import uuid
from datetime import datetime, timezone
from typing import List

from app.domain.entities.damage import DetectedDamage
from app.domain.entities.estimation import Estimation, EstimationLine
from app.domain.entities.part import names_with_side
from app.domain.exceptions import InvalidImageError
from app.domain.repositories.estimation_repository import AbstractEstimationRepository
from app.domain.repositories.part_repository import AbstractPartRepository
from app.domain.services.damage_detector import DamageDetector
from app.domain.services.image_storage import ImageStorage
from app.domain.services.part_side import PartSideResolver


# Taille maximale d'une photo : une photo de téléphone compressée par l'app
# fait moins de 2 Mo ; 10 Mo laisse de la marge sans saturer la mémoire.
MAX_IMAGE_BYTES = 10 * 1024 * 1024

# Signatures (premiers octets) des formats acceptés : on se fie au contenu,
# pas au nom ni au type annoncé, qui peuvent mentir.
_SIGNATURES = (b"\xff\xd8\xff", b"\x89PNG\r\n\x1a\n")


def _check_image(image_bytes: bytes) -> None:
    if len(image_bytes) > MAX_IMAGE_BYTES:
        raise InvalidImageError("image_too_large")
    is_webp = image_bytes[:4] == b"RIFF" and image_bytes[8:12] == b"WEBP"
    if not (image_bytes.startswith(_SIGNATURES) or is_webp):
        raise InvalidImageError("image_type")


# Règles métier validées le 7/12/2026 (modèle prudent, docs/design/modele-degats.md) :
# - sous 70 % de confiance, la pièce n'est pas comptée ;
# - deux cadres qui couvrent la même zone (recouvrement > 80 %) ne comptent
#   qu'une fois, avec la pièce la plus sûre ;
# - une pièce coupée par le bord de la photo est ignorée, sauf si elle occupe
#   plus d'un quart de l'image (gros plan sur la pièce abîmée).
# S'il ne reste rien, l'app demande de reprendre la photo.
MIN_CONFIDENCE = 0.7
SAME_ZONE_OVERLAP = 0.8
EDGE_MARGIN = 0.01        # à 1 % du bord = touche le bord (coordonnées 0 → 1)
CLOSE_UP_AREA = 0.25      # part de l'image au-delà de laquelle c'est un gros plan


def _cut_by_edge(box: List[float]) -> bool:
    """Cadre [x1, y1, x2, y2] en 0 → 1 : touche un bord sans être un gros plan."""
    if len(box) != 4:
        return False  # position inconnue : on ne peut pas juger
    x1, y1, x2, y2 = box
    touches = min(x1, y1) <= EDGE_MARGIN or max(x2, y2) >= 1 - EDGE_MARGIN
    return touches and (x2 - x1) * (y2 - y1) <= CLOSE_UP_AREA


def _overlap(a: List[float], b: List[float]) -> float:
    """Recouvrement de deux cadres [x1, y1, x2, y2] : intersection / union (0 → 1)."""
    w = min(a[2], b[2]) - max(a[0], b[0])
    h = min(a[3], b[3]) - max(a[1], b[1])
    if w <= 0 or h <= 0:
        return 0.0
    inter = w * h
    union = (a[2] - a[0]) * (a[3] - a[1]) + (b[2] - b[0]) * (b[3] - b[1]) - inter
    return inter / union


def keep_reliable(damages: List[DetectedDamage]) -> List[DetectedDamage]:
    """Garde les détections sûres et entières, une seule par zone (la plus sûre)."""
    kept: List[DetectedDamage] = []
    for d in sorted(damages, key=lambda d: d.confidence, reverse=True):
        if d.confidence < MIN_CONFIDENCE or _cut_by_edge(d.bbox_norm):
            continue
        if len(d.bbox) == 4 and any(
            len(k.bbox) == 4 and _overlap(d.bbox, k.bbox) > SAME_ZONE_OVERLAP for k in kept
        ):
            continue
        kept.append(d)
    return kept


class AnalyzeDamageUseCase:
    """Photo → détection → prix des pièces (neuf / occasion) → estimation enregistrée.

    Ne dépend que d'interfaces du domain : YOLO, Cloudinary ou SQL sont
    injectés de l'extérieur (inversion des dépendances)."""

    def __init__(
        self,
        detector: DamageDetector,
        part_repo: AbstractPartRepository,
        storage: ImageStorage,
        estimation_repo: AbstractEstimationRepository,
        side_resolver: PartSideResolver | None = None,
    ):
        self._detector = detector
        self._part_repo = part_repo
        self._storage = storage
        self._estimations = estimation_repo
        self._sides = side_resolver or PartSideResolver()

    async def execute(self, user_id: str, image_bytes: bytes) -> Estimation:
        # Contrôler et analyser d'abord ; stocker seulement si tout est bon :
        # une photo refusée ne laisse aucune trace (ni fichier, ni estimation).
        _check_image(image_bytes)
        # La détection (YOLO) est un calcul long et synchrone : on la fait
        # tourner dans un thread pour que le serveur continue de répondre
        # aux autres requêtes pendant ce temps.
        detected = await asyncio.to_thread(self._detector.detect, image_bytes)
        damages = self._sides.resolve(keep_reliable(detected))

        lines = []
        for dmg in damages:
            part = await self._part_repo.get_by_yolo_label(dmg.part_label)
            if part:
                names = names_with_side(part.names, dmg.side)
                lines.append(EstimationLine(
                    part_name=names["fr"],
                    damage=dmg,
                    price_new=part.price_new,
                    price_used=part.price_used,
                    part_names=names,
                ))
        if not lines:
            raise InvalidImageError("no_part_detected")  # « reprenez la photo »

        image_url = await self._storage.upload(image_bytes)
        estimation = Estimation(
            id=str(uuid.uuid4()),
            user_id=user_id,
            image_url=image_url,
            lines=lines,
            total_new=sum(line.price_new for line in lines),
            total_used=sum(line.price_used for line in lines),
            created_at=datetime.now(timezone.utc).replace(tzinfo=None),
        )
        return await self._estimations.save(estimation)
