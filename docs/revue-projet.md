# Revue de l'état du projet — 7 décembre 2026

Revue faite sans rien modifier (mobile, backend, ml, scripts, git, sécurité,
tests, performance, UX). Chaque point : **où**, **problème**, **risque**,
**correction proposée**. Les décisions de l'utilisateur sont notées en fin de
document.

État au moment de la revue : 111 tests mobile et 67 tests backend verts,
`flutter analyze` sans erreur ni avertissement (67 notes « info »).

---

## 🔴 Critique

### 1. Aucune sauvegarde en ligne
- **Où** : git (aucun `git remote`).
- **Problème** : tous les commits n'existent que sur le PC. Le modèle entraîné
  (`ml/models/parts/run_v2/weights/best.pt`) est ignoré par git : aucune copie.
- **Risque** : panne ou vol du PC = projet et modèle perdus.
- **Correction** : dépôt GitHub **privé** ; copie de `best.pt` hors git
  (release privée GitHub ou stockage cloud).

### 2. L'app ne peut pas tourner sur téléphone
- **Où** : `mobile/` — pas de dossiers `android/` ni `ios/`.
- **Problème** : seule la version web se construit ; la cible est Android / iOS.
- **Correction** : `flutter create --platforms=android,ios .` puis permissions
  caméra / galerie (AndroidManifest.xml, Info.plist). *Décidé : plus tard, avec EGM.*

### 3. Envoi de photo non contrôlé
- **Où** : `backend/app/api/v1/routes/estimation.py`,
  `backend/app/domain/use_cases/analyze_damage.py`.
- **Problème** : pas de taille maximale, pas de vérification du type, fichier lu
  entièrement en mémoire ; l'image est stockée **avant** l'analyse ; une image
  illisible donne une estimation à 0 DH enregistrée.
- **Risque** : saturation mémoire du serveur (gros fichiers), stockage rempli de
  déchets, historique pollué.
- **Correction** : limite de taille, vérification JPEG / PNG / WebP, analyse
  d'abord puis stockage, erreur claire si l'image est illisible.

### 4. Le modèle reconnaît des pièces, pas des dégâts
- **Où** : `backend/app/infrastructure/cv/yolo_detector.py`, `analyze_damage.py`.
- **Problème** : chaque pièce visible est facturée (ex. 13 700 DH pour une photo
  de porte).
- **Risque** : prix faux — c'est le cœur du produit.
- **Correction** : modèle de dégâts (ou pièce + dégât). *Décidé : plus tard, avec EGM.*

---

## 🟠 Important

### 5. Le serveur se fige pendant chaque analyse
- **Où** : `analyze_damage.py` (`self._detector.detect(...)` appelé directement).
- **Problème** : YOLO est synchrone dans une route async : il bloque la boucle
  d'événements ; pendant une analyse, plus aucune requête n'est servie.
- **Correction** : `await asyncio.to_thread(self._detector.detect, image_bytes)`.

### 6. Bibliothèques de sécurité anciennes
- **Où** : `backend/requirements.txt`.
- **Problème** : `python-jose==3.3.0` (failles CVE-2024-33663 / 33664),
  `passlib==1.7.4` non maintenu, `anthropic==0.28.0` très ancien, modèle Claude
  par défaut ancien (`CLAUDE_MODEL` dans `app/core/config.py`).
- **Correction** : PyJWT, `bcrypt` direct, SDK Anthropic et modèle récents.

### 7. Le chat peut être manipulé
- **Où** : `backend/app/infrastructure/ai/claude_assistant.py:25`.
- **Problème** : le contexte de l'estimation est envoyé par l'app puis collé dans
  les instructions système de l'IA.
- **Risque** : une app modifiée peut changer le comportement de l'assistant ou
  faire payer de longs appels.
- **Correction** : l'app envoie l'identifiant de l'estimation ; le serveur relit
  l'estimation de l'utilisateur.

### 8. Le chat répond toujours en français
- **Où** : `SYSTEM_PROMPT` (« Réponds toujours en français »).
- **Correction** : transmettre la langue de l'app (fr / ar / en).

