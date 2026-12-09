"""
Entraînement YOLOv8s-seg du modèle des DÉGÂTS (6 types) sur ml/datasets/degats/unifie/.

Usage (depuis la racine du dépôt) :
  py -3.12 ml/train_damage.py            -> ml/models/degats/run_v1/
  py -3.12 ml/train_damage.py --resume   -> reprend run_v1 depuis weights/last.pt (même réglages)
  py -3.12 ml/train_damage.py --imgsz 1024 --batch 4 --name run_v2_1024
Le PC ne se met pas en veille tant que l'entraînement tourne (réglages Windows inchangés).
"""
from __future__ import annotations

import argparse
import ctypes
import sys
from contextlib import contextmanager
from pathlib import Path

ML = Path(__file__).resolve().parent
DATA = ML / "datasets" / "degats" / "unifie" / "data.yaml"
PROJECT = ML / "models" / "degats"

ES_CONTINUOUS, ES_SYSTEM_REQUIRED = 0x80000000, 0x00000001


@contextmanager
def keep_awake(set_state=None):
    """Empêche la mise en veille pendant le bloc, puis rend la main à Windows (même en cas d'erreur)."""
    if set_state is None:
        set_state = ctypes.windll.kernel32.SetThreadExecutionState if sys.platform == "win32" else (lambda s: 1)
    set_state(ES_CONTINUOUS | ES_SYSTEM_REQUIRED)
    try:
        yield
    finally:
        set_state(ES_CONTINUOUS)


def last_checkpoint(name: str) -> Path:
    last = PROJECT / name / "weights" / "last.pt"
    if not last.exists():
        raise SystemExit(f"Pas de sauvegarde à reprendre : {last}")
    return last


def train(epochs: int, batch: int, name: str, resume: bool = False, imgsz: int = 640) -> Path:
    from ultralytics import YOLO

    if resume:  # last.pt garde les réglages, l'époque atteinte et l'état de l'optimiseur
        with keep_awake():
            print("Anti-veille : actif", flush=True)
            YOLO(str(last_checkpoint(name))).train(resume=True)
        print("Anti-veille : désactivé", flush=True)
        return PROJECT / name / "weights" / "best.pt"

    model = YOLO(str(ML.parent / "yolov8s-seg.pt"))  # pré-entraîné COCO : on part de formes déjà apprises
    with keep_awake():
        print("Anti-veille : actif", flush=True)
        model.train(
            data=str(DATA), epochs=epochs, imgsz=imgsz, batch=batch, device=0,
            project=str(PROJECT), name=name, exist_ok=True,
            patience=20,      # arrêt si la validation ne progresse plus depuis 20 époques (surapprentissage)
            seed=42, deterministic=True,
            amp=True, cache=True, workers=4,
            close_mosaic=10,  # augmentations par défaut (mosaic, hsv, fliplr) ; mosaic coupée les 10 dernières
            plots=True, verbose=True,
        )
    print("Anti-veille : désactivé", flush=True)
    return PROJECT / name / "weights" / "best.pt"


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--epochs", type=int, default=100)
    ap.add_argument("--batch", type=int, default=8, help="8 tient sur la RTX 4070 portable (8 Go)")
    ap.add_argument("--name", default="run_v1")
    ap.add_argument("--imgsz", type=int, default=640, help="1024 pour mieux voir les rayures fines (batch 4)")
    ap.add_argument("--resume", action="store_true", help="reprend l'entraînement interrompu depuis last.pt")
    a = ap.parse_args()
    print(f"Meilleur modèle : {train(a.epochs, a.batch, a.name, a.resume, a.imgsz)}")
