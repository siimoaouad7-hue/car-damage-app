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
