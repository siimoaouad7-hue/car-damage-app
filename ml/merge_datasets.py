"""
merge_datasets.py — Fusion de datasets YOLO vers la taxonomie unifiée.

Usage
-----
# 1. Voir quels mappages seraient appliqués (dry-run, ne copie rien) :
py -3.12 ml/merge_datasets.py --dry-run \\
    datasets/carparts-seg \\
    datasets/car-parts-detection-2

# 2. Fusion réelle :
py -3.12 ml/merge_datasets.py \\
    datasets/carparts-seg \\
    datasets/car-parts-detection-2 \\
    datasets/car-damage-f7gsv \\
    --output datasets/merged \\
    --val 0.1 --test 0.1

# 3. Avec mappages manuels pour classes ambiguës :
py -3.12 ml/merge_datasets.py \\
    datasets/car-parts-detection-2 \\
    --override ml/overrides/car-parts-detection-2.yaml \\
    --output datasets/merged

Format d'un fichier override (YAML) :
    fender: 12          # mappe "fender" → front_left_fender (id 12)
    quarter_panel: 14   # mappe "quarter_panel" → rear_left_fender
    _drop: [object, background]   # classes à ignorer
"""

from __future__ import annotations

import argparse
import hashlib
import random
import re
import shutil
from pathlib import Path
from typing import Optional

import yaml


# ---------------------------------------------------------------------------
# Chargement de la taxonomie
# ---------------------------------------------------------------------------

TAXONOMY_PATH = Path(__file__).parent / "taxonomy.yaml"


def load_taxonomy() -> dict:
    with open(TAXONOMY_PATH, encoding="utf-8") as f:
        return yaml.safe_load(f)


def build_name_to_id(taxonomy: dict) -> dict[str, int]:
    """
    Construit {nom_normalisé: id} en incluant le nom principal + tous les aliases.
    La normalisation met en minuscules et remplace espaces/tirets par des underscores.
    """
    mapping: dict[str, int] = {}
    for section in ("parts", "damages"):
        for entry in taxonomy[section]:
            tid = entry["id"]
            names = [entry["en"]] + entry.get("aliases", [])
            for name in names:
                key = _normalize(name)
                mapping[key] = tid
    return mapping


def _normalize(name: str) -> str:
    return re.sub(r"[\s\-]+", "_", name.strip().lower())


# ---------------------------------------------------------------------------
# Lecture d'un dataset source
# ---------------------------------------------------------------------------

def find_data_yaml(dataset_dir: Path) -> Path:
    """Cherche data.yaml ou <nom>.yaml à la racine du dataset."""
    for candidate in dataset_dir.glob("*.yaml"):
        content = candidate.read_text(encoding="utf-8")
        if "names" in content:
            return candidate
    raise FileNotFoundError(f"Pas de data.yaml trouvé dans {dataset_dir}")


def load_source_classes(data_yaml_path: Path) -> dict[int, str]:
    """Retourne {class_id: class_name} du dataset source."""
    with open(data_yaml_path, encoding="utf-8") as f:
        data = yaml.safe_load(f)
    names = data.get("names", {})
    if isinstance(names, list):
        return {i: n for i, n in enumerate(names)}
    return {int(k): str(v) for k, v in names.items()}


def build_class_map(
    source_classes: dict[int, str],
    name_to_id: dict[str, int],
    override: dict[str, int],
    drop: set[str],
) -> dict[int, Optional[int]]:
    """
    Retourne {source_class_id: taxonomy_id | None}.
    None = classe à ignorer (non mappée ou dans _drop).
    """
    result: dict[int, Optional[int]] = {}
    for src_id, src_name in source_classes.items():
        norm = _normalize(src_name)
        if norm in drop or src_name.lower() in drop:
            result[src_id] = None
            continue
        if norm in override:
            result[src_id] = override[norm]
        elif src_name in override:
            result[src_id] = override[src_name]
        elif norm in name_to_id:
            result[src_id] = name_to_id[norm]
        else:
            result[src_id] = None  # non mappée → ignorée avec avertissement
    return result


