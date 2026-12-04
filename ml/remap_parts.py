"""
remap_parts.py — Crée datasets/carparts-seg-v2 depuis datasets/carparts-seg
en fusionnant toutes les classes gauche/droite et en supprimant 'object'.

Fusions appliquées :
  front_left_door   + front_right_door   → front_door
  back_left_door    + back_right_door    → back_door
  front_left_light  + front_right_light  → front_light
  back_left_light   + back_right_light   → back_light
  left_mirror       + right_mirror       → mirror
  front_left_fender + front_right_fender → front_fender
  rear_left_fender  + rear_right_fender  → rear_fender
  left_rocker_panel + right_rocker_panel → rocker_panel
  object → supprimé

Pourquoi : fliplr=0.5 retourne les images sans inverser les étiquettes gauche/droite,
créant de la confusion. En supprimant toute distinction gauche/droite des classes,
fliplr devient inoffensif et le modèle apprend des caractéristiques visuelles
plutôt que positionnelles. Le côté est calculé en post-traitement.

Usage :
  py -3.12 ml/remap_parts.py                # source/sortie par défaut
  py -3.12 ml/remap_parts.py --dry-run      # aperçu sans écriture
  py -3.12 ml/remap_parts.py --src datasets/carparts-seg --out datasets/carparts-seg-v2
"""

from __future__ import annotations

import argparse
import re
import shutil
from pathlib import Path

import yaml

# ---------------------------------------------------------------------------
# Règles de fusion : nom_normalisé → nom_canonique_v2
# Les classes absentes de ce dict sont conservées telles quelles.
# ---------------------------------------------------------------------------

MERGE: dict[str, str] = {
    # Portes
    "front_left_door":    "front_door",
    "front_right_door":   "front_door",
    "back_left_door":     "back_door",
    "back_right_door":    "back_door",
    # Feux
    "front_left_light":   "front_light",
    "front_right_light":  "front_light",
    "back_left_light":    "back_light",
    "back_right_light":   "back_light",
    # Rétroviseurs
    "left_mirror":        "mirror",
    "right_mirror":       "mirror",
    # Ailes avant
    "front_left_fender":  "front_fender",
    "front_right_fender": "front_fender",
    "left_fender":        "front_fender",
    "right_fender":       "front_fender",
    # Ailes arrière
    "rear_left_fender":   "rear_fender",
    "rear_right_fender":  "rear_fender",
    "rear_left_quarter":  "rear_fender",
    "rear_right_quarter": "rear_fender",
    "left_quarter_panel": "rear_fender",
    "right_quarter_panel":"rear_fender",
    # Bas de caisse
    "left_rocker_panel":  "rocker_panel",
    "right_rocker_panel": "rocker_panel",
    "rocker_panel_left":  "rocker_panel",
    "rocker_panel_right": "rocker_panel",
    "left_sill":          "rocker_panel",
    "right_sill":         "rocker_panel",
}

DROP: set[str] = {"object"}

IMG_EXTS = {".jpg", ".jpeg", ".png", ".bmp", ".webp"}


def _normalize(name: str) -> str:
    """Minuscules + espaces/tirets → underscores."""
    return re.sub(r"[\s\-]+", "_", name.strip().lower())


# ---------------------------------------------------------------------------
# Construction du remappage old_id → new_id
# ---------------------------------------------------------------------------

def build_remap(
    src_names: dict[int, str],
) -> tuple[dict[int, int], dict[int, str]]:
    """
    Retourne (old_id → new_id, new_id → canonical_name).
    Les classes droppées sont absentes de old_id.
    L'ordre des new_id suit la première apparition de chaque nom canonique
    dans src_names (trié par old_id croissant).
    """
    canonical_order: list[str] = []
    seen: set[str] = set()

    for old_id in sorted(src_names):
        norm = _normalize(src_names[old_id])
        if norm in DROP:
            continue
        canonical = MERGE.get(norm, norm)
        if canonical not in seen:
            seen.add(canonical)
            canonical_order.append(canonical)

    canon_to_new: dict[str, int] = {c: i for i, c in enumerate(canonical_order)}
    old_to_new: dict[int, int] = {}
    for old_id, name in src_names.items():
        norm = _normalize(name)
        if norm in DROP:
            continue
        canonical = MERGE.get(norm, norm)
        old_to_new[old_id] = canon_to_new[canonical]

    new_names: dict[int, str] = {v: k for k, v in canon_to_new.items()}
    return old_to_new, new_names


