"""
prepare_damage_data.py — Prépare les 4 bases de dégâts pour l'entraînement YOLO-seg.

Étapes :
  1. lire chaque base (Supervisely pour HITL, COCO pour les bases Roboflow/Kaggle) ;
  2. traduire les classes vers nos 6 types (ml/damage_classes.yaml) ;
  3. regrouper les doublons (même photo d'origine Roboflow ou empreinte pHash proche,
     image retournée comprise) pour qu'un groupe reste entier dans un seul ensemble ;
  4. découper 70/15/15 par groupe, stratifié par type (les plus rares d'abord) ;
  5. écrire le dossier YOLO-seg (images/, labels/, data.yaml).

Usage (depuis la racine du dépôt) :
  ml/.venv/Scripts/python.exe ml/prepare_damage_data.py
      -> découpage final dans ml/datasets/degats/unifie/, avec les photos intactes Open Images
         gardées (statut « gardée » de docs/data/open_images_intactes.csv, voir open_images_intact.py)
"""

from __future__ import annotations

import argparse
import csv
import json
import os
import random
import shutil
from collections import Counter, defaultdict
from dataclasses import dataclass, field, replace
from pathlib import Path

import imagehash
import numpy as np
import yaml
from PIL import Image, ImageDraw, ImageFont, ImageOps

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "ml" / "datasets" / "degats"
IMAGE_EXT = {".jpg", ".jpeg", ".png", ".webp"}
# Distance de Hamming max entre deux pHash 64 bits pour dire « même photo ».
# 8/64 : tolère redimensionnement, compression, léger recadrage ; reste loin du hasard (~32).
MAX_DISTANCE = 8


@dataclass
class Obj:
    label: str
    polygon: list[float]  # x1, y1, x2, y2, ... normalisés entre 0 et 1


@dataclass
class Sample:
    base: str
    path: Path
    objects: list[Obj]
    origin: str = ""          # nom de la photo d'origine (avant augmentation Roboflow)
    source_split: str = ""    # train / valid / test dans la base d'origine
    types: set[str] = field(default_factory=set)


def box_to_polygon(x: float, y: float, w: float, h: float, width: int, height: int) -> list[float]:
    """Cadre COCO (pixels) -> rectangle polygone normalisé, sens horaire."""
    x1, y1, x2, y2 = x / width, y / height, (x + w) / width, (y + h) / height
    return [x1, y1, x2, y1, x2, y2, x1, y2]


def roboflow_origin(file_name: str) -> str:
    """'461_jpeg.rf.f392c3.jpg' -> '461_jpeg' (toutes les copies augmentées partagent ce nom)."""
    return file_name.split(".rf.")[0]


# --- Lecteurs ---------------------------------------------------------------

class SuperviselyReader:
    """HITL. Sur Kaggle les dossiers sont inversés : les dégâts sont dans « Car parts dataset »."""

    def __init__(self, base: str, folder: Path):
        self.base, self.folder = base, folder

    def read(self) -> list[Sample]:
        samples = []
        for ann in sorted(self.folder.rglob("ann/*.json")):
            d = json.loads(ann.read_text(encoding="utf-8"))
            w, h = d["size"]["width"], d["size"]["height"]
            objs = [Obj(o["classTitle"], [v for x, y in o["points"]["exterior"] for v in (x / w, y / h)])
                    for o in d["objects"] if o["geometryType"] == "polygon"]
            img = ann.parent.parent / "img" / ann.name.removesuffix(".json")
            samples.append(Sample(self.base, img, objs, origin=img.name))
        return samples