# ---------------------------------------------------------------------------
# Conversion des labels YOLO segmentation
# ---------------------------------------------------------------------------

def remap_label_file(
    src_label: Path,
    class_map: dict[int, Optional[int]],
) -> list[str]:
    """
    Relit un fichier label YOLO segmentation (class_id x1 y1 x2 y2 …)
    et retourne les lignes avec les IDs remappés.
    Les lignes dont la classe est None (ignorée) sont supprimées.
    """
    out_lines = []
    for line in src_label.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line:
            continue
        parts = line.split()
        src_cls = int(parts[0])
        tgt_cls = class_map.get(src_cls)
        if tgt_cls is None:
            continue
        out_lines.append(f"{tgt_cls} " + " ".join(parts[1:]))
    return out_lines


# ---------------------------------------------------------------------------
# Découverte des paires image/label d'un dataset
# ---------------------------------------------------------------------------

def discover_pairs(dataset_dir: Path, data_yaml_path: Path) -> list[tuple[Path, Path]]:
    """
    Retourne [(image_path, label_path), …] pour train+val+test.
    Cherche dans images/ et labels/ en suivant la structure YOLO standard.
    """
    with open(data_yaml_path, encoding="utf-8") as f:
        cfg = yaml.safe_load(f)

    root = dataset_dir
    # Certains YAML ont un champ 'path' absolu ; on le ignore pour rester portable.
    splits = []
    for key in ("train", "val", "test"):
        val = cfg.get(key)
        if val:
            splits.append(val if isinstance(val, list) else [val])

    pairs = []
    img_exts = {".jpg", ".jpeg", ".png", ".bmp", ".webp"}

    for split_list in splits:
        for split_path in split_list:
            # split_path est relatif au dataset_dir (ex: "images/train")
            img_dir = root / split_path
            if not img_dir.exists():
                continue
            lbl_dir = Path(str(img_dir).replace("images", "labels", 1))
            for img in sorted(img_dir.rglob("*")):
                if img.suffix.lower() not in img_exts:
                    continue
                lbl = lbl_dir / img.with_suffix(".txt").name
                if lbl.exists():
                    pairs.append((img, lbl))
    return pairs


# ---------------------------------------------------------------------------
# Fusion principale
# ---------------------------------------------------------------------------

