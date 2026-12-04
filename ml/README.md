# ML — Module de détection des pièces de carrosserie

Ce dossier contient les scripts d'entraînement des modèles IA utilisés par le backend.

## Prérequis

- Python **3.12** (PyTorch ne supporte pas encore 3.14)
- GPU NVIDIA avec CUDA 12.x (testé sur RTX 4070)
- ~8 Go de RAM GPU disponibles

### 1. Installer PyTorch avec support CUDA

```bash
py -3.12 -m pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu124
```

> **Pourquoi cu124 ?** Le driver NVIDIA 621.x supporte CUDA 12.x.
> `cu124` est la version stable la plus récente disponible sur pytorch.org.

### 2. Installer Ultralytics (YOLOv8)

```bash
py -3.12 -m pip install ultralytics
```

### 3. Vérifier que le GPU est bien vu

```bash
py -3.12 -c "import torch; print(torch.cuda.get_device_name(0))"
```

Résultat attendu : `NVIDIA GeForce RTX 4070 Laptop GPU`

---

## Module 1 — Détection des pièces (`train_parts.py`)

Entraîne un modèle **YOLOv8s-seg** pour détecter et segmenter les pièces de carrosserie
(capot, pare-choc avant/arrière, aile gauche/droite, portières, etc.).

### Pourquoi YOLOv8s-seg ?

| Critère | Choix |
|---|---|
| Architecture | YOLOv8 "small" — bon compromis précision/vitesse pour 19 classes |
| Tête | Segmentation d'instance — délimite précisément chaque pièce |
| Pré-entraîné | COCO → fine-tuning rapide sur carparts-seg |

### Pourquoi carparts-seg ?

Dataset officiel Ultralytics, ~6 000 images annotées, 19 classes de pièces automobiles,
téléchargement automatique via le YAML intégré. Pas besoin de compte ni de token.

### Étape 1 — Test rapide (vérifier que tout fonctionne)

```bash
py -3.12 ml/train_parts.py --test
```

- Lance **1 epoch** (~2–5 min avec GPU)
- Télécharge le dataset au premier lancement (~1 Go)
- Sortie : `ml/models/parts/run_test/`

Si aucune erreur : passer à l'étape 2.

### Étape 2 — Entraînement complet

```bash
py -3.12 ml/train_parts.py --epochs 50
```

- **50 epochs**, early stopping à 20 epochs sans progrès
- Durée estimée : **2–4 heures** sur RTX 4070
- Sortie : `ml/models/parts/run_full/weights/best.pt`

> **Ajuster le batch si nécessaire :**
> ```bash
> py -3.12 ml/train_parts.py --epochs 50 --batch 4   # si CUDA out of memory
> py -3.12 ml/train_parts.py --epochs 50 --batch 16  # si beaucoup de VRAM libre
> ```

### Résultats attendus

| Métrique | Valeur cible |
|---|---|
| mAP50 (détection) | > 0.75 |
| mAP50-95 (segmentation) | > 0.55 |

---

## Module 2 — Évaluation des dégâts (à venir)

Le dataset **CarDD** servira à détecter les zones de dommages (rayures, bosses,
déformation) sur les pièces identifiées par le module 1.

### Comment obtenir CarDD

CarDD est un dataset de recherche académique (~4 000 images, 9 types de dégâts).

**Option A — Site officiel (GitHub des auteurs)**

1. Aller sur : `https://github.com/CarDD-USTC/CarDD-USTC.github.io`
2. Suivre le lien « Download » → formulaire Google Drive ou Baidu Pan
3. Télécharger `CarDD_release.zip` (~2 Go)
4. Extraire dans `ml/datasets/cardd/`

**Option B — Roboflow Universe (plus simple)**

1. Créer un compte gratuit sur `https://roboflow.com`
2. Chercher "CarDD" dans Roboflow Universe
3. Choisir le format **YOLOv8** (segmentation ou détection)
4. Télécharger via le snippet Python fourni par Roboflow :

```python
from roboflow import Roboflow
rf = Roboflow(api_key="VOTRE_CLE")
project = rf.workspace("...").project("cardd")
dataset = project.version(1).download("yolov8")
```

> **Recommandation :** Option B est la plus rapide. Option A donne le dataset original
> sans ré-annotation, à préférer pour la publication scientifique.

---

## Structure des fichiers

```
ml/
├── train.py              # Script original (détection dégâts, YOLOv8n)
├── train_parts.py        # Module 1 : détection pièces (YOLOv8s-seg)
├── models/
│   └── parts/
│       ├── run_test/     # Résultats du test 1 epoch
│       └── run_full/     # Résultats de l'entraînement complet
│           └── weights/
│               ├── best.pt   ← modèle à déployer dans le backend
│               └── last.pt
└── datasets/             # Créé automatiquement par Ultralytics
```