class CocoReader:
    """Bases Roboflow / Kaggle au format COCO. Sans masque, le cadre devient un rectangle."""

    def __init__(self, base: str, folder: Path):
        self.base, self.folder = base, folder

    def read(self) -> list[Sample]:
        samples = []
        for f in sorted(self.folder.rglob("_annotations.coco.json")):
            d = json.loads(f.read_text(encoding="utf-8"))
            cats = {c["id"]: c["name"] for c in d["categories"]}
            by_img = defaultdict(list)
            for a in d["annotations"]:
                by_img[a["image_id"]].append(a)
            for im in d["images"]:
                w, h = im["width"], im["height"]
                objs = []
                for a in by_img[im["id"]]:
                    seg = a.get("segmentation") or []
                    if seg and len(seg[0]) >= 6:
                        poly = [v / (w if i % 2 == 0 else h) for i, v in enumerate(seg[0])]
                    else:
                        poly = box_to_polygon(*a["bbox"], w, h)
                    objs.append(Obj(cats[a["category_id"]], poly))
                samples.append(Sample(self.base, f.parent / im["file_name"], objs,
                                      origin=roboflow_origin(im["file_name"]), source_split=f.parent.name))
        return samples


# --- Traduction des classes -------------------------------------------------

class ClassTranslator:
    def __init__(self, mapping: dict[str, dict[str, str]]):
        self.mapping = mapping

    def translate(self, s: Sample) -> Sample | None:
        """Garde seulement nos 6 types ; None si la photo n'a plus aucun dégât."""
        table = self.mapping.get(s.base, {})
        objs = [Obj(table[o.label], o.polygon) for o in s.objects if o.label in table]
        if not objs:
            return None
        return replace(s, objects=objs, types={o.label for o in objs})


# --- Empreintes et doublons ---------------------------------------------------

def _phash_pair(path: str) -> tuple[int, int]:
    with Image.open(path) as im:
        im = im.convert("L")
        return int(str(imagehash.phash(im)), 16), int(str(imagehash.phash(ImageOps.mirror(im))), 16)


class ImageHasher:
    """pHash de l'image et de sa version retournée. Cache JSON pour ne pas tout relire à chaque lancement."""

    def __init__(self, cache_file: Path | None = None):
        self.cache_file = cache_file
        self.cache = json.loads(cache_file.read_text()) if cache_file and cache_file.exists() else {}

    def hashes(self, paths: list[Path]) -> np.ndarray:
        """Tableau (n, 2) uint64 : [pHash, pHash retourné]."""
        todo = [str(p) for p in paths if str(p) not in self.cache]
        if todo:
            for p in todo:
                self.cache[p] = list(_phash_pair(p))
            if self.cache_file:
                self.cache_file.write_text(json.dumps(self.cache))
        return np.array([self.cache[str(p)] for p in paths], dtype=np.uint64).reshape(-1, 2)


def near_pairs(a: np.ndarray, b: np.ndarray, max_distance: int = MAX_DISTANCE):
    """Couples (i, j) où a[i] est proche de b[j] ou de b[j] retourné. a, b : sorties de ImageHasher."""
    for start in range(0, len(a), 512):
        chunk = a[start:start + 512, 0][:, None]
        d = np.minimum(np.bitwise_count(chunk ^ b[None, :, 0]), np.bitwise_count(chunk ^ b[None, :, 1]))
        for i, j in zip(*np.nonzero(d <= max_distance)):
            yield start + int(i), int(j)


class DuplicateGrouper:
    """Union de tous les liens « même origine Roboflow » et « empreinte proche » en groupes."""

    def __init__(self, hasher: ImageHasher, max_distance: int = MAX_DISTANCE):
        self.hasher, self.max_distance = hasher, max_distance

    def group(self, samples: list[Sample]) -> list[list[Sample]]:
        parent = list(range(len(samples)))

        def find(i):
            while parent[i] != i:
                parent[i] = parent[parent[i]]
                i = parent[i]
            return i

        first = {}
        for i, s in enumerate(samples):
            key = (s.base, s.origin)
            if key in first:
                parent[find(i)] = find(first[key])
            first.setdefault(key, i)
        h = self.hasher.hashes([s.path for s in samples])
        for i, j in near_pairs(h, h, self.max_distance):
            if i != j:  # pHash(A) vs pHash(B retourné) n'est pas symétrique : garder les deux sens
                parent[find(j)] = find(i)
        groups = defaultdict(list)
        for i, s in enumerate(samples):
            groups[find(i)].append(s)
        return list(groups.values())


