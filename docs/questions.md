# Questions en attente de réponse

Questions notées pendant l'absence de l'utilisateur, avec une recommandation. Ajouter à la fin, sans effacer.

## Modèle des dégâts : le 640 px est gardé (mAP50 de 0,425 en validation), mais les bosses et rayures sont trop faibles. Que faire ?
*Notée le 2026-12-09 par le fil de l'entraînement.*

Contexte : `run_v1` (640 px) atteint une précision de 85 % pour un rappel de seulement 36 % sur le test. Les cibles sont une précision ≥ 85 % **et** un rappel ≥ 70 %. Les points faibles sont les bosses (rappel d'environ 24 %) et les rayures (environ 8 %). L'essai en 1024 px, arrêté à l'époque 35, fait moins bien. Détails : `docs/reprise-entrainement-et-audit.md`, section 4.

Options :
- **(a) RECOMMANDÉ** : collecter environ 300 photos de bosses et de rayures au garage d'Oujda (avec le guide de `docs/data/`), les étiqueter, puis réentraîner en 640 px. C'est la vraie cause de l'écart : il n'y a pas assez d'exemples variés de ces deux types.
- (b) En attendant, brancher au serveur seulement les vitres, phares et pneus, qui sont déjà corrects (mAP50 de 0,77, 0,46 à 0,61 et 1,0). Les bosses et rayures seraient masquées ou signalées « à faire vérifier par un garagiste ».
- (c) Essayer `yolov8m-seg` (un modèle plus gros) en 640 px : environ 2 h. Il faut d'abord libérer la mémoire vive (au moins 4 Go libres, 2 processus de chargement des images).

Rappel : **aucun entraînement ne sera lancé sans ton accord explicite.**

Réponse : _(à remplir)_
