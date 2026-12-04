"""
Entraînement YOLOv8s-seg pour la détection des pièces de carrosserie.

Datasets :
  run_full  — carparts-seg (Ultralytics Hub, ~1 Go, 19 classes gauche/droite)
  run_v2    — carparts-seg-v2 (local, classes gauche/droite fusionnées)
              Générer d'abord : py -3.12 ml/remap_parts.py

Sorties :
  ml/models/parts/run_test/  (1 epoch, vérification rapide)
  ml/models/parts/run_full/  (50 epochs, dataset original)
  ml/models/parts/run_v2/    (60 epochs, dataset v2 sans gauche/droite)
"""
import argparse
from pathlib import Path

from ultralytics import YOLO

PROJECT_DIR = Path(__file__).parent / "models" / "parts"
REPO_ROOT   = Path(__file__).parent.parent
DATA_V2     = REPO_ROOT / "datasets" / "carparts-seg-v2" / "data.yaml"


def train(epochs: int, batch: int, run_name: str, data: str, fliplr: float = 0.5) -> None:
    # yolov8s-seg : variante "small" avec tête de segmentation d'instance.
    # Choix "s" : meilleure précision que "n" sans saturer la RTX 4070.
    model = YOLO("yolov8s-seg.pt")

    model.train(
        data=data,
        epochs=epochs,
        imgsz=640,
        batch=batch,
        device=0,
        project=str(PROJECT_DIR),
        name=run_name,
        exist_ok=True,
        amp=True,
        cache=True,
        workers=4,
        patience=20,
        fliplr=fliplr,  # 0.0 pour v2 : les classes n'ont plus de côté, fliplr est sûr
        save=True,
        plots=True,
        verbose=True,
    )

    best = PROJECT_DIR / run_name / "weights" / "best.pt"
    print(f"\n✓ Entraînement terminé. Meilleur modèle : {best}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        description="Entraîne YOLOv8s-seg sur carparts-seg ou carparts-seg-v2"
    )
    parser.add_argument(
        "--v2",
        action="store_true",
        help=(
            "Entraîne sur carparts-seg-v2 (classes fusionnées, 60 epochs, run_v2). "
            "Requiert d'avoir lancé ml/remap_parts.py au préalable."
        ),
    )
    parser.add_argument(
        "--test",
        action="store_true",
        help="Lance 1 epoch de vérification (détecte les erreurs de config rapidement)",
    )
    parser.add_argument(
        "--epochs",
        type=int,
        default=None,
        help="Nombre d'epochs (défaut : 60 pour --v2, 50 sinon)",
    )
    parser.add_argument(
        "--batch",
        type=int,
        default=8,
        help="Taille de batch (défaut : 8). Réduire à 4 si CUDA out of memory.",
    )
    args = parser.parse_args()

    if args.v2:
        if not DATA_V2.exists():
            print(f"[ERREUR] {DATA_V2} introuvable.")
            print("Lancez d'abord : py -3.12 ml/remap_parts.py")
            raise SystemExit(1)

        epochs   = args.epochs if args.epochs is not None else 60
        run_name = "run_v2"
        data     = str(DATA_V2)
        # fliplr=0.5 est maintenant SÛRE : plus de classes gauche/droite à confondre.
        # C'est précisément la correction visée — conserver 0.5 démontre l'amélioration.
        fliplr   = 0.5

        if args.test:
            print("=" * 60)
            print("TEST RAPIDE v2 — 1 epoch")
            print("=" * 60)
            train(epochs=1, batch=args.batch, run_name="run_v2_test",
                  data=data, fliplr=fliplr)
        else:
            print("=" * 60)
            print(f"ENTRAÎNEMENT v2 — {epochs} epochs, dataset {DATA_V2.parent.name}")
            print("=" * 60)
            train(epochs=epochs, batch=args.batch, run_name=run_name,
                  data=data, fliplr=fliplr)

    else:
        epochs   = args.epochs if args.epochs is not None else 50
        data     = "carparts-seg.yaml"

        if args.test:
            print("=" * 60)
            print("TEST RAPIDE — 1 epoch pour valider la configuration")
            print("=" * 60)
            train(epochs=1, batch=args.batch, run_name="run_test",
                  data=data)
        else:
            print("=" * 60)
            print(f"ENTRAÎNEMENT COMPLET — {epochs} epochs")
            print("=" * 60)
            train(epochs=epochs, batch=args.batch, run_name="run_full",
                  data=data)
