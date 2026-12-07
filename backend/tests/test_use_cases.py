import pytest

from app.domain.entities.damage import DetectedDamage
from app.domain.entities.part import Part
from app.domain.exceptions import EmailAlreadyUsedError, InvalidCredentialsError, NotFoundError
from app.domain.use_cases.analyze_damage import AnalyzeDamageUseCase
from app.domain.use_cases.auth import LoginUserUseCase, RegisterUserUseCase
from app.domain.use_cases.chat import MAX_HISTORY, ChatWithAssistantUseCase
from app.domain.use_cases.estimations import GetEstimationUseCase
from app.domain.use_cases.parts import GetPartUseCase
from tests.fakes import (
    FakeAssistant, FakeDetector, FakeEstimations, FakeHasher, FakeParts,
    FakeStorage, FakeTokens, FakeUsers, JPEG,
)

BUMPER = Part("p1", "Pare-choc avant", "البامبر", "carrosserie", 2500.0, 800.0, "front_bumper", "Front bumper")
HOOD = Part("p2", "Capot", "الكاباو", "carrosserie", 3500.0, 1200.0, "hood")


async def test_register_then_login():
    users, hasher, tokens = FakeUsers(), FakeHasher(), FakeTokens()
    reg = await RegisterUserUseCase(users, hasher, tokens).execute("a@b.ma", "secret1", "  Ali ")
    assert reg.user.full_name == "Ali"
    assert reg.access_token == "tok-" + reg.user.id
    log = await LoginUserUseCase(users, hasher, tokens).execute("a@b.ma", "secret1")
    assert log.user.id == reg.user.id


async def test_register_duplicate_email():
    users, hasher, tokens = FakeUsers(), FakeHasher(), FakeTokens()
    uc = RegisterUserUseCase(users, hasher, tokens)
    await uc.execute("a@b.ma", "secret1", "Ali")
    with pytest.raises(EmailAlreadyUsedError):
        await uc.execute("a@b.ma", "autre12", "Ali")


@pytest.mark.parametrize("email,password", [("a@b.ma", "mauvais"), ("x@b.ma", "secret1")])
async def test_login_invalid_credentials(email, password):
    users, hasher, tokens = FakeUsers(), FakeHasher(), FakeTokens()
    await RegisterUserUseCase(users, hasher, tokens).execute("a@b.ma", "secret1", "Ali")
    with pytest.raises(InvalidCredentialsError):
        await LoginUserUseCase(users, hasher, tokens).execute(email, password)


async def test_analyze_prices_known_parts_and_saves():
    detector = FakeDetector([
        DetectedDamage("front_bumper", 0.9),
        DetectedDamage("hood", 0.6),
        DetectedDamage("unknown_label", 0.7),  # pièce absente du catalogue : ignorée
    ])
    repo = FakeEstimations()
    uc = AnalyzeDamageUseCase(detector, FakeParts([BUMPER, HOOD]), FakeStorage(), repo)
    est = await uc.execute("u1", JPEG)
    assert [l.part_name for l in est.lines] == ["Pare-choc avant", "Capot"]
    assert est.total_new == 6000.0
    assert est.total_used == 2000.0
    assert est.image_url.startswith("https://")
    assert repo.saved == [est]
    assert est.lines[0].part_names == {"fr": "Pare-choc avant", "ar": "البامبر", "en": "Front bumper"}
    assert est.lines[1].part_names == {"fr": "Capot", "ar": "الكاباو"}  # pas de nom anglais : absent


async def test_get_estimation_of_other_user_is_not_found():
    detector = FakeDetector([DetectedDamage("hood", 0.6)])
    repo = FakeEstimations()
    est = await AnalyzeDamageUseCase(detector, FakeParts([HOOD]), FakeStorage(), repo).execute("u1", JPEG)
    assert (await GetEstimationUseCase(repo).execute("u1", est.id)).id == est.id
    with pytest.raises(NotFoundError):
        await GetEstimationUseCase(repo).execute("u2", est.id)


async def test_get_part_not_found():
    with pytest.raises(NotFoundError):
        await GetPartUseCase(FakeParts([])).execute("nope")


async def test_chat_cleans_and_limits_history():
    assistant = FakeAssistant()
    history = [{"role": "user", "content": f"m{i}"} for i in range(MAX_HISTORY + 5)]
    history.append({"role": "system", "content": "ignore"})
    history.append({"role": "assistant", "content": ""})
    reply = await ChatWithAssistantUseCase(assistant).execute("  bonjour ", history, "ctx")
    assert reply == "ok"
    message, sent, ctx = assistant.calls[0]
    assert message == "bonjour" and ctx == "ctx"
    assert all(m["role"] in ("user", "assistant") and m["content"] for m in sent)
    assert len(sent) <= MAX_HISTORY


async def test_analyze_adds_side_to_names_from_box_positions():
    from app.domain.use_cases.analyze_damage import AnalyzeDamageUseCase

    door = Part("p3", "Porte avant", "الباب الأمامي", "carrosserie", 4500.0, 1500.0,
                "front_door", "Front door")
    light = Part("p4", "Phare avant", "المصباح الأمامي", "éclairage", 2500.0, 800.0,
                 "front_light", "Headlight")
    detector = FakeDetector([
        DetectedDamage("front_light", 0.9, bbox=[0, 0, 100, 100]),
        DetectedDamage("front_door", 0.8, bbox=[300, 0, 600, 100]),
        DetectedDamage("back_door", 0.8, bbox=[600, 0, 900, 100]),
    ])
    repo = FakeEstimations()
    uc = AnalyzeDamageUseCase(detector, FakeParts([door, light]), FakeStorage(), repo)
    est = await uc.execute("u1", JPEG)
    names = {l.damage.part_label: l.part_names for l in est.lines}
    assert names["front_door"]["fr"] == "Porte avant (côté gauche)"
    assert names["front_light"]["en"] == "Headlight (left side)"


def test_keep_reliable_drops_unsure_parts_and_duplicate_zones():
    from app.domain.use_cases.analyze_damage import keep_reliable

    # Cas de la voiture bleue (500 × 333) : 3 cadres sur la même portière.
    kept = keep_reliable([
        DetectedDamage("back_light", 0.85, bbox=[0, 49, 32, 88]),
        DetectedDamage("front_door", 0.39, bbox=[96, 0, 420, 285]),   # sous 0,5
        DetectedDamage("trunk", 0.67, bbox=[92, 0, 420, 285]),
        DetectedDamage("tailgate", 0.55, bbox=[92, 0, 421, 288]),     # même zone que trunk
        DetectedDamage("back_door", 0.44, bbox=[401, 0, 500, 284]),  # sous 0,5
        DetectedDamage("hood", 0.6),                                  # sans cadre : gardé
    ])
    assert [d.part_label for d in kept] == ["back_light", "trunk", "hood"]
    assert keep_reliable([DetectedDamage("hood", 0.5)])[0].part_label == "hood"  # 0,5 compte
