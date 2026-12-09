from typing import Dict, List

import httpx

from app.domain.services.chat_assistant import ChatAssistant
from app.infrastructure.ai.prompt import system_prompt


class OllamaChatAssistant(ChatAssistant):
    """Assistant gratuit pour le développement : modèle local servi par Ollama."""

    def __init__(self, base_url: str, model: str, timeout: float = 120.0):
        self._url = base_url.rstrip("/") + "/api/chat"
        self._model = model
        self._timeout = timeout  # premier appel lent : Ollama charge le modèle en mémoire

    async def reply(
        self,
        user_message: str,
        history: List[Dict[str, str]],
        estimation_context: str = "",
        language: str = "fr",
    ) -> str:
        messages = [
            {"role": "system", "content": system_prompt(language, estimation_context)},
            *history,
            {"role": "user", "content": user_message},
        ]
        async with httpx.AsyncClient(timeout=self._timeout) as client:
            r = await client.post(self._url, json={"model": self._model, "messages": messages, "stream": False})
            r.raise_for_status()
            return r.json()["message"]["content"]
