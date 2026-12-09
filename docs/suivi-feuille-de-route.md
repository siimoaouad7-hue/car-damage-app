# Suivi de la feuille de route — mis à jour le 9 décembre 2026

Feuille de route validée par l'utilisateur le 8/12 à 23 h 44, complétée le 9/12.
On enchaîne sans demander de validation à chaque point. Ce qui demande ton avis ou
ton compte est noté dans `docs/questions.md`, avec une recommandation.

Règles : un commit par point, les tests après chaque point (sur le processeur
pendant un entraînement), une branche par étape, et la fusion dans `main`
seulement si tout passe. Les numéros renvoient à l'audit trié du 8/12
(`docs/audit-2026-12-08.md`).

## Branches (chacune part de la précédente)
| Étape | Branche | État |
|---|---|---|
| 2 — Firebase | `claude/etape2-firebase` | Code fait, configuré pour le web. Attend tes 3 essais avant fusion. |
| 4 — Juridique | `claude/etape4-juridique` | Fait. |
| 5 — Points 🟠 et ajouts du 9/12 | `claude/etape5-points-orange` | Fait (sauf 22, reporté). |
| 6 — Test global, bugs Firebase, Ollama | `claude/etape6-test-global` | Fait ; attend ton essai réel de 2 minutes. |

Rien n'est encore fusionné dans `main` depuis le lot 1 : la fusion se fera dans
l'ordre 2 → 4 → 5 → 6, une fois tes essais Firebase réussis.

## Fait
- Lot 1 de l'audit : 3, 21, 12, 4, 2, et 18 (gris #716E67). Fusionné dans `main`.
- Étape 1 : modèle des dégâts 640 px gardé ; comparaison avec le 1024 px en cours (autre fil).
- Étape 2 : Firebase côté serveur (jeton vérifié à chaque requête, rôles décidés par
  le serveur, migration 0003) et côté app (e-mail, Google, mot de passe oublié,
  vérification de l'e-mail). `flutterfire configure` fait avec toi (web).
- Étape 3 : maquettes faites et mises à jour (ICE obligatoire, RC facultatif, carte,
  photos, refus avec motif). **Pas de code avant ta validation.**
- Étape 4 :
  - 8 : brouillons des CGU et de la politique de confidentialité (`docs/juridique/`).
  - 10 : suppression du compte (Réglages → Supprimer mon compte), sans clé de compte de service.
  - 11 : page « Crédits et licences » (bases, 190 photos CC BY, polices, logiciels).
- Étape 5 :
  - 13 : l'assistant répond dans la langue de l'app.
  - 15 : photos de galerie réduites à 2048 px avant l'envoi.
  - 16 : double appui → réponse claire (409) au lieu d'une erreur 500.
  - 20 : plus aucun avertissement de `flutter analyze`.
  - 17 : dossier Android créé (nom MaScan, Android 6.0 minimum). Suite : ton compte.
  - 22 : **reporté** (voir `docs/questions.md`, question 5).
- Ajouts du 9/12 :
  - Guide de collecte des photos d'Oujda : `docs/data/guide-collecte-oujda.md`.
  - Document d'architecture pour le PFE : `docs/rapport/architecture.md`.
  - Tests des cas limites (prix, filtres, rôles) : 127 tests serveur, 154 tests app.

- 9/12 après-midi (étape 6) :
  - Émulateur Firebase local + parcours complet automatique : 11 étapes sur 11 OK.
  - Bug « vérification d'e-mail » : plus d'erreur avalée (message + console).
  - Bug Google : code d'erreur journalisé ; fenêtre gardée (recommandation Firebase).
  - Assistant : Ollama `qwen2.5:7b` par défaut (`IA_CHATBOT=ollama`), Claude en option.

## En attente de toi
Voir `docs/questions.md` : essais Firebase, SDK Android,
Firebase pour Android, relecture juridique. Et ta validation des maquettes
de l'étape 3.

## Reste (dans l'ordre)
1. Étape 3 : espaces client et garagiste, admin — après validation des maquettes.
2. Point 17 (suite) : Firebase Android et premier test sur téléphone, avec toi.
3. Bonus 🟢, en commençant par le partage du devis sur WhatsApp (24).
