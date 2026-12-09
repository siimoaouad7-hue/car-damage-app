from typing import Dict, List

from app.domain.services.chat_assistant import ChatAssistant
from app.infrastructure.ai.prompt import system_prompt


class ClaudeChatAssistant(ChatAssistant):
    def __init__(self, api_key: str, model: str, max_tokens: int = 1024):
        import anthropic

        # Client asynchrone : pas de thread bloqué pendant la réponse.
        self._client = anthropic.AsyncAnthropic(api_key=api_key)
        self._model = model
        self._max_tokens = max_tokens

    async def reply(
        self,
        user_message: str,
        history: List[Dict[str, str]],
        estimation_context: str = "",
        language: str = "fr",
    ) -> str:
        response = await self._client.messages.create(
            model=self._model,
            max_tokens=self._max_tokens,
            system=system_prompt(language, estimation_context),
            messages=[*history, {"role": "user", "content": user_message}],
        )
        return response.content[0].text
