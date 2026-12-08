# Suivi de la feuille de route — mis à jour le 9 décembre 2026

Feuille de route validée par l'utilisateur le 8/12 à 23 h 44. On enchaîne sans
demander de validation à chaque point. On s'arrête seulement pour : son compte
Firebase, un changement de design visible, une dépense d'argent, ou un choix
juridique.

Règles : un commit par point, les tests après chaque point (sur le processeur
pendant un entraînement), une branche par étape, et la fusion dans `main`
seulement si tout passe. Les numéros renvoient à `docs/audit-2026-12-08.md`.

## Fait
- Lot 1 de l'audit : 3 (Docker), 21 (CORS), 12 (GPS), 4 (Alembic) et 2 (assistant,
  côté serveur et app). Plus 18 (gris #716E67). Vérifié dans le navigateur, fusionné dans `main`.
- Étape 1 : entraînement 640 px terminé (cibles non atteintes), essai 1024 px lancé (autre fil).
- Étape 2, code : Firebase côté serveur (jeton vérifié à chaque requête, rôles décidés
  par le serveur, migration 0003) et côté app (e-mail, Google, mot de passe oublié,
  vérification de l'e-mail). Branche `claude/etape2-firebase`. 102 tests serveur et
  150 tests app passent.

## En attente de toi
- Étape 2 : lancer `firebase login` puis `flutterfire configure` (voir `docs/firebase.md`).
  Ensuite : vérification dans le navigateur et fusion dans `main`.

## Reste (dans l'ordre)
1. Résultats de l'entraînement et intégration du modèle, s'il atteint les cibles (autre fil).
2. (code fait, voir plus haut)
3. Espaces client et garagiste séparés, choix à l'accueil, garagiste « en attente »
   jusqu'à la validation de l'admin.
4. Juridique : brouillon des CGU et de la politique de confidentialité, suppression du
   compte, page Crédits (8, 10, 11).
5. Points 🟠 : 13, 15, 16, 17, 20, 22.
6. Bonus 🟢, en commençant par le partage du devis sur WhatsApp (24).
