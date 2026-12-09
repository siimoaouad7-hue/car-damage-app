from typing import Dict, List

from app.domain.services.chat_assistant import ChatAssistant

SYSTEM_PROMPT = """Tu es un expert en carrosserie automobile et en pièces détachées au Maroc.
Tu aides les utilisateurs à comprendre les dégâts de leur voiture, estimer les prix des pièces
(en dirhams marocains), et les orienter vers les meilleurs choix (neuf vs occasion).
Sois précis et professionnel."""

# La langue de réponse suit celle de l'app (choisie par l'utilisateur).
LANGUAGE_RULES = {
    "fr": "Réponds en français.",
    "ar": "Réponds en arabe (arabe standard, compréhensible au Maroc).",
    "en": "Answer in English.",
}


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
        system = SYSTEM_PROMPT + "\n" + LANGUAGE_RULES.get(language, LANGUAGE_RULES["fr"])
        if estimation_context:
            system += f"\n\nContexte du dossier actuel :\n{estimation_context}"
        response = await self._client.messages.create(
            model=self._model,
            max_tokens=self._max_tokens,
            system=system,
            messages=[*history, {"role": "user", "content": user_message}],
        )
        return response.content[0].text
