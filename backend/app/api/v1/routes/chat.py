from fastapi import APIRouter, Depends

from app.api.v1.dependencies import get_chat_use_case, get_current_user
from app.api.v1.schemas.chat import ChatRequest, ChatResponse
from app.domain.use_cases.chat import ChatWithAssistantUseCase

router = APIRouter()


@router.post("/", response_model=ChatResponse)
async def chat(
    request: ChatRequest,
    user_id: str = Depends(get_current_user),  # réservé aux utilisateurs connectés (coût API)
    use_case: ChatWithAssistantUseCase = Depends(get_chat_use_case),
):
    reply = await use_case.execute(
        user_id=user_id,
        message=request.message,
        history=[t.model_dump() for t in request.history],
        estimation_id=request.estimation_id,
        language=request.language,
    )
    return ChatResponse(reply=reply)
