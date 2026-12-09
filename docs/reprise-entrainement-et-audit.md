# Reprise de l'entraînement des dégâts et lot d'audit — note du 2026-12-08

## 1. Entraînement du modèle des dégâts : où on en est

L'entraînement a été arrêté le 2026-12-08 à 21 h, parce qu'il fallait éteindre le PC. L'arrêt a eu lieu juste après la sauvegarde de l'époque 60.

| | |
|---|---|
| Époque atteinte | **60 sur 100** |
| Meilleur score en validation | mAP50 masque **0,43** (boîte 0,45), à l'époque 60. Il montait encore et il n'y avait pas de surapprentissage. |
| Dernière sauvegarde | `ml/models/degats/run_v1/weights/last.pt` |
| Meilleur modèle | `ml/models/degats/run_v1/weights/best.pt` |
| Journal | `ml/models/degats/run_v1_train.log` et `run_v1/results.csv` |

Ces fichiers restent sur le PC. Ils ne sont pas dans Git, car `ml/models/` est ignoré.

## 2. Reprendre l'entraînement

Ouvre PowerShell dans `C:\Users\ASUS ROG G17\car-damage-app`, puis tape :

```powershell
py -3.12 ml\train_damage.py --resume
```

- `--resume` repart de `last.pt`, à l'époque 61, avec exactement les mêmes réglages : 100 époques au total, images de 640, lot de 8, arrêt automatique après 20 époques sans progrès.
- L'anti-veille se remet en marche pendant l'entraînement, puis se coupe à la fin.
- Il faut compter environ 1 minute par époque, soit au plus 40 minutes pour les 40 époques restantes.

Pour lancer l'entraînement en arrière-plan, avec un journal :

```powershell
Start-Process cmd.exe -ArgumentList '/c','py -3.12 -u ml\train_damage.py --resume >> ml\models\degats\run_v1_train.log 2>&1' -WindowStyle Hidden
```

Une fois l'entraînement terminé, il reste à évaluer `best.pt` sur l'ensemble **test**. Cette évaluation se fait **une seule fois**, à la toute fin, pour que le score du test reste honnête :

```powershell
py -3.12 ml\evaluate_damage.py --run run_v1
```

## 3. Lot d'audit validé le 2026-12-08

Lot validé par l'utilisateur, dans cet ordre :

1. point 3 : image Docker ;
2. point 21 : `allow_credentials` ;
3. point 12 : GPS des photos ;
4. point 4 : migrations Alembic ;
5. point 2 : plafond et contexte de l'assistant.

**Ce lot est déjà fait.** Un autre fil l'a réalisé avec un commit par point, et il est poussé sur la branche `claude/project-thread-u2mway`.

Règles à garder :
- un commit par point, et les tests après chaque point ;
- pendant un entraînement, les tests tournent sur le **CPU** : aucun test ne charge un modèle sur la carte graphique, et on ne touche pas au dossier de l'entraînement.

Reste à faire :
1. Afficher un message clair dans l'app quand le plafond de l'assistant est atteint.
2. Vérifier les corrections dans le navigateur.
3. Point 18 (contraste) : le gris proposé est `#716E67` (contraste 4,7). Il faut **le montrer à l'utilisateur avant de le changer**.

## 4. Suite : run_v1 terminé, essai en 1024 px arrêté (2026-12-09)

### run_v1 (images de 640 px) : c'est le modèle gardé
- L'entraînement est allé jusqu'au bout des 100 époques. La meilleure est l'époque 67, avec un mAP50 masque de 0,435 en validation.
- Il a été évalué une seule fois sur le **test** : mAP50 masque de 0,464. Au seuil de confiance 0,685, la précision est de 85 % et le rappel de 36 %. Aucune fausse alerte sur les 28 voitures intactes du test.
- Les cibles (précision ≥ 85 % **et** rappel ≥ 70 %) ne sont **pas atteintes**. Le modèle n'est donc pas branché au serveur.

### run_v2_1024 (images de 1024 px) : essai arrêté
- Lancé le 2026-12-09 à 00:06 (batch 4). Le PC a planté pendant l'époque 35, vers 01:22 : écran bleu 0x0000000A (IRQL_NOT_LESS_OR_EQUAL) dans le gestionnaire de mémoire de Windows.
- Cause probable : la mémoire vive. Au lancement, il ne restait que 0,8 Go libre sur 16 Go. La carte graphique n'est pas en cause : aucune erreur de son pilote, et seulement 4 Go utilisés sur 8.
- L'utilisateur a choisi de **garder le 640 px** et de **ne pas reprendre** l'essai en 1024 px.

### Comparaison sur la VALIDATION uniquement (le test n'a pas été réutilisé)
Fichier complet : `ml/models/degats/run_v2_1024/comparaison_val.json`.

| mAP50 masque (validation) | run_v1, 640 px (époque 67) | run_v2, 1024 px (époque 32) |
|---|---|---|
| dent (bosse) | **0,197** | 0,170 |
| scratch (rayure) | **0,066** | 0,047 |
| crack (fissure) | **0,048** | 0,032 |
| glass_shatter (vitre) | **0,774** | 0,696 |
| lamp_broken (phare) | **0,462** | 0,310 |
| tire_flat (pneu) | **1,000** | 0,998 |
| **Global** | **0,425** | 0,376 |

| Seuil donnant environ 85 % de précision (5 types, sans fissure) | run_v1 | run_v2 |
|---|---|---|
| Seuil de confiance | 0,88 | 0,58 |
| Rappel moyen | 31 % | 32 % |

| Fausses alertes sur les 28 voitures intactes de la validation | run_v1 | run_v2 |
|---|---|---|
| au seuil 0,25 | 3 sur 28 | 1 sur 28 |
| au seuil 0,685 | 1 sur 28 | 0 sur 28 |

**Conclusion :** le 1024 px, arrêté à l'époque 35, fait moins bien que le 640 px sur tous les types de dégâts. On garde run_v1. Pour progresser, le levier principal reste d'ajouter des photos de bosses et de rayures (collecte au garage d'Oujda).

Pour relancer un jour un entraînement en 1024 px, l'option `--imgsz` a été ajoutée à `train_damage.py` (pas encore commitée). Deux précautions :
- garder au moins 4 Go de mémoire vive libre ;
- réduire les processus de chargement des images (workers) à 2.

Et toujours **avec l'accord de l'utilisateur**.
