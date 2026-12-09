import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from train_damage import ES_CONTINUOUS, ES_SYSTEM_REQUIRED, keep_awake  # noqa: E402


def test_keep_awake_blocks_sleep_then_releases_even_on_error():
    calls = []
    with pytest.raises(RuntimeError):
        with keep_awake(calls.append):
            assert calls == [ES_CONTINUOUS | ES_SYSTEM_REQUIRED]
            raise RuntimeError("entraînement planté")
    assert calls[-1] == ES_CONTINUOUS


def test_resume_needs_an_existing_checkpoint(tmp_path, monkeypatch):
    import train_damage
    monkeypatch.setattr(train_damage, "PROJECT", tmp_path)
    with pytest.raises(SystemExit):
        train_damage.last_checkpoint("run_v1")
    (tmp_path / "run_v1" / "weights").mkdir(parents=True)
    (tmp_path / "run_v1" / "weights" / "last.pt").write_bytes(b"x")
    assert train_damage.last_checkpoint("run_v1").name == "last.pt"


def test_imgsz_and_batch_reach_yolo(monkeypatch):
    import contextlib
    import types
    import train_damage
    seen = {}

    class FakeYolo:
        def __init__(self, path): pass
        def train(self, **kw): seen.update(kw)

    monkeypatch.setitem(sys.modules, "ultralytics", types.SimpleNamespace(YOLO=FakeYolo))
    monkeypatch.setattr(train_damage, "keep_awake", contextlib.nullcontext)
    train_damage.train(1, 4, "essai", imgsz=1024)
    assert seen["imgsz"] == 1024 and seen["batch"] == 4