### 9. Aucune limite de tentatives
- **Où** : routes connexion, inscription, chat, analyse.
- **Risque** : force brute sur les mots de passe, facture API Claude.
- **Correction** : limite par IP et par utilisateur (ex. slowapi).

### 10. Session expirée mal gérée
- **Où** : `mobile/lib/core/router/app_router.dart:22`.
- **Problème** : seule la présence du jeton est vérifiée ; après 7 jours,
  l'utilisateur reste sur l'accueil avec des erreurs. La déconnexion n'efface le
  jeton que sur le téléphone.
- **Correction** : sur une réponse 401, effacer le jeton et revenir à l'écran
  public.

### 11. Inscription par téléphone sans vérification
- **Où** : `mobile/lib/features/auth/presentation/widgets/register_form_fields.dart`.
- **Problème** : un faux email `212…@phone.cardamage.ma` est créé sans SMS ;
  n'importe qui peut « prendre » un numéro. Firebase (CLAUDE.md) pas encore branché.
- **Correction** : Phase 2 (OTP Firebase), conception avec EGM d'abord.

### 12. Pas de migrations de base de données
- **Où** : `backend/app/main.py` (`create_all` + `ensure_part_columns`).
- **Risque** : en production, une évolution du schéma peut casser ou perdre des données.
- **Correction** : Alembic.

### 13. Clé secrète non contrôlée
- **Où** : `backend/app/core/config.py`.
- **Correction** : refuser de démarrer en production si `SECRET_KEY` fait moins
  de 32 caractères.

---

## 🟡 Mineur

14. **Tailles de police en dur** (contre la règle du projet) :
    `chat_input_bar.dart:63`, `estimation_home_view.dart:28`,
    `part_card.dart:36` et `:45`, `quick_actions.dart:50`, `history_tile.dart:31`.
15. **67 notes « material.dart déprécié »** (Flutter 3.47+) : migration vers
    `material_ui` à faire un jour, en une fois.
16. **`.env` lu depuis le dossier courant** (`config.py`, `env_file=".env"`) :
    lancé depuis un autre dossier, le serveur démarre sans configuration.
17. **`docker-compose.yml`** : mot de passe Postgres « password » en clair et
    port 5432 ouvert (acceptable en développement seulement).
18. **Adresse serveur par défaut `localhost`** : sur téléphone, passer
    `--dart-define=API_BASE_URL=…`.
19. **CORS `allow_credentials=True`** inutile avec un jeton Bearer.
20. **Fichiers qui traînent à la racine** : `analyze_output.txt`,
    `pubget_out.txt`, `yolov8s-seg.pt`, et `design/directions/` non suivi par git.

---

## ✅ Ce qui est solide
- Clean Architecture respectée (couches, injection de dépendances, Strategy pour
  le détecteur, composition en un seul endroit).
- Validation des formulaires identique dans l'app et sur le serveur, codes
  d'erreur partagés et testés.
- Aucun secret dans git ; CORS strict en production.

---

## Décisions de l'utilisateur (7 décembre 2026)
- Ordre de traitement : **1** (sauvegarde), puis **3** (photo), puis **5**
  (analyse non bloquante).
- Android / iOS (point 2) et IA des dégâts (point 4) : plus tard, avec EGM.
- **Téléphone** : afficher « 06 12 34 56 78 » avec le 0 ; enregistrer côté
  serveur au format international E.164 `+212612345678` (compatible Firebase SMS).
- **Mot de passe** : longueur minimale seulement (plus de règle lettre +
  chiffre), mais refuser les mots de passe trop courants (123456789, azerty123…).
- Dépôt GitHub **privé** ; jamais de modèle IA ni de secrets dans git.
- **Colonne téléphone en base** : pas maintenant. Elle sera ajoutée avec
  Firebase (Phase 2), qui fournira le numéro déjà vérifié par SMS.
- **Sauvegarde du modèle** : `best.pt` est dans la release privée
  `modele-parts-v2` du dépôt (sha256 `55eebcf9…44df32`).
