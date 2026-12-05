"""Côté du véhicule (gauche / droit) d'une pièce détectée.

Le modèle v2 reconnaît « porte avant » sans savoir de quel côté : on le
déduit de la position de la boîte et de l'orientation de la photo.

- Vue de face (pare-choc / pare-brise / capot avant visibles, rien
  d'arrière) : le côté gauche de l'IMAGE est le côté DROIT de la voiture.
- Vue de l'arrière : le côté gauche de l'image est le côté gauche.
- Vue de profil (pièces avant ET arrière visibles) : l'avant de la voiture
  à gauche de l'image => on voit son flanc GAUCHE ; à droite => flanc DROIT.
- Sinon (une seule pièce, rien pour s'orienter) : côté inconnu, on ne devine pas.

Logique métier pure (aucune dépendance) : testable sans modèle.
"""
from dataclasses import replace
from typing import List, Optional

from app.domain.entities.damage import DetectedDamage

SIDED_LABELS = {"front_door", "back_door", "mirror", "front_light", "back_light", "wheel"}
_FRONT_CUES = {"front_bumper", "front_glass", "hood"}
_BACK_CUES = {"back_bumper", "back_glass", "trunk", "tailgate"}
# Repères avant / arrière utilisables de profil.
_FRONT_MARKERS = _FRONT_CUES | {"front_door", "front_light"}
_BACK_MARKERS = _BACK_CUES | {"back_door", "back_light"}
# Une pièce trop proche du centre de la voiture n'a pas de côté fiable.
_CENTER_MARGIN = 0.08


class PartSideResolver:
    def resolve(self, damages: List[DetectedDamage]) -> List[DetectedDamage]:
        view = self._view(damages)
        boxes = [d.bbox for d in damages if len(d.bbox) == 4]
        if len(boxes) < 2 or self._looks_rotated(damages):
            return list(damages)
        if view is None:
            side = self._profile_side(damages)
            if side is None:
                return list(damages)
            return [replace(d, side=side) if d.part_label in SIDED_LABELS else d
                    for d in damages]
        left = min(b[0] for b in boxes)
        right = max(b[2] for b in boxes)
        width = right - left
        if width <= 0:
            return list(damages)
        center = (left + right) / 2
        return [self._with_side(d, view, center, width) for d in damages]

    @staticmethod
    def _view(damages: List[DetectedDamage]) -> Optional[str]:
        labels = {d.part_label for d in damages}
        front, back = bool(labels & _FRONT_CUES), bool(labels & _BACK_CUES)
        if front and not back:
            return "front"
        if back and not front:
            return "back"
        return None

    @staticmethod
    def _looks_rotated(damages: List[DetectedDamage]) -> bool:
        """Photo tournée d'un quart de tour : une paire (ex. deux feux) est
        empilée verticalement au lieu d'être côte à côte. Gauche / droite n'a
        alors plus de sens : on préfère ne rien afficher que se tromper."""
        centers: dict = {}
        for d in damages:
            if d.part_label in SIDED_LABELS and len(d.bbox) == 4:
                centers.setdefault(d.part_label, []).append(
                    ((d.bbox[0] + d.bbox[2]) / 2, (d.bbox[1] + d.bbox[3]) / 2))
        for pts in centers.values():
            for i, (x1, y1) in enumerate(pts):
                for x2, y2 in pts[i + 1:]:
                    if abs(y2 - y1) > abs(x2 - x1):
                        return True
        return False

    @staticmethod
    def _profile_side(damages: List[DetectedDamage]) -> Optional[str]:
        def mean_x(labels):
            xs = [(d.bbox[0] + d.bbox[2]) / 2 for d in damages
                  if d.part_label in labels and len(d.bbox) == 4]
            return sum(xs) / len(xs) if xs else None

        front, back = mean_x(_FRONT_MARKERS), mean_x(_BACK_MARKERS)
        if front is None or back is None or front == back:
            return None
        return "left" if front < back else "right"

    @staticmethod
    def _with_side(d: DetectedDamage, view: str, center: float, width: float) -> DetectedDamage:
        if d.part_label not in SIDED_LABELS or len(d.bbox) != 4:
            return d
        offset = ((d.bbox[0] + d.bbox[2]) / 2 - center) / width
        if abs(offset) < _CENTER_MARGIN:
            return d
        image_left = offset < 0
        # Vue de face : effet miroir (la gauche de l'image = la droite de la voiture).
        car_left = image_left if view == "back" else not image_left
        return replace(d, side="left" if car_left else "right")
