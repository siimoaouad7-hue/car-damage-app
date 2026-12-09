# Questions en attente — à trancher par toi

Règle du 9 décembre : quand une tâche a besoin de ton avis ou de ton compte, je note
la question ici avec ma recommandation, et je passe à la suite.

## Firebase et comptes

1. **Ton essai réel de 2 minutes (Google + ton e-mail).** Tout le parcours a été
   testé automatiquement le 9/12 avec l'émulateur Firebase (faux comptes) : les
   11 étapes passent (inscription, lien, scan, neuf / occasion, garagistes,
   historique, assistant Ollama, arabe, Google). Il reste à vérifier le **vrai**
   Firebase, ce que seul ton compte peut faire.
   - Avant : ferme la fenêtre du serveur MaScan (port 8000, il tourne encore
     l'ancien code), puis lance `start_mascan.bat -Rebuild` sur la branche
     `claude/etape6-test-global`.
   - Pendant : touche F12 → onglet Console. En cas d'échec, une ligne
     `[auth] ...` donne la cause exacte (code Firebase ou erreur du serveur).
   - **Google : fais l'essai dans Edge ou Chrome, pas dans Brave.** Brave bloque
     le stockage tiers, ce qui peut faire échouer la fenêtre Google en silence
     (hypothèse la plus probable, pas encore prouvée).
   - Si Google échoue quand même avec `popup-closed-by-user` : *recommandation*,
     servir `/__/auth/` depuis notre propre adresse (option 3 de Firebase). Il
     faut alors ajouter `http://localhost:8765/__/auth/handler` dans les
     « URI de redirection autorisés » du client OAuth (Google Cloud, ton compte).
   - Pourquoi pas la redirection : Firebase la déconseille sur les navigateurs
     qui bloquent le stockage tiers ; elle y échoue aussi, et sur `localhost`
     l'adresse de connexion (`firebaseapp.com`) est toujours « tierce ».
   Profites-en pour regarder Réglages → « Crédits et licences » et « Supprimer mon
   compte ».

## Nettoyage (étape 2 de la feuille de route du 9/12)

7. **Liste de ce qui ne sert plus : `docs/nettoyage.md`.** Rien n'est supprimé avant
   ton accord. *Recommandation :* tout supprimer sauf `backend/uploads/` (photos de
   test, à toi de voir). Réponds « ok nettoyage » ou barre les lignes à garder.

## Nouveau design (étape 3, plan : `docs/design/plan-nouveau-design.md`)

8. **EGM pour les espaces garagiste et admin.** C'est toi qui le lances, par exemple
   `/egm:egm-brainstorm espaces garagiste et admin de MaScan (écrans 18 à 26 de
   design/design-handoff.md)`, puis `/egm:egm-draft`. Je ne code pas ces espaces avant.
9. **Écran 11 : « Réparer / Remplacer » ou « Neuf / Occasion » ?** Le serveur connaît
   aujourd'hui le prix d'une pièce neuve et d'occasion, pas le prix d'une réparation
   (main-d'œuvre, peinture : à valider avec un carrossier). *Recommandation :* garder
   la forme du nouveau sélecteur avec « Pièce neuve / Bonne occasion » jusqu'à ce que
   les prix de réparation existent ; puis passer à « Réparer / Remplacer ».
10. **Écran 8 : « Dacia Logan · 48219-A-48 ».** L'app ne connaît pas la voiture du
    client. *Recommandation :* ne pas afficher de ligne véhicule pour l'instant (pas de
    donnée inventée) ; plus tard, un champ « Ma voiture » (marque, modèle) dans le
    Profil, **sans** la plaque (donnée personnelle inutile).
11. **Carte d'Oujda (écrans 13, 18, 25).** *Recommandation :* OpenStreetMap avec
    `flutter_map` : gratuit, sans clé ni compte. Google Maps demande une clé et un
    compte de facturation.

## Android (point 17)

2. ✅ **Identifiant de l'app sur Google Play : `ma.mascan.app`** (décidé le 9/12,
   appliqué dans `mobile/android`). Il ne pourra plus changer après la première
   publication.
3. **SDK Android absent du PC.** Il faut installer Android Studio (gratuit, environ
   10 Go). *Recommandation :* l'installer quand tu voudras tester sur ton téléphone ;
   je te guiderai pas à pas.
4. **Firebase pour Android (ton compte).** Ensuite, une commande dans `mobile` :
   `flutterfire configure --project=mascan-b1549 --platforms=android,web`, puis
   ajouter l'empreinte SHA-1 dans la console Firebase pour que « Continuer avec
   Google » marche sur Android. Je te donnerai les commandes exactes.

## Point 22 (« Material déprécié »)

5. ✅ **Reporté (décidé le 9/12).** La migration automatique vers `material_ui` casse deux
   choses : les traductions générées par Flutter (`gen-l10n`) et `go_router`, qui
   utilisent encore l'ancien Material ; les transitions entre écrans auraient
   changé (changement visible). *Recommandation :* attendre que `go_router` et
   `gen-l10n` gèrent `material_ui` ; rien ne casse aujourd'hui, ce ne sont que des
   notes « info ».

## Juridique

6. **Décidé le 9/12 : tu relis les brouillons, puis un juriste avant le lancement.**
   Les choix marqués `[À DÉCIDER]` dans les brouillons : voir
   `docs/juridique/choix-a-trancher.md` (éditeur, âge minimum, réutilisation des
   photos, durées, tribunaux, **licence AGPL d'Ultralytics**, licence de la base
   des pièces).
