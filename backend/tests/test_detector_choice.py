"""Choix du détecteur au démarrage et indicateur /health."""
import pytest

from app.core.config import settings
from app.core.container import build_detector
from app.infrastructure.cv.mock_detector import MOCK_LABELS, MockDamageDetector
from app.infrastructure.database.seed import PARTS_DATA


def test_mock_mode_is_explicit():
    s = settings.model_copy(update={"DAMAGE_DETECTOR": "mock"})
    detector, name = build_detector(s)
    assert name == "mock" and isinstance(detector, MockDamageDetector)


def test_auto_falls_back_to_mock_when_model_is_missing():
    s = settings.model_copy(update={"DAMAGE_DETECTOR": "auto", "PARTS_MODEL_PATH": "absent/best.pt"})
    assert build_detector(s)[1] == "mock"


def test_yolo_mode_fails_loudly_when_model_is_missing():
    s = settings.model_copy(update={"DAMAGE_DETECTOR": "yolo", "PARTS_MODEL_PATH": "absent/best.pt"})
    with pytest.raises(FileNotFoundError):
        build_detector(s)


def test_relative_model_path_is_resolved_from_repo_root():
    path = settings.resolved_parts_model_path()
    assert path.is_absolute() and path.parts[-4:] == ("parts", "run_v2", "weights", "best.pt")


def test_mock_labels_are_all_priced_in_catalog():
    assert set(MOCK_LABELS) <= {d["yolo_label"] for d in PARTS_DATA}


def test_health_reports_active_detector():
    from types import SimpleNamespace

    from fastapi.testclient import TestClient

    from app.main import app

    app.state.services = SimpleNamespace(detector_name="yolo")
    # Sans « with » : le lifespan (base, modèle) n'est pas lancé.
    r = TestClient(app).get("/health")
    assert r.json() == {"status": "ok", "detector": "yolo"}


def test_damage_zone_is_also_sent_from_0_to_1():
    from app.api.v1.schemas.estimation import DamageOut
    from app.infrastructure.cv.mock_detector import MockDamageDetector

    d = MockDamageDetector().detect(b"")[0]
    out = DamageOut.model_validate(d).model_dump()
    assert len(out["bbox_norm"]) == 4 and all(0 <= v <= 1 for v in out["bbox_norm"])
    assert out["bbox"] == d.bbox  # l'ancien champ en pixels reste
