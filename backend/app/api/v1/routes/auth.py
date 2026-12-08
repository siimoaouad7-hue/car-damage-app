from fastapi import APIRouter, Depends, status

from app.api.v1.dependencies import (
    get_create_profile_use_case,
    get_current_user_use_case,
    get_identity,
)
from app.api.v1.schemas.auth import ProfileRequest, UserOut
from app.domain.services.security import VerifiedIdentity
from app.domain.use_cases.auth import CreateProfileUseCase, GetCurrentUserUseCase

router = APIRouter()


@router.get("/me", response_model=UserOut)
async def me(
    identity: VerifiedIdentity = Depends(get_identity),
    use_case: GetCurrentUserUseCase = Depends(get_current_user_use_case),
):
    return await use_case.execute(identity)


@router.post("/profile", response_model=UserOut, status_code=status.HTTP_201_CREATED)
async def create_profile(
    data: ProfileRequest,
    identity: VerifiedIdentity = Depends(get_identity),
    use_case: CreateProfileUseCase = Depends(get_create_profile_use_case),
):
    return await use_case.execute(identity, data.full_name, data.account_type)
