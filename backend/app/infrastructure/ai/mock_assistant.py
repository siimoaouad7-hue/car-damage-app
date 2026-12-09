from typing import Dict, List

from app.domain.services.chat_assistant import ChatAssistant


class MockChatAssistant(ChatAssistant):
    """Réponse fixe tant qu'aucune clé ANTHROPIC_API_KEY n'est configurée."""

    async def reply(
        self,
        user_message: str,
        history: List[Dict[str, str]],
        estimation_context: str = "",
        language: str = "fr",
    ) -> str:
        return (
            "Je suis l'assistant expert carrosserie. "
            "Pour utiliser le chat, configurez la clé ANTHROPIC_API_KEY du serveur."
        )
