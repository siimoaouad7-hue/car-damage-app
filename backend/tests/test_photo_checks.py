"""Contrôle de la photo envoyée : taille, format réel, image illisible,
aucune pièce reconnue. Une photo refusée ne laisse aucune trace."""
import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.api.v1.error_handlers import register_error_handlers
from app.domain.entities.damage import DetectedDamage
from app.domain.entities.part import Part
from app.domain.exceptions import InvalidImageError
from app.domain.use_cases.analyze_damage import MAX_IMAGE_BYTES, AnalyzeDamageUseCase
from tests.fakes import JPEG, PNG, WEBP, FakeDetector, FakeEstimations, FakeParts, FakeStorage

HOOD = Part("p2", "Capot", "الكاباو", "carrosserie", 3000.0, 1200.0, "hood")


class _UnreadableDetector(FakeDetector):
    def __init__(self):
        super().__init__([])

    def detect(self, image_bytes):
        raise InvalidImageError("image_unreadable")


def _uc(detector=None):
    storage, repo = FakeStorage(), FakeEstimations()
    detector = detector or FakeDetector([DetectedDamage("hood", 0.8)])
    return AnalyzeDamageUseCase(detector, FakeParts([HOOD]), storage, repo), storage, repo


async def _refused(uc_parts, image, code):
    uc, storage, repo = uc_parts
    with pytest.raises(InvalidImageError) as e:
        await uc.execute("u1", image)
    assert e.value.code == code
    assert storage.uploads == 0 and repo.saved == []  # aucune trace


@pytest.mark.parametrize("image", [JPEG, PNG, WEBP])
async def test_accepted_formats(image):
    uc, storage, repo = _uc()
    est = await uc.execute("u1", image)
    assert est.total_new == 3000.0 and storage.uploads == 1 and repo.saved == [est]


async def test_too_large():
    await _refused(_uc(), JPEG + b"0" * MAX_IMAGE_BYTES, "image_too_large")


@pytest.mark.parametrize("image", [b"%PDF-1.7 ...", b"GIF89a....", b"", b"<html>"])
async def test_wrong_type(image):
    await _refused(_uc(), image, "image_type")


async def test_unreadable_image():
    await _refused(_uc(_UnreadableDetector()), JPEG, "image_unreadable")


async def test_no_part_detected():
    await _refused(_uc(FakeDetector([])), JPEG, "no_part_detected")


async def test_unknown_parts_only_count_as_no_part():
    await _refused(_uc(FakeDetector([DetectedDamage("spoiler", 0.9)])), JPEG, "no_part_detected")


def test_api_returns_422_with_code():
    app = FastAPI()
    register_error_handlers(app)

    @app.get("/x")
    def x():
        raise InvalidImageError("image_type")

    r = TestClient(app).get("/x")
    assert r.status_code == 422
    assert r.json() == {"detail": "Photo refusée", "errors": [{"field": "file", "code": "image_type"}]}


async def test_detection_does_not_block_the_server():
    """Pendant une détection lente, les autres tâches continuent de tourner."""
    import asyncio
    import time

    class _SlowDetector(FakeDetector):
        def detect(self, image_bytes):
            time.sleep(0.3)  # calcul long et synchrone, comme YOLO
            return super().detect(image_bytes)

    uc, _, _ = _uc(_SlowDetector([DetectedDamage("hood", 0.8)]))
    start = time.perf_counter()

    async def other_request():
        await asyncio.sleep(0.05)  # une autre requête, courte
        return time.perf_counter() - start

    _, other_done_after = await asyncio.gather(uc.execute("u1", JPEG), other_request())
    # Sans thread, la boucle serait figée : l'autre requête attendrait la fin
    # de la détection (≥ 0,3 s). Avec le thread, elle répond tout de suite.
    assert other_done_after < 0.2
