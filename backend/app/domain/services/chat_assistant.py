from abc import ABC, abstractmethod
from typing import Dict, List


class ChatAssistant(ABC):
    """Assistant conversationnel (Claude, mock…)."""

    @abstractmethod
    async def reply(
        self,
        user_message: str,
        history: List[Dict[str, str]],
        estimation_context: str = "",
        language: str = "fr",
    ) -> str: ...
