"""Assistant : contexte écrit par le serveur et plafond de messages par jour."""
import json
from datetime import date, datetime

import pytest
from sqlalchemy.ext.asyncio import async_sessionmaker, create_async_engine

from app.core.database import Base
from app.domain.entities.damage import DetectedDamage
from app.domain.entities.estimation import Estimation, EstimationLine
from app.domain.exceptions import ChatQuotaExceededError, NotFoundError
from app.domain.use_cases.chat import MAX_HISTORY, ChatWithAssistantUseCase
from app.domain.use_cases.estimations import GetEstimationUseCase
from app.infrastructure.database import models  # noqa: F401
from app.infrastructure.database.chat_quota_repository import SqlChatQuotaRepository
from app.infrastructure.database.models import UserModel
from tests.fakes import FakeAssistant, FakeEstimations, FakeQuota

ESTIMATION = Estimation(
    id="e1", user_id="u1", image_url="x",
    lines=[EstimationLine("Capot", DetectedDamage("hood", 0.9, [], "moderate"), 3500.0, 1200.0,
                          {"fr": "Capot", "ar": "غطاء المحرك"})],
    total_new=3500.0, total_used=1200.0, created_at=datetime(2026, 12, 8),
)


def _use_case(limit=30):
    assistant, quota, estimations = FakeAssistant(), FakeQuota(), FakeEstimations()
    estimations.saved.append(ESTIMATION)
    uc = ChatWithAssistantUseCase(assistant, quota, GetEstimationUseCase(estimations), limit)
    return uc, assistant, quota


async def test_history_is_cleaned_and_limited():
    uc, assistant, _ = _use_case()
    history = [{"role": "user", "content": f"m{i}"} for i in range(MAX_HISTORY + 5)]
    history += [{"role": "system", "content": "ignore"}, {"role": "assistant", "content": ""}]
    assert await uc.execute("u1", "  bonjour ", history) == "ok"
    message, sent, ctx = assistant.calls[0]
    assert message == "bonjour" and ctx == ""
    assert all(m["role"] in ("user", "assistant") and m["content"] for m in sent)
    assert len(sent) <= MAX_HISTORY


async def test_context_is_written_by_the_server_from_the_estimation():
    uc, assistant, _ = _use_case()
    await uc.execute("u1", "neuf ou occasion ?", [], estimation_id="e1")
    ctx = assistant.calls[0][2]
    assert "Capot" in ctx and "neuf 3500 MAD" in ctx and "occasion 1200 MAD" in ctx


async def test_estimation_of_another_user_is_refused_without_counting():
    uc, assistant, quota = _use_case()
    with pytest.raises(NotFoundError):
        await uc.execute("u2", "salut", [], estimation_id="e1")
    assert assistant.calls == [] and quota.counts == {}


async def test_daily_limit():
    uc, assistant, _ = _use_case(limit=2)
    await uc.execute("u1", "1", [])
    await uc.execute("u1", "2", [])
    with pytest.raises(ChatQuotaExceededError):
        await uc.execute("u1", "3", [])
    assert len(assistant.calls) == 2  # Claude n'est pas appelé au-delà du plafond


async def test_sql_quota_counts_per_user_and_per_day(tmp_path):
    engine = create_async_engine(f"sqlite+aiosqlite:///{tmp_path / 'q.db'}")
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    Session = async_sessionmaker(engine, expire_on_commit=False)
    async with Session() as s:
        for uid in ("u1", "u2"):
            s.add(UserModel(id=uid, email=f"{uid}@b.ma", full_name="A"))
        await s.commit()
        repo = SqlChatQuotaRepository(s)
        today, tomorrow = date(2026, 12, 8), date(2026, 12, 9)
        assert [await repo.try_consume("u1", today, 2) for _ in range(3)] == [True, True, False]
        assert await repo.try_consume("u2", today, 2)       # autre utilisateur
        assert await repo.try_consume("u1", tomorrow, 2)    # nouveau jour
    await engine.dispose()


async def test_reponse_dans_la_langue_de_l_app():
    uc, assistant, _ = _use_case()
    await uc.execute("u1", "جديد أم مستعمل؟", [], estimation_id="e1", language="ar")
    assert assistant.language == "ar"
    assert "غطاء المحرك" in assistant.calls[0][2]  # pièce nommée en arabe dans le contexte


def test_langue_refusee_si_inconnue():
    from pydantic import ValidationError

    from app.api.v1.schemas.chat import ChatRequest

    assert ChatRequest(message="hi").language == "fr"
    with pytest.raises(ValidationError):
        ChatRequest(message="hi", language="de")


def test_consigne_de_langue_dans_le_prompt_claude():
    from app.infrastructure.ai.prompt import LANGUAGE_RULES

    assert set(LANGUAGE_RULES) == {"fr", "ar", "en"}


async def test_ollama_envoie_consigne_historique_et_message(monkeypatch):
    import httpx

    from app.infrastructure.ai.ollama_assistant import OllamaChatAssistant

    sent = {}

    def handler(request: httpx.Request) -> httpx.Response:
        sent["url"], sent["body"] = str(request.url), json.loads(request.content)
        return httpx.Response(200, json={"message": {"role": "assistant", "content": "مرحبا"}})

    real = httpx.AsyncClient
    monkeypatch.setattr(httpx, "AsyncClient", lambda **kw: real(transport=httpx.MockTransport(handler), **kw))
    answer = await OllamaChatAssistant("http://localhost:11434/", "qwen2.5:7b").reply(
        "صدام؟", [{"role": "user", "content": "avant"}], "Pare-choc : 2500 MAD", language="ar")
    assert answer == "مرحبا"
    assert sent["url"] == "http://localhost:11434/api/chat"
    body = sent["body"]
    assert body["model"] == "qwen2.5:7b" and body["stream"] is False
    assert body["messages"][0]["role"] == "system" and "arabe" in body["messages"][0]["content"]
    assert "2500 MAD" in body["messages"][0]["content"]
    assert [m["content"] for m in body["messages"][1:]] == ["avant", "صدام؟"]


def test_ia_chatbot_choisit_le_fournisseur():
    from app.core.config import Settings
    from app.core.container import build_services
    from app.infrastructure.ai.mock_assistant import MockChatAssistant
    from app.infrastructure.ai.ollama_assistant import OllamaChatAssistant

    base = dict(DATABASE_URL="sqlite://", CLOUDINARY_CLOUD_NAME="x", CLOUDINARY_API_KEY="",
                CLOUDINARY_API_SECRET="", DAMAGE_DETECTOR="mock", _env_file=None)
    assert isinstance(build_services(Settings(**base)).assistant, OllamaChatAssistant)  # par défaut
    claude_sans_cle = Settings(**base, IA_CHATBOT="claude", ANTHROPIC_API_KEY="")
    assert isinstance(build_services(claude_sans_cle).assistant, MockChatAssistant)
