from typing import List, Literal, Optional

from pydantic import BaseModel, Field, field_validator

# Identique à l'app (ChatMessageRules.maxLength).
CHAT_MESSAGE_MAX_LENGTH = 1000


class ChatTurn(BaseModel):
    role: Literal["user", "assistant"]
    content: str = Field(max_length=4000)


class ChatRequest(BaseModel):
    message: str = Field(max_length=CHAT_MESSAGE_MAX_LENGTH)
    history: List[ChatTurn] = Field(default=[], max_length=50)
    estimation_context: Optional[str] = Field(default=None, max_length=8000)

    @field_validator("message")
    @classmethod
    def _message(cls, v: str) -> str:
        # Un message fait seulement d'espaces n'a rien à envoyer à l'assistant.
        v = v.strip()
        if not v:
            raise ValueError("message vide")
        return v


class ChatResponse(BaseModel):
    reply: str
