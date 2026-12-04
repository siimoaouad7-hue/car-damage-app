from fastapi import APIRouter
from pydantic import BaseModel
from typing import List, Dict, Optional
from app.infrastructure.ai.claude_chat import ClaudeChat

router = APIRouter()


class ChatRequest(BaseModel):
    message: str
    history: List[Dict] = []
    estimation_context: Optional[str] = None


class ChatResponse(BaseModel):
    reply: str


@router.post("/", response_model=ChatResponse)
async def chat(request: ChatRequest):
    claude = ClaudeChat()
    reply = await claude.send_message(
        user_message=request.message,
        history=request.history,
        estimation_context=request.estimation_context or "",
    )
    return ChatResponse(reply=reply)
