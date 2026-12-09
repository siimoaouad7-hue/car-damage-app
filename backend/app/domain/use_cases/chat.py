from datetime import datetime, timezone
from typing import Dict, List, Optional

from app.domain.entities.estimation import Estimation
from app.domain.exceptions import ChatQuotaExceededError
from app.domain.repositories.chat_quota_repository import AbstractChatQuotaRepository
from app.domain.services.chat_assistant import ChatAssistant
from app.domain.use_cases.estimations import GetEstimationUseCase

MAX_HISTORY = 20  # limite le coût et la taille des requêtes


def describe_estimation(e: Estimation, language: str = "fr") -> str:
    """Contexte donné à l'assistant, écrit par le serveur à partir de sa base :
    l'app ne peut donc rien y glisser d'autre."""
    lines = [
        f"- {l.part_names.get(language) or l.part_names.get('fr', l.part_name)} (gravité : {l.damage.severity}) : "
        f"neuf {l.price_new:.0f} MAD, occasion {l.price_used:.0f} MAD"
        for l in e.lines
    ]
    return "\n".join([
        f"Estimation du {e.created_at:%d/%m/%Y} :",
        *lines,
        f"Total : neuf {e.total_new:.0f} MAD, occasion {e.total_used:.0f} MAD",
    ])


class ChatWithAssistantUseCase:
    def __init__(
        self,
        assistant: ChatAssistant,
        quota: AbstractChatQuotaRepository,
        get_estimation: GetEstimationUseCase,
        daily_limit: int,
    ):
        self._assistant = assistant
        self._quota = quota
        self._get_estimation = get_estimation
        self._daily_limit = daily_limit

    async def execute(
        self,
        user_id: str,
        message: str,
        history: List[Dict[str, str]],
        estimation_id: Optional[str] = None,
        language: str = "fr",
    ) -> str:
        # Estimation lue avant de compter le message : un identifiant inconnu ou
        # appartenant à un autre utilisateur (404) ne consomme rien.
        context = (
            describe_estimation(await self._get_estimation.execute(user_id, estimation_id), language)
            if estimation_id else ""
        )
        # shortcut: jour en UTC (remise à zéro vers 1 h au Maroc), assez pour un plafond anti-abus.
        today = datetime.now(timezone.utc).date()
        if not await self._quota.try_consume(user_id, today, self._daily_limit):
            raise ChatQuotaExceededError()
        clean = [
            {"role": m["role"], "content": m["content"]}
            for m in history[-MAX_HISTORY:]
            if m.get("role") in ("user", "assistant") and m.get("content")
        ]
        return await self._assistant.reply(message.strip(), clean, context, language)
