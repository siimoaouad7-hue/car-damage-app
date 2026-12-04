from app.domain.repositories.part_repository import AbstractPartRepository
from app.infrastructure.cv.yolo_detector import YoloDetector
from app.domain.entities.estimation import Estimation, EstimationLine
from app.infrastructure.storage.cloudinary_service import CloudinaryService
import uuid
from datetime import datetime


class AnalyzeDamageUseCase:
    def __init__(
        self,
        detector: YoloDetector,
        part_repo: AbstractPartRepository,
        storage: CloudinaryService,
    ):
        self._detector = detector
        self._part_repo = part_repo
        self._storage = storage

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
                ))

        total_new  = sum(l.price_new  for l in lines)
        total_used = sum(l.price_used for l in lines)

        return Estimation(
            id=str(uuid.uuid4()),
            user_id=user_id,
            image_url=image_url,
            lines=lines,
            total_new=total_new,
            total_used=total_used,
            created_at=datetime.utcnow(),
        )
