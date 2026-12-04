from fastapi import APIRouter, Depends, status

from app.api.v1.dependencies import get_login_use_case, get_register_use_case
from app.api.v1.schemas.auth import LoginRequest, RegisterRequest, TokenResponse
from app.domain.use_cases.auth import AuthResult, LoginUserUseCase, RegisterUserUseCase

router = APIRouter()


def _to_response(result: AuthResult) -> TokenResponse:
    u = result.user
    return TokenResponse(
        access_token=result.access_token, user_id=u.id, full_name=u.full_name, email=u.email
    )


@router.post("/register", response_model=TokenResponse, status_code=status.HTTP_201_CREATED)
async def register(
    data: RegisterRequest, use_case: RegisterUserUseCase = Depends(get_register_use_case)
):
    return _to_response(await use_case.execute(data.email, data.password, data.full_name))


@router.post("/login", response_model=TokenResponse)
async def login(data: LoginRequest, use_case: LoginUserUseCase = Depends(get_login_use_case)):
    return _to_response(await use_case.execute(data.email, data.password))
