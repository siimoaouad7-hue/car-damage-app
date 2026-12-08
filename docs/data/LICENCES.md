# Licences des bases de photos de dégâts

Ce fichier liste chaque base de photos utilisée pour entraîner le modèle des dégâts.
Les images ne sont **jamais** dans Git : elles vont dans `ml/datasets/degats/` (ignoré par `.gitignore`).

Rapport de tri complet (bases écartées, copies de CarDD) : https://claude.ai/artifact/TGSoBeQYa1BweAQScwdvS1

Bases validées le 8 déc. 2026. Rien n'est encore téléchargé : la date sera remplie au téléchargement.

## Nos 6 types de dégâts

| Type | Bases qui le couvrent |
|---|---|
| Enfoncement (`dent`) | 1, 2 |
| Rayure (`scratch`) | 1, 2 |
| Fissure (`crack`) | 1 |
| Verre cassé (`glass_shatter`) | 2 |
| Phare/feu cassé (`lamp_broken`) | 2, 3 |
| Pneu à plat (`tire_flat`) | 4 |

## 1. Car Parts and Car Damages (Humans in the Loop)

| Champ | Valeur |
|---|---|
| Lien | https://www.kaggle.com/datasets/humansintheloop/car-parts-and-car-damages (page officielle : https://humansintheloop.org/resources/datasets/car-parts-and-car-damages-dataset/) |
| Licence exacte | CC0 1.0 Universal (domaine public) |
| Auteur | Humans in the Loop (annotation par les stagiaires de Beetroot Academy) |
| Nombre d'images | 1 812 en tout : **814 photos de dégâts** + 998 photos de la partie pièces |
| Types de dégâts | Dent, Cracked, Scratch, Flaking, Broken part, Paint chip, Missing part, Corrosion |
| Annotations | Polygones (masques) |
| Date de téléchargement | 2026-12-08 |
| Comment citer | Pas obligatoire (CC0). Mention de courtoisie : « Car Parts and Car Damages Dataset, Humans in the Loop, CC0 1.0. » |

## 2. Car damage detection (Cardamageproject, Roboflow)

