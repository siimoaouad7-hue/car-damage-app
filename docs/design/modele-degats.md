# Conception — Modèle de détection des dégâts

Statut : **validée le 7 décembre 2026** (rédigée sans code).
Décisions prises avec l'utilisateur, question par question.

---

## 1. Diagnostic : pourquoi l'analyse se trompe

- Le modèle actuel (`ml/models/parts/run_v2/weights/best.pt`, YOLOv8s-seg, 60 époques
  sur `carparts-seg-v2`) **détecte des pièces, pas des dégâts**. Il n'a jamais vu de
  dégât. Les 9 classes de dégâts de `ml/taxonomy.yaml` n'ont jamais été entraînées.
- Il retrouve bien les pièces (environ 85 % de mAP50 sur sa base de validation).
- **Voiture bleue** :
  - « Feu arrière » : le feu est bien sur la photo, intact. Toute pièce vue est facturée.
  - « Coffre » sur la porte enfoncée : la déformation change la forme et les reflets de
    la porte. Le modèle n'a vu que des pièces intactes, il choisit la pièce la plus proche.
- Le filtre serveur (`keep_reliable` : seuil 0,5, un cadre par zone) retire les doublons
  et les cadres peu sûrs. Il ne peut pas savoir si une pièce est abîmée.
- Autre défaut : la gravité (`classify_severity`) est déduite de la *confiance* du
  modèle, pas de la taille du dégât.

## 2. Décisions

| # | Question | Décision |
|---|----------|----------|
| 1 | Un ou deux modèles | **Deux** : modèle pièces actuel gardé + nouveau modèle dégâts. Le serveur croise les deux. |
| 2 | Photos d'entraînement | CarDD **seulement après autorisation commerciale écrite** du PIC Lab ; en attendant, bases CC BY vérifiées une par une ; puis photos du garage Alpha Automotive (Oujda) et signalements utilisateurs. |
| 3 | Correctifs rapides | « Reprenez la photo » d'abord, puis le bouton « Ce n'est pas correct ». |
| 4 | Erreur prioritaire | Modèle **prudent** : précision ≈ 85 %, rappel ≥ 70 %. |
| 5 | Dégâts de la v1 | Les 6 bien couverts : enfoncement, rayure, fissure, verre cassé, phare/feu cassé, pneu à plat. |
| 6 | Calcul du prix | **Réparer ou remplacer** selon le dégât, avec main-d'œuvre et peinture. |
| 7 | Bouton « Ce n'est pas correct » | Signalement + photo sur accord explicite, appui sur la photo pour montrer un dégât oublié, vérification humaine avant tout entraînement. |

---

## 3. Correctifs rapides (avec le modèle pièces actuel)

Ils ne demandent pas le nouveau modèle. « Ne garder que les pièces touchées par un
dégât » **n'est pas** un correctif rapide : il faut le modèle des dégâts pour savoir
ce qui est touché.

### 3.1 « Reprenez la photo » quand l'IA n'est pas sûre
- Le serveur renvoie déjà le code `no_part_detected` (traduit par l'app) quand aucune
  pièce n'est retenue. On réutilise ce chemin, sans nouvel écran.
- Règle : si **aucune** détection n'atteint un seuil « sûr » (point de départ **0,7**,
  à régler sur quelques photos réelles dont la voiture bleue), l'analyse est refusée
  et l'app demande de reprendre la photo.
- Validé : ignorer une pièce dont le cadre **touche le bord** de la
  photo (pièce coupée, comme le feu arrière de la voiture bleue).
- Pourquoi : un « reprenez la photo » vaut mieux qu'un prix faux (décision 4).

### 3.2 Bouton « Ce n'est pas correct »
Sur l'écran Estimation (8). L'utilisateur :
1. coche ce qui est faux : *ce dégât n'existe pas*, *il manque un dégât*, *mauvaise pièce* ;
2. peut **appuyer sur la photo** pour montrer où est un dégât oublié (un point, pas
   un dessin : simple à faire sur téléphone) ;
3. peut ajouter un commentaire ;
4. voit une case **non cochée par défaut** : « J'accepte que ma photo serve à
   améliorer MaScan ».

