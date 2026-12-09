"""Règles métier critiques : prix de l'estimation, filtres de détection, rôles.

Complète test_use_cases.py et test_auth.py sur les cas limites."""
from datetime import datetime

import pytest

from app.domain.entities.damage import DetectedDamage, classify_severity
from app.domain.entities.part import Part
from app.domain.entities.user import ROLE_ADMIN, ROLE_CLIENT, ROLE_GARAGIST, ROLE_GARAGIST_PENDING, User
from app.domain.exceptions import InvalidImageError, ProfileAlreadyExistsError, ProfileMissingError
from app.domain.use_cases.analyze_damage import AnalyzeDamageUseCase, keep_reliable
from app.domain.use_cases.auth import ROLE_FOR_ACCOUNT_TYPE, CreateProfileUseCase, GetCurrentUserUseCase
from tests.fakes import JPEG, FakeDetector, FakeEstimations, FakeParts, FakeStorage, FakeUsers, identity

BUMPER = Part("p1", "Pare-choc avant", "البامبر", "carrosserie", 2499.5, 800.25, "front_bumper")
DOOR = Part("p2", "Porte avant", "الباب", "carrosserie", 4200.0, 1500.0, "front_door")


def _box(x1, y1, x2, y2):
    """Même cadre en pixels (image 1000 × 1000) et de 0 à 1."""
    return {"bbox": [x1, y1, x2, y2], "bbox_norm": [x1 / 1000, y1 / 1000, x2 / 1000, y2 / 1000]}


# ── Prix de l'estimation ──────────────────────────────────────────────────────
async def _analyze(*damages, parts=(BUMPER, DOOR)):
    storage, repo = FakeStorage(), FakeEstimations()
    uc = AnalyzeDamageUseCase(FakeDetector(list(damages)), FakeParts(list(parts)), storage, repo)
    return uc, storage, repo


async def test_totaux_exacts_avec_centimes():
    uc, _, _ = await _analyze(
        DetectedDamage("front_bumper", 0.9, **_box(100, 500, 400, 700)),
        DetectedDamage("front_door", 0.8, **_box(500, 300, 800, 700)),
    )
    est = await uc.execute("u1", JPEG)
    assert est.total_new == pytest.approx(6699.5)
    assert est.total_used == pytest.approx(2300.25)
    assert est.total_used <= est.total_new  # l'occasion n'est jamais plus chère ici


async def test_piece_peu_sure_ni_comptee_ni_facturee():
    uc, _, _ = await _analyze(
        DetectedDamage("front_bumper", 0.9),
        DetectedDamage("front_door", 0.69),  # sous le seuil de 0,7
    )
    est = await uc.execute("u1", JPEG)
    assert [l.part_name for l in est.lines] == ["Pare-choc avant"]
    assert est.total_new == pytest.approx(2499.5)


async def test_meme_zone_facturee_une_seule_fois():
    uc, _, _ = await _analyze(
        DetectedDamage("front_bumper", 0.95, **_box(100, 500, 400, 700)),
        DetectedDamage("front_bumper", 0.9, **_box(101, 501, 401, 701)),  # doublon du modèle
    )
    est = await uc.execute("u1", JPEG)
    assert len(est.lines) == 1 and est.total_new == pytest.approx(2499.5)


async def test_rien_de_sur_photo_ni_stockee_ni_enregistree():
    uc, storage, repo = await _analyze(DetectedDamage("front_bumper", 0.5))
    with pytest.raises(InvalidImageError):
        await uc.execute("u1", JPEG)
    assert storage.uploads == 0 and repo.saved == []


@pytest.mark.parametrize("conf, severity", [
    (0.79, "moderate"), (0.8, "severe"), (0.5, "moderate"), (0.49, "light"),
])
def test_gravite_aux_seuils(conf, severity):
    assert classify_severity(conf) == severity


# ── Filtres de détection ──────────────────────────────────────────────────────
def test_doublon_garde_le_plus_sur_meme_si_il_arrive_en_second():
    kept = keep_reliable([
        DetectedDamage("tailgate", 0.75, **_box(100, 100, 500, 500)),
        DetectedDamage("trunk", 0.95, **_box(100, 100, 505, 505)),
    ])
    assert [d.part_label for d in kept] == ["trunk"]


def test_zones_voisines_gardees_toutes_les_deux():
    kept = keep_reliable([
        DetectedDamage("front_door", 0.9, **_box(100, 100, 500, 500)),
        DetectedDamage("back_door", 0.9, **_box(450, 100, 850, 500)),  # recouvrement faible
    ])
    assert len(kept) == 2


def test_gros_plan_exactement_un_quart_est_ignore_s_il_touche_le_bord():
    exactly_quarter = DetectedDamage("hood", 0.9, **_box(0, 0, 500, 500))  # 25 %, au bord
    just_above = DetectedDamage("hood", 0.9, **_box(0, 0, 510, 500))       # > 25 % : gros plan
    assert keep_reliable([exactly_quarter]) == []
    assert len(keep_reliable([just_above])) == 1


def test_piece_a_moins_de_1_pourcent_du_bord_est_coupee():
    near_edge = DetectedDamage("back_light", 0.9, **_box(5, 400, 100, 500))     # 0,5 % du bord
    inside = DetectedDamage("back_light", 0.9, **_box(20, 400, 120, 500))       # 2 % du bord
    assert keep_reliable([near_edge]) == []
    assert len(keep_reliable([inside])) == 1


# ── Rôles décidés par le serveur ──────────────────────────────────────────────
def test_seuls_client_et_garagiste_en_attente_peuvent_etre_choisis():
    assert ROLE_FOR_ACCOUNT_TYPE == {"client": ROLE_CLIENT, "garagiste": ROLE_GARAGIST_PENDING}
    assert ROLE_ADMIN not in ROLE_FOR_ACCOUNT_TYPE.values()
    assert ROLE_GARAGIST not in ROLE_FOR_ACCOUNT_TYPE.values()


async def test_type_de_compte_inconnu_refuse_sans_rien_creer():
    users = FakeUsers()
    with pytest.raises(KeyError):
        await CreateProfileUseCase(users).execute(identity("a"), "Ali", "admin")
    assert users.users == []


async def test_un_admin_reste_admin_a_la_connexion():
    admin = User("a1", "admin@b.ma", "Admin", ROLE_ADMIN, "fb-admin", True, datetime(2026, 1, 1))
    found = await GetCurrentUserUseCase(FakeUsers(admin)).execute(identity("fb-admin", email="admin@b.ma"))
    assert found.role == ROLE_ADMIN


async def test_un_garagiste_ne_peut_pas_recreer_un_compte_client():
    users = FakeUsers()
    await CreateProfileUseCase(users).execute(identity("g"), "Garage", "garagiste")
    with pytest.raises(ProfileAlreadyExistsError):
        await CreateProfileUseCase(users).execute(identity("g"), "Garage", "client")
    assert users.users[0].role == ROLE_GARAGIST_PENDING


async def test_adresse_deja_liee_a_un_autre_compte_firebase_n_est_pas_volee():
    # Même e-mail mais autre uid Firebase : pas de rattachement automatique.
    owner = User("u1", "ali@b.ma", "Ali", ROLE_CLIENT, "fb-owner", True, datetime(2026, 1, 1))
    users = FakeUsers(owner)
    with pytest.raises(ProfileMissingError):
        await GetCurrentUserUseCase(users).execute(identity("fb-intrus", email="ali@b.ma"))
    assert owner.firebase_uid == "fb-owner"
