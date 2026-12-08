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
