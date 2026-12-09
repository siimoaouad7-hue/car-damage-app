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
    # Seulement l'identifiant : le serveur relit l'estimation et écrit lui-même
    # le contexte donné à l'assistant (jamais de texte libre venant de l'app).
    estimation_id: Optional[str] = Field(default=None, max_length=64)
    # Langue de l'app : l'assistant répond dans cette langue (liste fermée).
    language: Literal["fr", "ar", "en"] = "fr"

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
