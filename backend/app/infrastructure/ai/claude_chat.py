import asyncio
from app.core.config import settings
from typing import List, Dict


SYSTEM_PROMPT = """Tu es un expert en carrosserie automobile et en pièces détachées au Maroc.
Tu aides les utilisateurs à comprendre les dégâts de leur voiture, estimer les prix des pièces
(en dirhams marocains), et les orienter vers les meilleurs choix (neuf vs occasion).
Réponds toujours en français, sois précis et professionnel."""


class ClaudeChat:
    def __init__(self):
        self._use_mock = settings.ANTHROPIC_API_KEY in ("your-anthropic-api-key-here", "", None)
        if not self._use_mock:
            import anthropic
            self._client = anthropic.Anthropic(api_key=settings.ANTHROPIC_API_KEY)

    async def send_message(
        self,
        user_message: str,
        history: List[Dict],
        estimation_context: str = "",
    ) -> str:
        if self._use_mock:
            return (
                "Je suis l'assistant expert carrosserie. "
                "Pour utiliser le chat, veuillez configurer votre clé ANTHROPIC_API_KEY dans le fichier .env."
            )

        system = SYSTEM_PROMPT
        if estimation_context:
            system += f"\n\nContexte du dossier actuel :\n{estimation_context}"

        messages = history + [{"role": "user", "content": user_message}]

        response = await asyncio.to_thread(
            self._client.messages.create,
            model="claude-sonnet-4-6",
            max_tokens=1024,
            system=system,
            messages=messages,
        )
        return response.content[0].text
