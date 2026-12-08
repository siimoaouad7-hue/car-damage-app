"""
open_images_intact.py — Photos de voitures SANS dégât depuis Open Images V7 (classe « Car »).

Usage (depuis la racine du dépôt, après avoir mis les fichiers texte officiels dans
ml/datasets/degats/open_images_meta/) :
  ml/.venv/Scripts/python.exe ml/open_images_intact.py

Étapes : filtre (voiture entière, grande, licence CC BY 2.0 exacte) -> tirage ~450 -> téléchargement
-> sondage licence Flickr -> exclusion par empreinte -> planches numérotées + CSV des auteurs.
Le découpage 70/15/15 se fait plus tard avec prepare_damage_data.py, après tri des planches.
"""

from __future__ import annotations

import csv
import random
import re
import shutil
import sys
import time
import urllib.error
import urllib.request
from collections import defaultdict
from pathlib import Path

import prepare_damage_data as pdd

META = pdd.DATA / "open_images_meta"
IMAGES = pdd.DATA / "open_images_intactes"
SHEETS = pdd.DATA / "planche_open_images"
CREDITS = pdd.ROOT / "docs" / "data" / "open_images_intactes.csv"

CAR = "/m/0k4j"
CC_BY_2 = "https://creativecommons.org/licenses/by/2.0/"
FLICKR_CC_BY_2 = "4"  # identifiant de licence Flickr « Attribution » = CC BY 2.0
UA = {"User-Agent": "Mozilla/5.0"}


def eligible_ids(box_rows, min_area=0.25, max_cars=2) -> set[str]:
    """Images avec une voiture entière (ni coupée, ni cachée, ni groupe, ni dessin, ni vue de l'intérieur),
    qui couvre au moins 25 % de l'image, et au plus 2 voitures en tout."""
    cars, good = defaultdict(int), set()
    for r in box_rows:
        if r["LabelName"] != CAR:
            continue
        cars[r["ImageID"]] += 1
        flags = (r["IsTruncated"], r["IsOccluded"], r["IsGroupOf"], r["IsDepiction"], r["IsInside"])
        area = (float(r["XMax"]) - float(r["XMin"])) * (float(r["YMax"]) - float(r["YMin"]))
        if all(f == "0" for f in flags) and area >= min_area:
            good.add(r["ImageID"])
    return {i for i in good if cars[i] <= max_cars}


def licensed(meta_rows, ids: set[str]) -> list[dict]:
    """Licence EXACTEMENT CC BY 2.0, image non tournée (shortcut : les images tournées sont ignorées)."""
    return [r for r in meta_rows if r["ImageID"] in ids and r["License"] == CC_BY_2
            and r.get("Rotation", "") in ("", "0", "0.0")]


def download(row: dict, dest: Path) -> bool:
    """Original depuis le stockage officiel Open Images (CVDF), sinon la vignette 300K."""
    for url in (f"https://open-images-dataset.s3.amazonaws.com/{row['Subset']}/{row['ImageID']}.jpg",
                row["Thumbnail300KURL"]):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=60) as r:
                dest.write_bytes(r.read())
            return True
        except Exception:  # noqa: BLE001 — on essaie la source suivante
            continue
    return False


def licence_from_html(html: str) -> str:
    """OK / changée (code Flickr N) / inconnu, d'après le HTML d'une page photo Flickr."""
    m = re.search(r'"license":(\d+)', html)
    if not m:
        return "inconnu"
    return "OK" if m.group(1) == FLICKR_CC_BY_2 else f"changée (code Flickr {m.group(1)})"


def flickr_licence(page_url: str, tries=2) -> str:
    """Licence lue sur la page Flickr ; « page disparue » si 404/410, « non vérifiable » après 2 échecs réseau."""
    for _ in range(tries):
        try:
            with urllib.request.urlopen(urllib.request.Request(page_url, headers=UA), timeout=30) as r:
                return licence_from_html(r.read().decode("utf-8", "ignore"))
        except urllib.error.HTTPError as e:
            if e.code in (404, 410):
                return "page disparue"
        except Exception:  # noqa: BLE001 — erreur réseau : on réessaie une fois
            pass
        time.sleep(2)
    return "non vérifiable"