def exclude_near(paths: list[Path], refs: list[Path], hasher: ImageHasher,
                 max_distance: int = MAX_DISTANCE) -> tuple[list[Path], list[Path]]:
    """Sépare les photos proches d'une image de référence (exclues) des autres (gardées)."""
    if not refs or not paths:
        return list(paths), []
    bad = {i for i, _ in near_pairs(hasher.hashes(paths), hasher.hashes(refs), max_distance)}
    return [p for i, p in enumerate(paths) if i not in bad], [p for i, p in enumerate(paths) if i in bad]


# --- Découpage ---------------------------------------------------------------

class GroupSplitter:
    """70/15/15 par groupe, type par type (les plus rares d'abord), graine fixe."""

    def __init__(self, ratios=(0.70, 0.15, 0.15), seed: int = 42):
        self.ratios, self.seed = ratios, seed

    def split(self, groups: list[list[Sample]]) -> dict[str, list[list[Sample]]]:
        def types_of(g):
            return set().union(*(s.types for s in g)) or {"intact"}

        rarity = Counter(t for g in groups for t in types_of(g))
        by_type = defaultdict(list)
        for g in groups:  # chaque groupe compte pour son type le plus rare
            by_type[min(types_of(g), key=lambda t: (rarity[t], t))].append(g)
        rng = random.Random(self.seed)
        out = {"train": [], "val": [], "test": []}
        for t in sorted(by_type, key=lambda t: (rarity[t], t)):
            gs = sorted(by_type[t], key=lambda g: str(g[0].path))
            rng.shuffle(gs)
            n_val, n_test = round(len(gs) * self.ratios[1]), round(len(gs) * self.ratios[2])
            out["val"] += gs[:n_val]
            out["test"] += gs[n_val:n_val + n_test]
            out["train"] += gs[n_val + n_test:]
        return out


def representative(group: list[Sample]) -> Sample:
    """Pour val/test : une seule photo par groupe, de préférence non augmentée (hors train d'origine)."""
    return min(group, key=lambda s: (s.source_split == "train", str(s.path)))


# --- Écriture YOLO-seg ---------------------------------------------------------

class YoloSegWriter:
    def __init__(self, out_dir: Path, types: list[str], weak: dict | None = None):
        self.out_dir, self.ids = out_dir, {t: i for i, t in enumerate(types)}
        self.types, self.weak = types, weak or {}

    def write(self, splits: dict[str, list[list[Sample]]]) -> Counter:
        if self.out_dir.exists():
            shutil.rmtree(self.out_dir)
        counts = Counter()
        for split, groups in splits.items():
            (self.out_dir / "images" / split).mkdir(parents=True)
            (self.out_dir / "labels" / split).mkdir(parents=True)
            for g in groups:
                for s in (g if split == "train" else [representative(g)]):
                    name = f"{s.base}__{s.path.stem}".replace(" ", "_")
                    shutil.copy2(s.path, self.out_dir / "images" / split / f"{name}{s.path.suffix}")
                    lines = [f"{self.ids[o.label]} " + " ".join(f"{v:.6f}" for v in o.polygon) for o in s.objects]
                    (self.out_dir / "labels" / split / f"{name}.txt").write_text("\n".join(lines), encoding="utf-8")
                    counts[split] += 1
        (self.out_dir / "data.yaml").write_text(yaml.safe_dump(
            {"path": str(self.out_dir), "train": "images/train", "val": "images/val", "test": "images/test",
             "names": dict(enumerate(self.types)), "weak": self.weak}, allow_unicode=True), encoding="utf-8")
        return counts


