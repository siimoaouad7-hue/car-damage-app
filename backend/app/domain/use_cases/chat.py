from typing import Dict, List

from app.domain.services.chat_assistant import ChatAssistant

MAX_HISTORY = 20  # limite le coût et la taille des requêtes


class ChatWithAssistantUseCase:
    def __init__(self, assistant: ChatAssistant):
        self._assistant = assistant

    async def execute(
        self, message: str, history: List[Dict[str, str]], estimation_context: str = ""
    ) -> str:
        clean = [
            {"role": m["role"], "content": m["content"]}
            for m in history[-MAX_HISTORY:]
            if m.get("role") in ("user", "assistant") and m.get("content")
        ]
        return await self._assistant.reply(message.strip(), clean, estimation_context)
