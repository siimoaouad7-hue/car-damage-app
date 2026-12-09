# Questions en attente — à trancher par toi

Règle du 9 décembre : quand une tâche a besoin de ton avis ou de ton compte, je note
la question ici avec ma recommandation, et je passe à la suite.

## Firebase et comptes

1. **Tes 3 essais Firebase** (inscription par e-mail, Google, mot de passe oublié) sur
   http://localhost:8765. Sans eux, l'étape 2 n'est pas fusionnée dans `main`.
   Profites-en pour regarder Réglages → « Crédits et licences » et « Supprimer mon
   compte » (branche `claude/etape4-juridique`).

## Android (point 17)

2. **Identifiant de l'app sur Google Play.** Le dossier Android utilise
   `ma.mascan.car_damage_app`. Il ne pourra plus changer après la première
   publication. *Recommandation :* `ma.mascan.app`, plus court et sans le nom
   technique du dépôt. Dis-moi lequel tu gardes.
3. **SDK Android absent du PC.** Il faut installer Android Studio (gratuit, environ
   10 Go). *Recommandation :* l'installer quand tu voudras tester sur ton téléphone ;
   je te guiderai pas à pas.
4. **Firebase pour Android (ton compte).** Ensuite, une commande dans `mobile` :
   `flutterfire configure --project=mascan-b1549 --platforms=android,web`, puis
   ajouter l'empreinte SHA-1 dans la console Firebase pour que « Continuer avec
   Google » marche sur Android. Je te donnerai les commandes exactes.

## Point 22 (« Material déprécié »)

5. **Reporté, pas fait.** La migration automatique vers `material_ui` casse deux
   choses : les traductions générées par Flutter (`gen-l10n`) et `go_router`, qui
   utilisent encore l'ancien Material ; les transitions entre écrans auraient
   changé (changement visible). *Recommandation :* attendre que `go_router` et
   `gen-l10n` gèrent `material_ui` ; rien ne casse aujourd'hui, ce ne sont que des
   notes « info ».

## Juridique

6. Les choix marqués `[À DÉCIDER]` dans les brouillons : voir
   `docs/juridique/choix-a-trancher.md` (éditeur, âge minimum, réutilisation des
   photos, durées, tribunaux, **licence AGPL d'Ultralytics**, licence de la base
   des pièces).