def read_csv(path: Path):
    with open(path, encoding="utf-8", newline="") as f:
        yield from csv.DictReader(f)


def main(n_sample=450, n_flickr=20, seed=42):
    stats = {}
    ids = set()
    for split in ("validation", "test"):
        ids |= eligible_ids(read_csv(META / f"{split}-annotations-bbox.csv"))
    stats["voiture entière et grande"] = len(ids)
    rows = []
    for split in ("validation", "test"):
        rows += licensed(read_csv(META / f"{split}-images-with-rotation.csv"), ids)
    stats["dont licence CC BY 2.0 exacte"] = len(rows)

    rows.sort(key=lambda r: r["ImageID"])
    rows = random.Random(seed).sample(rows, min(n_sample, len(rows)))
    IMAGES.mkdir(parents=True, exist_ok=True)
    ok = []
    for r in rows:
        dest = IMAGES / f"{r['ImageID']}.jpg"
        if dest.exists() or download(r, dest):
            r["path"] = dest
            ok.append(r)
    stats["téléchargées"] = len(ok)

    # exclusions par empreinte : doublons entre elles, avec les dégâts, avec les photos de test de l'app
    config = pdd.yaml.safe_load((pdd.ROOT / "ml" / "damage_classes.yaml").read_text(encoding="utf-8"))
    hasher = pdd.ImageHasher(pdd.DATA / ".phash_cache.json")
    damage, _ = pdd.load_damage_samples(config)
    groups = pdd.DuplicateGrouper(hasher).group([pdd.Sample("oi", r["path"], [], origin=r["ImageID"]) for r in ok])
    firsts = {min(g, key=lambda s: str(s.path)).path for g in groups}
    stats["exclues : doublons entre elles"] = len(ok) - len(firsts)
    paths = sorted(firsts)
    paths, near_damage = pdd.exclude_near(paths, [s.path for s in damage], hasher)
    paths, near_app = pdd.exclude_near(paths, pdd.app_test_photos(), hasher)
    stats["exclues : proches d'une photo de dégâts"] = len(near_damage)
    stats["exclues : proches d'une photo de test de l'app"] = len(near_app)
    by_path = {r["path"]: r for r in ok}
    final = [by_path[p] for p in paths]
    stats["candidates sur les planches"] = len(final)

    # sondage licence sur des pages Flickr tirées au hasard
    checked = random.Random(seed).sample(final, min(n_flickr, len(final)))
    for r in checked:
        r["verif_flickr"] = flickr_licence(r["OriginalLandingURL"])
    stats["sondage Flickr"] = {v: sum(r.get("verif_flickr") == v for r in checked)
                               for v in sorted({r["verif_flickr"] for r in checked})}

    if SHEETS.exists():
        shutil.rmtree(SHEETS)
    sheets = pdd.contact_sheets([r["path"] for r in final], SHEETS)
    stats["planches"] = len(sheets)
    with open(SHEETS / "candidates.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f, delimiter=";")
        w.writerow(["numero", "chemin"])
        w.writerows((i + 1, r["path"].relative_to(pdd.ROOT)) for i, r in enumerate(final))
    with open(CREDITS, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["numero", "image_id", "titre", "auteur", "lien_auteur", "page_flickr", "licence",
                    "verif_flickr", "ensemble"])
        w.writerows((i + 1, r["ImageID"], r["Title"], r["Author"], r["AuthorProfileURL"],
                     r["OriginalLandingURL"], r["License"], r.get("verif_flickr", "non vérifiée"), "")
                    for i, r in enumerate(final))
    for k, v in stats.items():
        print(f"{k} : {v}")


FINAL_SHEETS = pdd.DATA / "planche_open_images_finale"

# Examen des planches du 2026-12-08, validé par l'utilisateur : tout ce qui est listé est retiré.
REVIEW = {
    "dégât net": [149, 182, 251, 255, 411, 436],
    "doute": [58, 73, 117, 138, 175, 202, 207, 227, 273, 306, 346, 404, 425, 445],
    "hors sujet": [1, 2, 21, 22, 32, 34, 36, 37, 47, 57, 64, 74, 82, 93, 103, 105, 111, 127, 132, 136,
                   139, 150, 151, 152, 161, 163, 165, 170, 173, 180, 186, 187, 191, 196, 219, 224, 229,
                   241, 242, 243, 244, 247, 262, 267, 277, 279, 281, 298, 301, 305, 321, 328, 335, 340,
                   365, 368, 374, 383, 400, 412, 413, 416, 422, 428, 435, 437, 442, 448],
    # 2e passage, validé le même jour : voitures de collection (dessin d'avant ~1980), luxe récent gardé
    "collection": [5, 6, 13, 19, 20, 27, 33, 50, 56, 81, 85, 87, 89, 91, 94, 98, 100, 108, 110, 112, 113, 116,
                   118, 126, 129, 141, 143, 144, 153, 155, 167, 176, 185, 193, 200, 213, 217, 220, 225, 233,
                   234, 236, 237, 239, 240, 252, 258, 260, 266, 269, 272, 276, 278, 280, 290, 293, 295, 302,
                   303, 304, 309, 313, 314, 318, 319, 320, 323, 334, 339, 343, 345, 349, 353, 354, 362, 366,
                   367, 370, 371, 386, 387, 389, 391, 398, 401, 403, 409, 410, 414, 424, 429, 432, 434, 447],
}


def review_reason(numero: int) -> str:
    return next((k for k, nums in REVIEW.items() if numero in nums), "")


def finalize(pause=1.0):
    """Retire les photos signalées, vérifie la licence Flickr de TOUTES les autres, refait les planches."""
    rows = list(read_csv(CREDITS))
    excluded = IMAGES / "_exclues"
    excluded.mkdir(exist_ok=True)
    for r in rows:
        reason = r.get("raison") or review_reason(int(r["numero"]))
        if not reason and r["verif_flickr"] != "OK":  # déjà vérifiée OK : on ne redemande pas à Flickr
            r["verif_flickr"] = flickr_licence(r["page_flickr"])
            time.sleep(pause)  # une requête à la fois, sans presser Flickr
            if r["verif_flickr"] != "OK":
                reason = f"licence : {r['verif_flickr']}"
        r["raison"], r["statut"] = reason, "exclue" if reason else "gardée"
        src = IMAGES / f"{r['image_id']}.jpg"
        if reason and src.exists():
            shutil.move(src, excluded / src.name)  # déplacée, pas supprimée

    kept = [r for r in rows if r["statut"] == "gardée"]
    with open(CREDITS, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=["numero", "image_id", "titre", "auteur", "lien_auteur", "page_flickr",
                                          "licence", "verif_flickr", "statut", "raison", "ensemble"])
        w.writeheader()
        w.writerows({k: r.get(k, "") for k in w.fieldnames} for r in rows)

    if FINAL_SHEETS.exists():
        shutil.rmtree(FINAL_SHEETS)
    sheets = pdd.contact_sheets([IMAGES / f"{r['image_id']}.jpg" for r in kept], FINAL_SHEETS)
    with open(FINAL_SHEETS / "gardees.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f, delimiter=";")
        w.writerow(["numero_final", "numero_initial", "image_id"])
        w.writerows((i + 1, r["numero"], r["image_id"]) for i, r in enumerate(kept))

    counts = defaultdict(int)
    for r in rows:
        counts[r["raison"].split(" (")[0] or "gardée"] += 1
    for k, v in sorted(counts.items()):
        print(f"{k} : {v}")
    print(f"vérif Flickr : { {v: sum(r['verif_flickr'] == v for r in rows) for v in {r['verif_flickr'] for r in rows}} }")
    print(f"planches : {len(sheets)}")


if __name__ == "__main__":
    sys.exit(finalize() if sys.argv[1:] == ["finalize"] else main())