Côté serveur : un signalement lié à l'estimation (type d'erreur, points touchés,
commentaire, accord oui/non). La photo n'entre dans la file d'entraînement que si
l'accord est coché, **après vérification par un humain**, plaque et visages floutés.

Règles ajoutées le 7/12/2026 : sans accord, la photo n'est **pas** rattachée au
signalement (seulement les cases, les points et le commentaire) ; **un seul
signalement par estimation**, pour éviter les abus.

Architecture : un nouveau use case (`ReportEstimationErrorUseCase`) derrière une
interface de repository, comme les autres ; textes dans les 3 fichiers ARB.

---

## 4. Le modèle des dégâts

### 4.1 Classes (v1)
`dent` (enfoncement), `scratch` (rayure), `crack` (fissure), `glass_shatter`
(verre cassé), `lamp_broken` (phare/feu cassé), `tire_flat` (pneu à plat).
Plus tard, avec les photos du garage : rouille, peinture abîmée, pièce manquante.

### 4.2 Données
| Source | Usage | Condition |
|--------|-------|-----------|
| CarDD (4 000 photos, masques précis) | Entraînement | **Aucun usage, même un prototype, avant l'accord écrit du PIC Lab** : leur licence compte « tester des systèmes commerciaux » comme usage commercial. E-mail rédigé, envoyé par l'utilisateur. |
| Bases Roboflow CC BY 4.0 | Entraînement tout de suite | Vérifier chaque base : licence, origine (pas une copie de CarDD), qualité des masques. Citer l'auteur. |
| Photos Alpha Automotive (Oujda) | D'abord **jeu de test marocain** (~300 photos), ensuite entraînement (150 à 200 par dégât) | Accord écrit du garage et des clients, plaques et visages floutés, GPS retiré. |
| Signalements utilisateurs | Entraînement | Accord coché + vérification humaine. |

Consignes de prise de vue (garage) : 3 photos par dégât (de loin 2-3 m, pièce
entière ~1 m, gros plan 30-50 cm), de face et à 45°, de jour à l'ombre, quelques
photos sous la lumière de l'atelier, appareil photo normal (pas de zoom ni de
filtre), **et des pièces intactes** (exemples « rien à signaler »).

Stockage : dossier privé, jamais dans git (comme `best.pt`).

### 4.3 Entraînement
- Même outil que le modèle pièces : **YOLOv8s-seg (ultralytics)**, à partir des poids
  pré-entraînés. Pourquoi : déjà installé, déjà maîtrisé (`ml/train_parts.py`), et des
  masques sont nécessaires pour mesurer la surface du dégât (§5).