| Champ | Valeur |
|---|---|
| Lien | https://universe.roboflow.com/cardamageproject/car-damage-detection-b1021 |
| Licence exacte | CC BY 4.0 (déclarée par l'auteur sur Roboflow ; origine des photos non précisée) |
| Auteur | Cardamageproject (Roboflow Universe) |
| Nombre d'images | 702 |
| Types de dégâts | glass shatter, broken headlamp, broken tail lamp, dent, scratch (+ étiquettes par pièce : bumper_dent, door_scratch…) |
| Annotations | Segmentation (masques) |
| Date de téléchargement | 2026-12-08 (version Roboflow 3) |
| Comment citer | Obligatoire (CC BY) : « Car damage detection Dataset, Cardamageproject, Roboflow Universe, 2025, https://universe.roboflow.com/cardamageproject/car-damage-detection-b1021, CC BY 4.0. » |

```bibtex
@misc{ car-damage-detection-b1021_dataset,
  title = { Car damage detection Dataset },
  type = { Open Source Dataset },
  author = { Cardamageproject },
  howpublished = { \url{ https://universe.roboflow.com/cardamageproject/car-damage-detection-b1021 } },
  url = { https://universe.roboflow.com/cardamageproject/car-damage-detection-b1021 },
  journal = { Roboflow Universe },
  publisher = { Roboflow },
  year = { 2025 },
  month = { mar },
}
```

## 3. Cracked-Car-Lamp (Kaggle)

| Champ | Valeur |
|---|---|
| Lien | https://www.kaggle.com/datasets/chogerlate/cracked-car-lamp (version détaillée : https://universe.roboflow.com/filter-wqrbt/damaged-lamp) |
| Licence exacte | CC0: Public Domain (déclarée par l'auteur ; origine des photos non précisée) |
| Auteur | Siwarat Laoprom (chogerlate) |
| Nombre d'images | 194 (136 train, 40 valid, 18 test), 224 px |
| Types de dégâts | Phare/feu fissuré (cracked lamp) |
| Annotations | Masques, format COCO |
| Date de téléchargement | 2026-12-08 |
| Comment citer | Pas obligatoire (CC0). Mention de courtoisie : « Cracked-Car-Lamp, Siwarat Laoprom, Kaggle, CC0. » |

## 4. tire-flat (car parts straight photos, Roboflow)

| Champ | Valeur |
|---|---|
| Lien | https://universe.roboflow.com/car-parts-straight-photos/tire-flat |
| Licence exacte | CC BY 4.0 (déclarée par l'auteur sur Roboflow ; origine des photos non précisée) |
| Auteur | car parts straight photos (Roboflow Universe) |
| Nombre d'images | 685 |
| Types de dégâts | tire-flat, tire-crack |
| Annotations | Cadres seulement (pas de masques) |
| Date de téléchargement | 2026-12-08 (version Roboflow 1) |
| Comment citer | Obligatoire (CC BY) : « tire-flat Dataset, car parts straight photos, Roboflow Universe, 2024, https://universe.roboflow.com/car-parts-straight-photos/tire-flat, CC BY 4.0. » |

```bibtex
@misc{ tire-flat_dataset,
  title = { tire-flat Dataset },
  type = { Open Source Dataset },
  author = { car parts straight photos },
  howpublished = { \url{ https://universe.roboflow.com/car-parts-straight-photos/tire-flat } },
  url = { https://universe.roboflow.com/car-parts-straight-photos/tire-flat },
  journal = { Roboflow Universe },
  publisher = { Roboflow },
  year = { 2024 },
  month = { sep },
}
```

## 5. Photos du garage d'Oujda (plus tard)

À ajouter quand les photos seront collectées (accord écrit du garage à garder).

## 6. Photos sans dégât — Open Images V7

| Champ | Valeur |
|---|---|
| Lien | https://storage.googleapis.com/openimages/web/index.html |
| Rôle | Voitures intactes (étiquette vide, environ 10 %) : le modèle apprend à ne rien détecter quand il n'y a rien. Réparties 70/15/15 comme les dégâts, pour mesurer au test les fausses détections. |
| Licence exacte | Images : **CC BY 2.0**, vérifiée image par image (seule la licence `https://creativecommons.org/licenses/by/2.0/` est acceptée). Annotations : CC BY 4.0 (Google LLC). |
| Auteur | Les auteurs Flickr de chaque photo, listés un par un dans [open_images_intactes.csv](open_images_intactes.csv) |
| Nombre d'images | **190** gardées (134 entraînement, 28 validation, 28 test) sur 449 candidates. Retirées après examen visuel : 6 dégâts, 14 doutes, 68 hors sujet, 94 voitures de collection ; après vérification Flickr : 77 (licence changée, page disparue ou non vérifiable). Le détail est dans le CSV (colonnes `statut`, `raison`, `ensemble`). |
| Sélection | Classe « Car » (/m/0k4j), voiture entière (ni coupée, ni cachée, ni dessin, ni vue de l'intérieur), au moins 25 % de l'image, au plus 2 voitures. Exclues : doublons, photos proches d'une photo de dégâts ou d'une photo de test de l'app. |
| Date de téléchargement | 2026-12-08 |
| Comment citer | Obligatoire (CC BY) : pour chaque photo, titre, auteur et lien Flickr (colonnes du CSV), plus « Open Images Dataset V7, Google LLC, CC BY 4.0 » pour les annotations. |
| Réserve | Google indique que les images sont seulement « listées » sous CC BY 2.0, sans garantie. Sondage fait le 2026-12-08 sur 20 pages Flickr tirées au hasard : 18 pages toujours en CC BY 2.0, 1 passée en « tous droits réservés » (n° 45), 1 page disparue (n° 328). Puis, le même jour, vérification automatique de la page Flickr de toutes les photos restantes après le tri visuel : seules celles encore affichées en CC BY 2.0 sont gardées (colonnes `verif_flickr` et `statut` du CSV). |

## Réserve juridique

Sur Roboflow et Kaggle, la licence est choisie par la personne qui met la base en ligne. Personne ne vérifie qu'elle a les droits sur les photos. Les bases 2, 3, 4 et 6 sont à faire valider dans l'avis juridique prévu. CC BY impose de citer l'auteur (par exemple dans une page « Crédits » de l'app).