# ---------------------------------------------------------------------------
# Lecture du data.yaml source
# ---------------------------------------------------------------------------

def load_source(dataset_dir: Path) -> tuple[Path, dict]:
    """Charge le data.yaml du dataset source ; retourne (yaml_path, cfg)."""
    for candidate in sorted(dataset_dir.glob("*.yaml")):
        cfg = yaml.safe_load(candidate.read_text(encoding="utf-8"))
        if "names" in cfg:
            return candidate, cfg
    raise FileNotFoundError(
        f"Aucun data.yaml avec 'names:' trouvé dans {dataset_dir}"
    )


def parse_names(cfg: dict) -> dict[int, str]:
    """Retourne {class_id: class_name} depuis data.yaml."""
    names = cfg["names"]
    if isinstance(names, list):
        return {i: n for i, n in enumerate(names)}
    return {int(k): str(v) for k, v in names.items()}


# ---------------------------------------------------------------------------
# Découverte des paires image/label
# ---------------------------------------------------------------------------

def discover_splits(dataset_dir: Path, cfg: dict) -> list[str]:
    """Retourne les clés de splits présentes (train, val, test)."""
    return [k for k in ("train", "val", "test") if cfg.get(k)]


def iter_pairs(
    dataset_dir: Path, cfg: dict, split: str
) -> list[tuple[Path, Path]]:
    """
    Itère les paires (image, label) pour un split donné.
    La structure attendue est YOLO standard : images/ ↔ labels/.
    Le champ 'path:' du YAML est ignoré pour rester portable.
    """
    split_val = cfg[split]
    split_paths = split_val if isinstance(split_val, list) else [split_val]
    pairs: list[tuple[Path, Path]] = []

    for sp in split_paths:
        img_dir = dataset_dir / sp
        if not img_dir.exists():
            continue
        lbl_dir = Path(str(img_dir).replace("images", "labels", 1))
        for img in sorted(img_dir.rglob("*")):
            if img.suffix.lower() not in IMG_EXTS:
                continue
            lbl = lbl_dir / img.with_suffix(".txt").name
            if lbl.exists():
                pairs.append((img, lbl))
    return pairs


# ---------------------------------------------------------------------------
# Remappage d'un fichier label YOLO segmentation
# ---------------------------------------------------------------------------

def remap_label(label_path: Path, old_to_new: dict[int, int]) -> list[str]:
    """
    Relit un fichier label YOLO segmentation (class_id x1 y1 …)
    et retourne les lignes avec new_id.
    Les classes absentes de old_to_new (droppées) sont ignorées.
    """
    out: list[str] = []
    for line in label_path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line:
            continue
        tokens = line.split()
        new_id = old_to_new.get(int(tokens[0]))
        if new_id is None:
            continue
        out.append(f"{new_id} " + " ".join(tokens[1:]))
    return out


# ---------------------------------------------------------------------------
# Rapport de fusion
# ---------------------------------------------------------------------------

def print_merge_report(
    src_names: dict[int, str],
    new_names: dict[int, str],
) -> None:
    name_to_new: dict[str, int] = {v: k for k, v in new_names.items()}

    # Groupe les noms sources par nom canonique
    groups: dict[str, list[str]] = {}
    for name in src_names.values():
        norm = _normalize(name)
        if norm in DROP:
            groups.setdefault("(supprimé)", []).append(name)
        else:
            canonical = MERGE.get(norm, norm)
            groups.setdefault(canonical, []).append(name)

    print(f"\n{len(src_names)} classes source → {len(new_names)} classes v2\n")
    for canonical, sources in sorted(groups.items()):
        if canonical == "(supprimé)":
            print(f"  {'DROP':>4}  ← {', '.join(sources)}")
        elif len(sources) > 1 or _normalize(sources[0]) != canonical:
            nid = name_to_new[canonical]
            print(f"  [{nid:>2d}] {canonical:<25} ← {', '.join(sources)}")
        else:
            nid = name_to_new[canonical]
            print(f"  [{nid:>2d}] {canonical}")


