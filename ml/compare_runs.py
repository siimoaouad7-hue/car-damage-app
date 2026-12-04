"""
compare_runs.py — Compare run_full et run_v2 (mAP50 et mAP50-95 masque,
global et par classe) dans un tableau imprimé dans le terminal.

Usage :
  py -3.12 ml/compare_runs.py              # global seulement (depuis results.csv)
  py -3.12 ml/compare_runs.py --validate   # + par classe (lance YOLO val, ~5 min)

  # Chemins personnalisés :
  py -3.12 ml/compare_runs.py --validate \\
      --data-full carparts-seg.yaml \\
      --data-v2   datasets/carparts-seg-v2/data.yaml \\
      --device cpu
"""

from __future__ import annotations

import argparse
import csv
from pathlib import Path

# ---------------------------------------------------------------------------
# Lecture des métriques globales depuis results.csv
# ---------------------------------------------------------------------------

MODELS_DIR = Path(__file__).parent / "models" / "parts"

COL_MAP50_M  = "metrics/mAP50(M)"
COL_MAP_M    = "metrics/mAP50-95(M)"
COL_MAP50_B  = "metrics/mAP50(B)"
COL_MAP_B    = "metrics/mAP50-95(B)"
COL_EPOCH    = "epoch"


def read_best_global(run_dir: Path) -> dict[str, float] | None:
    """
    Lit results.csv et retourne les métriques du meilleur epoch
    (critère : mAP50-masque maximal).
    Retourne None si le fichier est absent ou vide.
    """
    csv_path = run_dir / "results.csv"
    if not csv_path.exists():
        return None

    rows: list[dict] = []
    with open(csv_path, newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        for row in reader:
            # Les colonnes peuvent avoir des espaces en préfixe
            rows.append({k.strip(): v.strip() for k, v in row.items()})

    if not rows:
        return None

    best = max(rows, key=lambda r: float(r.get(COL_MAP50_M, 0)))
    return {
        "epoch":       int(float(best.get(COL_EPOCH, 0))),
        "total_epoch": len(rows),
        "map50_M":     float(best.get(COL_MAP50_M, 0)),
        "map_M":       float(best.get(COL_MAP_M, 0)),
        "map50_B":     float(best.get(COL_MAP50_B, 0)),
        "map_B":       float(best.get(COL_MAP_B, 0)),
    }


# ---------------------------------------------------------------------------
# Validation par classe via ultralytics
# ---------------------------------------------------------------------------

def get_per_class_metrics(
    weights: Path, data_yaml: str, device: str
) -> dict[str, dict[str, float]]:
    """
    Lance YOLO val et retourne {class_name: {map50, map}}.
    Retourne un dict vide si la validation échoue.
    """
    if not weights.exists():
        print(f"  [SKIP] Poids introuvables : {weights}")
        return {}

    try:
        from ultralytics import YOLO

        model = YOLO(str(weights))
        results = model.val(
            data=data_yaml,
            device=device,
            verbose=False,
            plots=False,
            save=False,
            save_json=False,
        )

        seg = results.seg
        ap_idx  = seg.ap_class_index  # indices des classes présentes
        ap50    = seg.ap50            # mAP50 par classe (aligné avec ap_idx)
        ap      = seg.ap              # mAP50-95 par classe
        names   = model.names         # {id: name}

        return {
            names[int(cid)]: {"map50": float(m50), "map": float(m)}
            for cid, m50, m in zip(ap_idx, ap50, ap)
        }

    except Exception as exc:
        print(f"  [AVERTISSEMENT] Validation échouée : {exc}")
        return {}


# ---------------------------------------------------------------------------
# Affichage des tableaux
# ---------------------------------------------------------------------------

def _fmt(val: float | None) -> str:
    return f"{val:.4f}" if val is not None else "  —   "


def print_global_table(
    full: dict | None,
    v2: dict | None,
) -> None:
    print("\n┌─────────────────────────────────────────────────────┐")
    print("│           MÉTRIQUES GLOBALES (meilleur epoch)       │")
    print("├──────────────────────┬──────────────┬───────────────┤")
    print(f"│ {'Métrique':<20} │ {'run_full':^12} │ {'run_v2':^13} │")
    print("├──────────────────────┼──────────────┼───────────────┤")

    def row(label: str, key: str) -> None:
        fv = _fmt(full[key] if full else None)
        vv = _fmt(v2[key] if v2 else None)
        print(f"│ {label:<20} │ {fv:^12} │ {vv:^13} │")

    if full:
        print(f"│ {'Epoch (meilleur)':<20} │ {full['epoch']:>4}/{full['total_epoch']:<6}  │", end="")
    else:
        print(f"│ {'Epoch (meilleur)':<20} │ {'—':^12} │", end="")
    if v2:
        print(f" {v2['epoch']:>4}/{v2['total_epoch']:<7} │")
    else:
        print(f" {'—':^13} │")

    row("mAP50 Masque",    "map50_M")
    row("mAP50-95 Masque", "map_M")
    row("mAP50 Boîte",     "map50_B")
    row("mAP50-95 Boîte",  "map_B")
    print("└──────────────────────┴──────────────┴───────────────┘")


def print_per_class_table(
    title: str,
    metrics: dict[str, dict[str, float]],
) -> None:
    if not metrics:
        print(f"\n[{title}] Aucune métrique par classe disponible.")
        return

    col = 28
    print(f"\n┌{'─' * (col + 32)}┐")
    print(f"│  {title:<{col + 30}}│")
    print(f"├{'─' * col}┬{'─' * 14}┬{'─' * 15}┤")
    print(f"│ {'Classe':<{col - 2}} │ {'mAP50':^12} │ {'mAP50-95':^13} │")
    print(f"├{'─' * col}┼{'─' * 14}┼{'─' * 15}┤")

    for name, vals in sorted(metrics.items()):
        m50 = _fmt(vals.get("map50"))
        m   = _fmt(vals.get("map"))
        print(f"│ {name:<{col - 2}} │ {m50:^12} │ {m:^13} │")

    global_map50 = sum(v["map50"] for v in metrics.values()) / len(metrics)
    global_map   = sum(v["map"]   for v in metrics.values()) / len(metrics)
    print(f"├{'─' * col}┼{'─' * 14}┼{'─' * 15}┤")
    print(f"│ {'MOYENNE':<{col - 2}} │ {_fmt(global_map50):^12} │ {_fmt(global_map):^13} │")
    print(f"└{'─' * col}┴{'─' * 14}┴{'─' * 15}┘")


# ---------------------------------------------------------------------------
# CLI
# ---------------------------------------------------------------------------

def main() -> None:
    repo_root = Path(__file__).parent.parent

    parser = argparse.ArgumentParser(
        description="Compare les métriques mask de run_full et run_v2"
    )
    parser.add_argument(
        "--validate", action="store_true",
        help="Lance YOLO val pour obtenir les métriques par classe",
    )
    parser.add_argument(
        "--data-full", default="carparts-seg.yaml",
        help="data.yaml pour valider run_full (défaut: carparts-seg.yaml)",
    )
    parser.add_argument(
        "--data-v2",
        default=str(repo_root / "datasets" / "carparts-seg-v2" / "data.yaml"),
        help="data.yaml pour valider run_v2",
    )
    parser.add_argument(
        "--device", default="0",
        help="Device YOLO : '0' (GPU 0), 'cpu', etc. (défaut: 0)",
    )
    args = parser.parse_args()

    run_full_dir = MODELS_DIR / "run_full"
    run_v2_dir   = MODELS_DIR / "run_v2"

    print("\n" + "=" * 55)
    print("  COMPARAISON run_full vs run_v2 — Masque YOLOv8s-seg")
    print("=" * 55)

    full_global = read_best_global(run_full_dir)
    v2_global   = read_best_global(run_v2_dir)

    if full_global is None:
        print(f"\n[INFO] run_full : results.csv absent dans {run_full_dir}")
    if v2_global is None:
        print(f"[INFO] run_v2  : results.csv absent dans {run_v2_dir}")

    print_global_table(full_global, v2_global)

    if not args.validate:
        print(
            "\nAstuce : lancez avec --validate pour obtenir les métriques par classe."
        )
        return

    print("\nValidation run_full …")
    full_weights = run_full_dir / "weights" / "best.pt"
    full_per_class = get_per_class_metrics(full_weights, args.data_full, args.device)

    print("Validation run_v2 …")
    v2_weights = run_v2_dir / "weights" / "best.pt"
    v2_per_class = get_per_class_metrics(v2_weights, args.data_v2, args.device)

    print_per_class_table("run_full — par classe", full_per_class)
    print_per_class_table("run_v2   — par classe", v2_per_class)


if __name__ == "__main__":
    main()
