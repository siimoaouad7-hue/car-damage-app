from fastapi import APIRouter, UploadFile, File, Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.ext.asyncio import AsyncSession
from dataclasses import asdict

from app.core.database import get_db
from app.core.security import decode_token
from app.domain.use_cases.analyze_damage import AnalyzeDamageUseCase
from app.infrastructure.cv.yolo_detector import YoloDetector
from app.infrastructure.storage.cloudinary_service import CloudinaryService
from app.infrastructure.database.part_repository import SqlPartRepository
from app.infrastructure.database.estimation_repository import SqlEstimationRepository

router = APIRouter()
bearer = HTTPBearer()


def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(bearer)) -> str:
    try:
        return decode_token(credentials.credentials)
    except Exception:
        raise HTTPException(status_code=401, detail="Token invalide")


@router.post("/analyze")
async def analyze_damage(
    file: UploadFile = File(...),
    user_id: str = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    image_bytes = await file.read()
    use_case = AnalyzeDamageUseCase(
        detector=YoloDetector(),
        part_repo=SqlPartRepository(db),
        storage=CloudinaryService(),
    )
    estimation = await use_case.execute(user_id=user_id, image_bytes=image_bytes)

    estimation_repo = SqlEstimationRepository(db)
    saved = await estimation_repo.save(estimation)

    result = asdict(saved)
    return result


@router.get("/user/me")
async def get_my_estimations(
    user_id: str = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    repo = SqlEstimationRepository(db)
    estimations = await repo.get_by_user(user_id)
    return [asdict(e) for e in estimations]


@router.get("/{estimation_id}")
async def get_estimation(
    estimation_id: str,
    user_id: str = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    repo = SqlEstimationRepository(db)
    estimation = await repo.get_by_id(estimation_id)
    if not estimation or estimation.user_id != user_id:
        raise HTTPException(status_code=404, detail="Estimation non trouvée")
    return asdict(estimation)
