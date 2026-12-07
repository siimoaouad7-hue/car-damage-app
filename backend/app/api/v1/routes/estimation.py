from typing import List

from fastapi import APIRouter, Depends, File, UploadFile

from app.api.v1.dependencies import (
    get_analyze_use_case,
    get_current_user,
    get_estimation_use_case,
    get_report_error_use_case,
    get_user_estimations_use_case,
)
from app.api.v1.schemas.estimation import ErrorReportIn, ErrorReportOut, EstimationOut
from app.domain.use_cases.analyze_damage import MAX_IMAGE_BYTES, AnalyzeDamageUseCase
from app.domain.use_cases.estimations import GetEstimationUseCase, GetUserEstimationsUseCase
from app.domain.use_cases.report_error import ReportEstimationErrorUseCase

router = APIRouter()


@router.post("/analyze", response_model=EstimationOut)
async def analyze_damage(
    file: UploadFile = File(...),
    user_id: str = Depends(get_current_user),
    use_case: AnalyzeDamageUseCase = Depends(get_analyze_use_case),
):
    # Lecture bornée : un octet de plus que la limite suffit pour refuser un
    # fichier trop gros sans le charger entièrement en mémoire.
    data = await file.read(MAX_IMAGE_BYTES + 1)
    return await use_case.execute(user_id=user_id, image_bytes=data)


@router.get("/user/me", response_model=List[EstimationOut])
async def get_my_estimations(
    user_id: str = Depends(get_current_user),
    use_case: GetUserEstimationsUseCase = Depends(get_user_estimations_use_case),
):
    return await use_case.execute(user_id)


@router.get("/{estimation_id}", response_model=EstimationOut)
async def get_estimation(
    estimation_id: str,
    user_id: str = Depends(get_current_user),
    use_case: GetEstimationUseCase = Depends(get_estimation_use_case),
):
    return await use_case.execute(user_id, estimation_id)


@router.post("/{estimation_id}/reports", response_model=ErrorReportOut, status_code=201)
async def report_error(
    estimation_id: str,
    body: ErrorReportIn,
    user_id: str = Depends(get_current_user),
    use_case: ReportEstimationErrorUseCase = Depends(get_report_error_use_case),
):
    return await use_case.execute(
        user_id=user_id,
        estimation_id=estimation_id,
        kinds=list(body.kinds),
        points=body.points,
        comment=body.comment,
        photo_consent=body.photo_consent,
    )