- Taille d'image 640 au départ ; essai à 1024 si les rayures fines sont ratées.
- Retournement horizontal autorisé (les dégâts n'ont pas de côté).
- Arrêt automatique quand la validation ne progresse plus.
- Découpage : entraînement / validation / **test**. Le jeu de test (photos marocaines)
  n'est **jamais** utilisé pour entraîner ni pour régler les seuils.
- Résultats dans `ml/models/damages/run_v1/`, comparés avec `ml/compare_runs.py`.

### 4.4 Mesurer la précision
1. **Par dégât** sur le jeu de test : précision (sur 100 dégâts annoncés, combien
   sont réels) et rappel (sur 100 vrais dégâts, combien sont trouvés).
2. **Seuil de confiance** choisi sur la validation pour atteindre **précision ≈ 85 %**,
   en gardant **rappel ≥ 70 %**. Si les deux ne tiennent pas pour un dégât, ce dégât
   reste hors de la v1.
3. **De bout en bout** (ce que voit l'utilisateur) : sur les photos de test, la part
   d'estimations dont la liste « pièce + dégât » est juste, et l'écart entre notre prix
   et le devis réel du garage.
4. Suivi en production : taux de signalements « Ce n'est pas correct ».

> **Assurances (future version)** : elles voudront rater le moins de dégâts possible.
> Il faudra alors réévaluer ce choix et privilégier le rappel.

---

## 5. Croiser pièces et dégâts (serveur)

Pour chaque photo, les deux modèles tournent (chargés une seule fois au démarrage) :
1. Le modèle dégâts trouve des dégâts (type + masque).
2. Le modèle pièces trouve les pièces (classe + masque).
3. Chaque dégât est rattaché à la pièce **qu'il recouvre le plus**.
4. Une pièce **sans dégât n'est pas facturée** (le feu arrière intact disparaît).
5. Un dégât posé sur aucune pièce → « Reprenez la photo ».
6. **Part abîmée** = surface du dégât ÷ surface de la pièce. Elle remplace la gravité
   déduite de la confiance.

Architecture (Clean Architecture conservée) :
- Domain : entité de dégât (type, confiance, zone) à côté de la détection de pièce ;
  une interface de détecteur de dégâts, sur le modèle de `DamageDetector`.
- Infrastructure : `YoloDamageTypeDetector` (vrai modèle) et sa version mock (Strategy).
- Le croisement et le calcul du prix sont dans le use case `AnalyzeDamageUseCase`,
  sans dépendance à YOLO.
- Temps d'analyse : environ deux fois plus de calcul (quelques dixièmes de seconde).

## 6. Calcul du prix

| Dégât | Action | Prix |
|-------|--------|------|
| Verre cassé, phare/feu cassé, pneu à plat | Remplacer | Prix de la pièce (neuf ou occasion) + main-d'œuvre de pose |
| Rayure, enfoncement, fissure | Réparer | Main-d'œuvre de réparation + peinture, par pièce et par type de dégât |
| Rayure, enfoncement, fissure sur **plus de 30 %** de la pièce | Remplacer | Prix de la pièce + main-d'œuvre de pose + peinture |

- Le choix neuf / occasion de l'écran Estimation reste valable pour les remplacements.
- Montants en MAD, formatés avec `intl` dans l'app (règle du projet).
- Les prix de réparation, de main-d'œuvre et de peinture s'ajoutent au catalogue des
  pièces côté serveur.

---

## 7. Protection des données
- Accord écrit du garage et des clients ; formulaire court (usage des photos, droit
  de suppression).
- Aucun visage, carte grise ni document dans le cadre ; plaques floutées avant tout
  stockage pour l'entraînement ; position GPS retirée.
- Photos d'entraînement hors git, dans un stockage privé.
- Maroc : loi 09-08 et CNDP. Une déclaration à la CNDP peut être nécessaire.

## 8. Points ouverts
1. **Seuil de 30 %** (réparer ou remplacer) : à valider avec un carrossier.
2. **Prix de réparation, main-d'œuvre et peinture** par pièce : à obtenir et valider
   avec un carrossier (Alpha Automotive).
3. **Réponse du PIC Lab** sur l'usage commercial de CarDD.
4. **Avis juridique** : licences des bases, loi 09-08, déclaration CNDP ; licences Open Images (images seulement « listées » CC BY 2.0 par Google, sans garantie — sondage Flickr fait le 2026-12-08) ; comptes utilisateurs chez Google (Firebase Authentication), donc hors du Maroc : transfert de données à déclarer à la CNDP (ajouté le 2026-12-08).
5. Seuil « sûr » de 0,7 et règle « pièce coupée au bord » (§3.1) : à régler sur des
   photos réelles.

## 9. Ordre de réalisation proposé
1. Correctif « Reprenez la photo » (§3.1).
2. Bouton « Ce n'est pas correct » (§3.2).
3. Sélection et vérification des bases CC BY ; premier entraînement du modèle dégâts.
4. Collecte des ~300 photos du garage (jeu de test marocain) ; mesure (§4.4).
5. Croisement pièces × dégâts et nouveau calcul du prix (§5, §6), une fois les prix
   de réparation validés.
6. Si le PIC Lab accepte : nouvel entraînement avec CarDD, nouvelle mesure.

Chaque étape : plan montré et validé avant de coder (règles du projet).

## 10. Chantier à part : scan en plusieurs angles
Décidé le 7 décembre 2026, à concevoir séparément.
- Le scanner guide l'utilisateur pour **3 photos** : de loin (2-3 m), à environ 1 m,
  de près (30-50 cm).
- Pourquoi : la règle « pièce coupée par le bord = ignorée » (§3.1) marche mieux
  quand une autre photo montre la pièce entière. Aujourd'hui, le scanner ne prend
  qu'une photo, donc cette règle conduit à « Reprenez la photo ».
- Ce sont aussi les angles demandés pour les photos du garage (§4.2).