def split_report(splits: dict[str, list[list[Sample]]], types: list[str]) -> dict:
    """Photos et annotations par type et par ensemble (val/test : une photo par groupe, comme à l'écriture)."""
    rep = {k: {"photos": Counter(), "annotations": Counter(), "copies_retirees": 0} for k in splits}
    for split, groups in splits.items():
        for g in groups:
            kept = g if split == "train" else [representative(g)]
            rep[split]["copies_retirees"] += len(g) - len(kept)
            for s in kept:
                for t in (s.types or {"intactes"}):
                    rep[split]["photos"][t] += 1
                rep[split]["annotations"].update(o.label for o in s.objects)
                rep[split]["photos"]["total"] += 1
    return {k: {"photos": {t: v["photos"][t] for t in types + ["intactes", "total"]},
                "annotations": {t: v["annotations"][t] for t in types},
                "copies_retirees": v["copies_retirees"]} for k, v in rep.items()}


def check_written(out_dir: Path, n_classes: int) -> list[str]:
    """Chaque image a son fichier d'étiquette (vide = intacte) et aucun numéro de classe hors 0..n-1."""
    errors = []
    for img in (out_dir / "images").rglob("*.*"):
        label = out_dir / "labels" / img.parent.name / f"{img.stem}.txt"
        if not label.exists():
            errors.append(f"étiquette manquante : {img.name}")
            continue
        for line in filter(None, label.read_text(encoding="utf-8").splitlines()):
            if not 0 <= int(line.split()[0]) < n_classes:
                errors.append(f"classe inconnue dans {label.name}")
    return errors


# --- Planches contact ----------------------------------------------------------

