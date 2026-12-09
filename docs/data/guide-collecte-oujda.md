# Guide de collecte des photos — garage Alpha Automotive (Oujda)

But : constituer d'abord un **jeu de test marocain** (environ 300 photos), puis des
photos d'entraînement (150 à 200 par type de dégât), en priorité pour les fissures
(`crack`, 67 photos seulement aujourd'hui). Voir `docs/design/modele-degats.md` §2 et §7.

---

## 1. Avant de commencer
- L'accord écrit du garage est signé (formulaire du §5, version « garage »).
- Chaque client signe le formulaire du §5 **avant** la première photo de sa voiture.
  Sans signature : aucune photo.
- Téléphone : appareil photo principal (pas le grand-angle), HDR automatique, flash
  coupé, objectif essuyé. Format JPEG, taille maximale.
- **Localisation désactivée** dans l'appareil photo (pas de GPS dans les photos).

## 2. Comment prendre les photos

### Pour chaque dégât : 4 photos
| N° | Prise | Distance | Pourquoi |
|---|---|---|---|
| 1 | Vue d'ensemble du côté abîmé, voiture entière ou presque | 3 à 4 m | Ce que fera un client pressé |
| 2 | Pièce entière, de face | 1 à 1,5 m | Cas le plus fréquent dans l'app |
| 3 | Même pièce, à 45° | 1 à 1,5 m | Les enfoncements se voient mieux de biais |
| 4 | Gros plan du dégât | 30 à 50 cm | Masque précis pour l'étiquetage |

### Lumière
- Idéal : extérieur à l'ombre, ou atelier bien éclairé, sans soleil direct sur la pièce.
- Éviter : reflet du soleil ou d'un néon sur la carrosserie, contre-jour, nuit.
- Une photo floue ou avec un gros reflet **sur le dégât** est refaite, pas gardée.

### Cadrage
- Le dégât doit être entier dans l'image, jamais coupé au bord.
- **Interdit dans le cadre** : visages, personnes reconnaissables, carte grise,
  papiers, écrans, numéro de téléphone. Les plaques : voir §3.
- Varier : couleurs de voiture, marques, état (sale, poussiéreux, mouillé).
- Ajouter aussi **quelques voitures sans dégât** (environ 1 photo sur 10) : le modèle
  apprend à ne rien signaler quand il n'y a rien.

### Ce qu'on cherche en priorité
1. Fissures (pare-chocs, plastiques, phares) — le type le plus faible.
2. Enfoncements légers, visibles seulement de biais.
3. Rayures sur couleurs claires (blanc, gris), difficiles à voir.
4. Phares et feux cassés, vitres éclatées, pneus à plat.

## 3. Règle de floutage des plaques
- **Toute plaque lisible est floutée avant le stockage pour l'entraînement**, même
  partiellement visible, même en reflet.
- Floutage opaque (rectangle plein ou flou très fort), qui déborde de 10 % autour de la
  plaque ; vérifier en zoomant que plus aucun chiffre ne se lit.
- Même règle pour les visages et tout document visible.
- Les originaux non floutés ne quittent pas le téléphone de collecte ; ils sont effacés
  dès que la version floutée est vérifiée.
- Une photo qu'on ne peut pas flouter proprement (plaque sur le dégât) est écartée.

## 4. Nommage et rangement
- Nom : `oujda_AAAAMMJJ_NNN_V.jpg` (NNN = numéro de voiture du jour, V = 1 à 4 selon
  la prise du §2). Exemple : `oujda_20261215_007_3.jpg`.
- Un tableau `oujda_suivi.csv` (hors Git, à côté des photos) :
  `fichier, voiture, piece, degats, consentement_signe (oui/non), floutee (oui/non), ensemble (test/entrainement)`.
- Rangement : `ml/datasets/degats/oujda/` (ignoré par Git, comme toutes les photos).
- **Les 300 premières photos vont toutes dans le jeu de test** et n'entrent jamais dans
  l'entraînement : c'est la mesure honnête du modèle sur de vraies voitures marocaines.
- Une même voiture n'est jamais à la fois dans le test et l'entraînement.

## 5. Formulaire de consentement

### Version française
> **Autorisation d'utilisation de photos — MaScan**
>
> Je soussigné(e) ………………………………, propriétaire (ou conducteur autorisé) du véhicule
> photographié le …… / …… / ……… au garage Alpha Automotive, Oujda :
>
> - autorise MaScan à utiliser ces photos pour **tester et améliorer** son logiciel de
>   reconnaissance des dégâts automobiles ;
> - suis informé(e) que la **plaque d'immatriculation et tout visage seront floutés**,
>   que les photos ne contiennent pas ma position, et qu'elles ne seront **ni publiées
>   ni vendues** ;
> - peux **retirer mon accord** à tout moment en écrivant à [e-mail de contact] : les
>   photos seront alors effacées ;
> - les données sont traitées conformément à la loi 09-08 (déclaration CNDP n° [ … ]).
>
> ☐ J'accepte.  Date : …………  Signature :

### النسخة العربية
> **ترخيص باستعمال الصور — MaScan**
>
> أنا الموقع(ة) أسفله ………………………………، مالك(ة) السيارة (أو سائقها المرخص له) التي
> صُوّرت بتاريخ …… / …… / ……… في مرآب Alpha Automotive بوجدة:
>
> - أرخّص لـ MaScan باستعمال هذه الصور **لاختبار وتحسين** برنامجه للتعرف على أضرار
>   السيارات؛
> - أعلم أن **لوحة الترقيم وأي وجه سيتم إخفاؤها**، وأن الصور لا تتضمن موقعي، وأنها
>   **لن تُنشر ولن تُباع**؛
> - يمكنني **سحب موافقتي** في أي وقت بمراسلة [البريد الإلكتروني للتواصل]، وعندها
>   تُحذف الصور؛
> - تُعالَج المعطيات وفقًا للقانون 09-08 (تصريح اللجنة الوطنية رقم [ … ]).
>
> ☐ أوافق.  التاريخ: …………  التوقيع:

*Version « garage » : même texte, signé par le responsable du garage, qui autorise en
plus la prise de photos dans ses locaux. À faire relire avec les CGU (`docs/juridique/`).*

## 6. Étiquetage ensuite
- Outil : **CVAT** ou **Label Studio** installé en local (gratuit, les photos ne
  sortent pas du PC). Export au format **YOLO segmentation**.
- Une **forme (polygone) par dégât**, collée au bord du dégât, avec un des 6 types de
  `ml/damage_classes.yaml` : `dent`, `scratch`, `crack`, `glass_shatter`,
  `lamp_broken`, `tire_flat`. Rien d'autre (pas de rouille, pas de saleté).
- Deux dégâts qui se touchent mais de types différents = deux polygones.
- Photo sans dégât : aucun polygone (fichier d'étiquettes vide).
- Doute sur le type : on n'étiquette pas, on note la photo dans `oujda_suivi.csv`
  (colonne `doute`), et on tranche avec le carrossier.
- **Double vérification** : 1 photo sur 10 est réétiquetée par une deuxième personne ;
  si les deux versions diffèrent trop, on revoit la consigne avant de continuer.
- Ensuite : `ml/prepare_damage_data.py` intègre le dossier `oujda` (jeu de test à part),
  puis `ml/evaluate_damage.py` mesure le modèle sur ce jeu de test marocain.
