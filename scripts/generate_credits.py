"""Génère mobile/lib/features/credits/domain/credits.dart depuis docs/data/.

Source unique : docs/data/open_images_intactes.csv (photos gardées) ; les bases
sont recopiées de docs/data/LICENCES.md. À relancer quand l'une d'elles change :
    python scripts/generate_credits.py
"""
import csv
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "mobile/lib/features/credits/domain/credits.dart"

# (nom, auteur, licence, lien) — voir docs/data/LICENCES.md
DATASETS = [
    ("Car Parts Segmentation (carparts-seg)", "Gianmarco Russo, Roboflow", "",  # licence non publiée : voir docs/juridique
     "https://docs.ultralytics.com/datasets/segment/carparts-seg/"),
    ("Car Parts and Car Damages", "Humans in the Loop", "CC0 1.0",
     "https://humansintheloop.org/resources/datasets/car-parts-and-car-damages-dataset/"),
    ("Car damage detection", "Cardamageproject, Roboflow Universe", "CC BY 4.0",
     "https://universe.roboflow.com/cardamageproject/car-damage-detection-b1021"),
    ("Cracked-Car-Lamp", "Siwarat Laoprom", "CC0", "https://www.kaggle.com/datasets/chogerlate/cracked-car-lamp"),
    ("tire-flat", "car parts straight photos, Roboflow Universe", "CC BY 4.0",
     "https://universe.roboflow.com/car-parts-straight-photos/tire-flat"),
    ("Open Images Dataset V7 (annotations)", "Google LLC", "CC BY 4.0",
     "https://storage.googleapis.com/openimages/web/index.html"),
]

FONTS = [
    ("Manrope", "Mikhail Sharanda", "SIL OFL 1.1", "https://fonts.google.com/specimen/Manrope"),
    ("IBM Plex Sans Arabic", "IBM", "SIL OFL 1.1", "https://fonts.google.com/specimen/IBM+Plex+Sans+Arabic"),
]


def dart(s: str) -> str:
    return "'" + s.replace("\\", "\\\\").replace("'", "\\'").replace("$", "\\$") + "'"


def entries(rows) -> str:
    return "\n".join(f"  ({', '.join(dart(x) for x in r)})," for r in rows)


photos = [
    (r["titre"] or "Sans titre", r["auteur"], "CC BY 2.0", r["page_flickr"])
    for r in csv.DictReader(open(ROOT / "docs/data/open_images_intactes.csv", encoding="utf-8"))
    if r["statut"] == "gardée"
]

OUT.parent.mkdir(parents=True, exist_ok=True)
OUT.write_text(f"""// Fichier généré par scripts/generate_credits.py : ne pas modifier à la main.

/// Une œuvre utilisée par MaScan : nom, auteur, licence, lien.
typedef Credit = (String name, String author, String licence, String url);

/// Bases d'images qui ont servi à entraîner les modèles.
const datasetCredits = <Credit>[
{entries(DATASETS)}
];

/// Photos de voitures intactes (Open Images, Flickr), citées une par une (CC BY).
const photoCredits = <Credit>[
{entries(photos)}
];

/// Polices de l'app.
const fontCredits = <Credit>[
{entries(FONTS)}
];
""", encoding="utf-8")
print(f"{len(photos)} photos, {len(DATASETS)} bases -> {OUT.relative_to(ROOT)}")
