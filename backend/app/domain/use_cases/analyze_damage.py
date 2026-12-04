import uuid
from datetime import datetime, timezone

from app.domain.entities.estimation import Estimation, EstimationLine
from app.domain.repositories.estimation_repository import AbstractEstimationRepository
from app.domain.repositories.part_repository import AbstractPartRepository
from app.domain.services.damage_detector import DamageDetector
from app.domain.services.image_storage import ImageStorage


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
    ):
        self._detector = detector
        self._part_repo = part_repo
        self._storage = storage
        self._estimations = estimation_repo

    async def execute(self, user_id: str, image_bytes: bytes) -> Estimation:
        image_url = await self._storage.upload(image_bytes)
        damages = self._detector.detect(image_bytes)

        lines = []
        for dmg in damages:
            part = await self._part_repo.get_by_yolo_label(dmg.part_label)
            if part:
                lines.append(EstimationLine(
                    part_name=part.name,
                    damage=dmg,
                    price_new=part.price_new,
                    price_used=part.price_used,
                    part_names=part.names,
                ))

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