def merge(
    dataset_dirs: list[Path],
    output_dir: Path,
    overrides: dict[str, dict],  # {dataset_name: {src_class: tgt_id}}
    val_ratio: float,
    test_ratio: float,
    dry_run: bool,
    seed: int,
) -> None:
    taxonomy = load_taxonomy()
    name_to_id = build_name_to_id(taxonomy)
    taxonomy_names = taxonomy["names"]
    nc = len(taxonomy_names)

    all_pairs: list[tuple[Path, Path, dict[int, Optional[int]]]] = []
    unmapped_report: list[str] = []

    for ds_dir in dataset_dirs:
        ds_name = ds_dir.name
        try:
            yaml_path = find_data_yaml(ds_dir)
        except FileNotFoundError as e:
            print(f"  [SKIP] {ds_name} : {e}")
            continue

        source_classes = load_source_classes(yaml_path)
        ov = overrides.get(ds_name, {})
        drop_set = {_normalize(n) for n in ov.pop("_drop", [])}
        ov_norm = {_normalize(k): v for k, v in ov.items()}

        class_map = build_class_map(source_classes, name_to_id, ov_norm, drop_set)

        # Rapport de mappage
        print(f"\n  Dataset : {ds_name}")
        for src_id, src_name in source_classes.items():
            tgt = class_map.get(src_id)
            if tgt is None:
                status = "✗ IGNORÉE"
                unmapped_report.append(f"{ds_name} | {src_name} → (non mappée)")
            else:
                tgt_name = taxonomy_names[tgt]
                status = f"→ [{tgt:02d}] {tgt_name}"
            print(f"    [{src_id:02d}] {src_name:30s}  {status}")

        pairs = discover_pairs(ds_dir, yaml_path)
        print(f"  → {len(pairs)} paires image/label trouvées")
        all_pairs.extend((img, lbl, class_map) for img, lbl in pairs)

    if dry_run:
        print("\n[DRY-RUN] Rien n'a été écrit.")
        if unmapped_report:
            print("\nClasses non mappées (à corriger avec --override) :")
            for line in unmapped_report:
                print(" ", line)
        return

    # Mélange et split
    random.seed(seed)
    random.shuffle(all_pairs)
    n = len(all_pairs)
    n_test = int(n * test_ratio)
    n_val = int(n * val_ratio)
    splits_data = {
        "test": all_pairs[:n_test],
        "val": all_pairs[n_test:n_test + n_val],
        "train": all_pairs[n_test + n_val:],
    }

    output_dir.mkdir(parents=True, exist_ok=True)

    for split, pairs_map in splits_data.items():
        img_out = output_dir / "images" / split
        lbl_out = output_dir / "labels" / split
        img_out.mkdir(parents=True, exist_ok=True)
        lbl_out.mkdir(parents=True, exist_ok=True)

        for img_path, lbl_path, class_map in pairs_map:
            # Nom unique basé sur le hash du chemin source → évite les collisions
            uid = hashlib.md5(str(img_path).encode()).hexdigest()[:8]
            stem = f"{img_path.stem}_{uid}"

            shutil.copy2(img_path, img_out / f"{stem}{img_path.suffix}")
            remapped = remap_label_file(lbl_path, class_map)
            (lbl_out / f"{stem}.txt").write_text("\n".join(remapped), encoding="utf-8")

    # data.yaml de sortie
    data_yaml = {
        "path": str(output_dir.resolve()),
        "train": "images/train",
        "val": "images/val",
        "test": "images/test",
        "nc": nc,
        "names": taxonomy_names,
    }
    out_yaml = output_dir / "data.yaml"
    with open(out_yaml, "w", encoding="utf-8") as f:
        yaml.dump(data_yaml, f, allow_unicode=True, sort_keys=False)

    print(f"\n✓ Fusion terminée.")
    print(f"  train : {len(splits_data['train'])} images")
    print(f"  val   : {len(splits_data['val'])} images")
    print(f"  test  : {len(splits_data['test'])} images")
    print(f"  YAML  : {out_yaml}")

    if unmapped_report:
        report_path = output_dir / "unmapped_classes.txt"
        report_path.write_text("\n".join(unmapped_report), encoding="utf-8")
        print(f"\n⚠ Classes non mappées ({len(unmapped_report)}) → {report_path}")


# ---------------------------------------------------------------------------
# CLI
# ---------------------------------------------------------------------------

def main() -> None:
    parser = argparse.ArgumentParser(
        description="Fusionne des datasets YOLO vers ml/taxonomy.yaml"
    )
    parser.add_argument(
        "datasets",
        nargs="+",
        type=Path,
        help="Chemins vers les dossiers de datasets YOLO",
    )
    parser.add_argument(
        "--output", "-o",
        type=Path,
        default=Path("datasets/merged"),
        help="Dossier de sortie (défaut: datasets/merged)",
    )
    parser.add_argument(
        "--override",
        type=Path,
        default=None,
        help=(
            "Fichier YAML de mappages manuels. "
            "Format: {dataset_name: {src_class_name: taxonomy_id}}"
        ),
    )
    parser.add_argument("--val", type=float, default=0.1, help="Ratio val (défaut: 0.1)")
    parser.add_argument("--test", type=float, default=0.1, help="Ratio test (défaut: 0.1)")
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Affiche les mappages sans rien écrire",
    )
    parser.add_argument("--seed", type=int, default=42)
    args = parser.parse_args()

    overrides: dict[str, dict] = {}
    if args.override and args.override.exists():
        with open(args.override, encoding="utf-8") as f:
            overrides = yaml.safe_load(f) or {}

    print("=" * 60)
    print("MERGE DATASETS → taxonomy.yaml")
    print("=" * 60)
    merge(
        dataset_dirs=args.datasets,
        output_dir=args.output,
        overrides=overrides,
        val_ratio=args.val,
        test_ratio=args.test,
        dry_run=args.dry_run,
        seed=args.seed,
    )


if __name__ == "__main__":
    main()