# ---------------------------------------------------------------------------
# Fonction principale
# ---------------------------------------------------------------------------

def run(src_dir: Path, out_dir: Path, dry_run: bool) -> None:
    print("=" * 60)
    print("REMAP carparts-seg → carparts-seg-v2")
    print("=" * 60)

    if not src_dir.exists():
        print(f"\n[ERREUR] Dossier source introuvable : {src_dir}")
        print("Téléchargez d'abord le dataset carparts-seg dans ce dossier.")
        return

    yaml_path, cfg = load_source(src_dir)
    src_names = parse_names(cfg)
    old_to_new, new_names = build_remap(src_names)

    print(f"\nSource : {src_dir}")
    print(f"Sortie : {out_dir}")
    print_merge_report(src_names, new_names)

    splits = discover_splits(src_dir, cfg)
    total = sum(len(iter_pairs(src_dir, cfg, s)) for s in splits)
    print(f"{total} paires image/label dans {splits}")

    if dry_run:
        print("\n[DRY-RUN] Rien n'a été écrit.")
        return

    # Création du dataset v2
    out_dir.mkdir(parents=True, exist_ok=True)

    split_counts: dict[str, int] = {}
    for split in splits:
        split_val = cfg[split]
        split_paths = split_val if isinstance(split_val, list) else [split_val]

        for sp in split_paths:
            img_src = src_dir / sp
            if not img_src.exists():
                continue
            lbl_src = Path(str(img_src).replace("images", "labels", 1))
            img_dst = out_dir / sp
            lbl_dst = Path(str(img_dst).replace("images", "labels", 1))
            img_dst.mkdir(parents=True, exist_ok=True)
            lbl_dst.mkdir(parents=True, exist_ok=True)

            count = 0
            for img in sorted(img_src.rglob("*")):
                if img.suffix.lower() not in IMG_EXTS:
                    continue
                lbl = lbl_src / img.with_suffix(".txt").name
                if not lbl.exists():
                    continue
                shutil.copy2(img, img_dst / img.name)
                remapped = remap_label(lbl, old_to_new)
                (lbl_dst / lbl.name).write_text(
                    "\n".join(remapped), encoding="utf-8"
                )
                count += 1
            split_counts[split] = split_counts.get(split, 0) + count

    for split, count in split_counts.items():
        print(f"  {split:5s} : {count} images copiées")

    # data.yaml v2
    nc = len(new_names)
    names_list = [new_names[i] for i in range(nc)]
    data_yaml: dict = {
        "path": str(out_dir.resolve()),
        "train": "images/train",
        "val":   "images/val",
        "nc":    nc,
        "names": names_list,
    }
    if "test" in splits:
        data_yaml["test"] = "images/test"

    out_yaml = out_dir / "data.yaml"
    with open(out_yaml, "w", encoding="utf-8") as f:
        yaml.dump(data_yaml, f, allow_unicode=True, sort_keys=False)

    print(f"\n✓ Dataset v2 créé : {out_dir}")
    print(f"  {nc} classes : {', '.join(names_list)}")
    print(f"  YAML         : {out_yaml}")


# ---------------------------------------------------------------------------
# CLI
# ---------------------------------------------------------------------------

def main() -> None:
    repo_root = Path(__file__).parent.parent
    parser = argparse.ArgumentParser(
        description="Fusionne les classes gauche/droite de carparts-seg vers v2"
    )
    parser.add_argument(
        "--src", type=Path,
        default=repo_root / "datasets" / "carparts-seg",
        help="Dossier source (défaut : datasets/carparts-seg)",
    )
    parser.add_argument(
        "--out", type=Path,
        default=repo_root / "datasets" / "carparts-seg-v2",
        help="Dossier de sortie (défaut : datasets/carparts-seg-v2)",
    )
    parser.add_argument(
        "--dry-run", action="store_true",
        help="Affiche les fusions sans rien écrire",
    )
    args = parser.parse_args()
    run(args.src, args.out, args.dry_run)


if __name__ == "__main__":
    main()