def contact_sheets(paths: list[Path], out_dir: Path, per_sheet=50, cols=10, thumb=200) -> list[Path]:
    """Planches numérotées (1, 2, ...) : grosse étiquette noire et texte jaune en haut à gauche."""
    out_dir.mkdir(parents=True, exist_ok=True)
    try:
        font = ImageFont.truetype("arialbd.ttf", 40)
    except OSError:
        font = ImageFont.load_default(size=40)
    sheets = []
    for k in range(0, len(paths), per_sheet):
        batch = paths[k:k + per_sheet]
        rows = (len(batch) + cols - 1) // cols
        sheet = Image.new("RGB", (cols * thumb, rows * thumb), "white")
        draw = ImageDraw.Draw(sheet)
        for n, p in enumerate(batch):
            x, y = (n % cols) * thumb, (n // cols) * thumb
            with Image.open(p) as im:
                im = ImageOps.contain(im.convert("RGB"), (thumb - 4, thumb - 4))
            sheet.paste(im, (x + (thumb - im.width) // 2, y + (thumb - im.height) // 2))
            label = str(k + n + 1)
            l, t, r, b = draw.textbbox((x + 4, y + 2), label, font=font)
            draw.rectangle((l - 4, t - 4, r + 4, b + 4), fill="black")
            draw.text((x + 4, y + 2), label, fill="yellow", font=font)
        sheets.append(out_dir / f"planche_{k // per_sheet + 1:02d}.jpg")
        sheet.save(sheets[-1], quality=90)
    return sheets


# --- Assemblage ---------------------------------------------------------------

APP_DIRS = ["mobile/assets", "mobile/test", "backend/tests", "backend/uploads", "design"]
SKIP_DIRS = {".venv", "datasets", ".git", "node_modules", "build", ".dart_tool", "models"}


def app_test_photos(root: Path = ROOT) -> list[Path]:
    """Photos qui servent à tester l'app (dossiers connus + tout fichier voiture-bleue*)."""
    found = {p for d in APP_DIRS for p in (root / d).rglob("*") if p.suffix.lower() in IMAGE_EXT}
    for cur, dirs, files in os.walk(root):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        found |= {Path(cur) / f for f in files if f.lower().startswith("voiture-bleue")
                  and Path(f).suffix.lower() in IMAGE_EXT}
    return sorted(found)


def load_damage_samples(config: dict) -> tuple[list[Sample], Counter]:
    readers = [SuperviselyReader("hitl", DATA / "hitl" / "Car parts dataset"),
               CocoReader("cardamageproject", DATA / "cardamageproject"),
               CocoReader("cracked_lamp", DATA / "cracked_lamp"),
               CocoReader("tire_flat", DATA / "tire_flat")]
    translator = ClassTranslator(config["mapping"])
    kept, dropped = [], Counter()
    for r in readers:
        for s in r.read():
            if not s.path.exists():  # annotée mais absente de l'archive (cas de cracked_lamp)
                dropped[f"{s.base} (image absente)"] += 1
                continue
            t = translator.translate(s)
            if t:
                kept.append(t)
            else:
                dropped[s.base] += 1
    return kept, dropped


def prepare(hasher: ImageHasher, config: dict) -> dict:
    """Photos de dégâts traduites, sans les photos de test de l'app, puis groupées."""
    samples, dropped = load_damage_samples(config)
    app = app_test_photos()
    samples_ok, app_hits = exclude_near([s.path for s in samples], app, hasher)
    ok = set(samples_ok)
    samples = [s for s in samples if s.path in ok]
    return dict(samples=samples, dropped=dropped, app=app, app_hits=app_hits,
                groups=DuplicateGrouper(hasher).group(samples))


def kept_intact_paths() -> list[Path]:
    """Photos intactes Open Images validées (statut « gardée » dans le CSV des auteurs)."""
    with open(ROOT / "docs" / "data" / "open_images_intactes.csv", encoding="utf-8") as f:
        ids = [r["image_id"] for r in csv.DictReader(f) if r["statut"] == "gardée"]
    return [DATA / "open_images_intactes" / f"{i}.jpg" for i in ids]


def main():
    config = yaml.safe_load((ROOT / "ml" / "damage_classes.yaml").read_text(encoding="utf-8"))
    hasher = ImageHasher(DATA / ".phash_cache.json")
    r = prepare(hasher, config)
    groups = r["groups"]
    multi = [g for g in groups if len(g) > 1]
    print(f"Photos de dégâts gardées par base : {dict(Counter(s.base for s in r['samples']))}")
    print(f"Écartées (aucun de nos 6 types) : {dict(r['dropped'])}")
    print(f"Photos de test de l'app trouvées : {len(r['app'])} ; photos de dégâts exclues car proches : "
          f"{[str(p) for p in r['app_hits']]}")
    print(f"Groupes : {len(groups)} ; avec doublons : {len(multi)} ; "
          f"mêlant plusieurs bases : {sum(len({s.base for s in g}) > 1 for g in multi)}")
    for t, why in config.get("weak", {}).items():
        print(f"ATTENTION type {t} : {why}")

    intact = kept_intact_paths()
    intact_groups = DuplicateGrouper(hasher).group(
        [Sample("open_images", p, [], origin=p.stem) for p in intact])
    splits = GroupSplitter().split(groups + intact_groups)
    out = DATA / "unifie"
    YoloSegWriter(out, config["types"], config.get("weak")).write(splits)
    report = split_report(splits, config["types"])

    # vérifications automatiques
    written = {k: [s.path for g in gs for s in (g if k == "train" else [representative(g)])]
               for k, gs in splits.items()}
    h = {k: hasher.hashes(v) for k, v in written.items()}
    checks = {
        "groupes dans deux ensembles": sum(
            sum(1 for _ in near_pairs(h[a], h[b])) for a, b in [("train", "val"), ("train", "test"),
                                                                   ("val", "test")]),
        "photos de test de l'app": sum(len(exclude_near(v, r["app"], hasher)[1]) for v in written.values()),
        "erreurs d'étiquettes": check_written(out, len(config["types"])),
    }
    report["verifications"] = checks
    (out / "rapport.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(report, ensure_ascii=False, indent=2))

    # colonne « ensemble » du CSV des auteurs Open Images
    split_of = {p.stem: k for k, v in written.items() for p in v if p.parent.name == "open_images_intactes"}
    credits = ROOT / "docs" / "data" / "open_images_intactes.csv"
    with open(credits, encoding="utf-8", newline="") as f:
        rows = list(csv.DictReader(f))
    for row in rows:
        row["ensemble"] = split_of.get(row["image_id"], "")
    with open(credits, "w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)


if __name__ == "__main__":
    main()
