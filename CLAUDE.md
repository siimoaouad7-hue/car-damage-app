# Car Damage App — Règles du projet

Réponds toujours en français. Explique brièvement le POURQUOI de chaque choix technique.

## 1. Le produit
Application mobile grand public, lancée au Maroc : l'utilisateur photographie sa voiture
endommagée et obtient une estimation du coût de réparation.

Parcours utilisateur :
1. Page d'accueil animée (univers automobile + IA) -> « Commencer » / « J'ai déjà un compte »
2. Inscription au choix :
   - email + mot de passe -> email de vérification (lien) -> compte activé
   - numéro de téléphone -> code SMS (OTP) à saisir -> compte activé
3. Accueil connecté : prendre une photo (caméra) OU importer depuis la galerie
4. Analyse IA (YOLO) -> estimation du coût de réparation en dirhams (MAD)
   avec choix : pièces neuves OU bonne occasion
5. Chatbot assistant qui connaît l'estimation et conseille l'utilisateur
6. Historique des estimations, profil, choix de la langue

Langues : français, arabe, anglais (d'autres pourront être ajoutées).
Cible finale : téléphone (Android / iOS). Flutter Web sert seulement à tester.

## 2. Choix techniques
- Flutter (installé via Puro) — chemin complet :
  `C:\Users\ASUS ROG G17\.puro\envs\stable\flutter\bin\flutter.bat`
  Toujours utiliser ce chemin dans les commandes shell.
- Mobile : Flutter, flutter_bloc, go_router, Dio, get_it
- Backend : FastAPI, SQLAlchemy async, YOLOv8 (ultralytics), Cloudinary, API Claude (chat)
- Authentification : Firebase Authentication (e-mail vérifié + Google).
  Le mobile s'authentifie avec Firebase ; le backend vérifie le Firebase ID token
  (google-auth, clés publiques de Google) et crée/retrouve l'utilisateur dans sa base.
  Ce choix est caché derrière l'interface AuthRepository : on doit pouvoir le remplacer
  sans toucher aux écrans ni aux use cases.
- Langues : flutter_localizations + gen-l10n, fichiers ARB dans mobile/lib/l10n/
  (app_fr.arb, app_ar.arb, app_en.arb). Français = langue de secours.
- Arabe = RTL : ne jamais utiliser left/right en dur. Utiliser EdgeInsetsDirectional,
  AlignmentDirectional, start/end, pour que l'écran se retourne automatiquement.
- Polices (fichiers locaux dans mobile/assets/fonts/) : Manrope (latin, licence OFL) et
  IBM Plex Sans Arabic (arabe), poids 400/500/600.
- Montants : toujours formatés en MAD avec intl (NumberFormat), jamais en dur.

## 3. Design (VALIDÉ le 7 décembre 2026 — charte « MaScan » noir et or)
Nom visible de l'app : **MaScan** (le dépôt garde son nom ; lancement local : start_mascan.bat).

- Thème : un seul fichier central `core/design_system/ms_theme.dart` (tailles, rayons,
  durées, styles de texte, ThemeData) + la classe de couleurs `ms_colors.dart` (MsColors).
  | Rôle                          | Couleur  |
  |-------------------------------|----------|
  | noir                          | #0B0B0C  |
  | or (accent sur fond sombre)   | #D4AF37  |
  | or foncé (texte sur fond clair)| #8A6D1A |
  | fond clair                    | #F6F6F4  |
  | cartes                        | #FFFFFF  |
  | texte secondaire              | #55534E  |
  | texte discret                 | #77746D  |
  | bordures                      | noir à 9 % |
  | vert « ouvert »               | #1E7A4C  |
  | rouge « dégât » / fond        | #9A2C14 / #FBE7E1 |
- Polices : Manrope (latin) + IBM Plex Sans Arabic (arabe), poids 400 / 500 / 600.
  Jamais d'espacement de lettres en arabe.
- Boutons en pilule de 54 de haut. Cartes arrondies de 18 à 24.
- Écrans SOMBRES : intro, scanner, analyse. Écrans CLAIRS : tout le reste.
  Pas de choix clair / sombre pour l'utilisateur ; seul le choix de la langue reste.
- Signature : le widget « 4 coins de cadrage or » (GoldCorners) pour le logo, le scan et
  l'estimation. Ligne or qui balaie (ScanLine) pour les scans.
- Écrans clairs : les blocs apparaissent en cascade (fondu + léger glissement vers le haut).
- Photos autorisées : mobile/assets/images/ (intro-atelier, bienvenue-mecanicien,
  garage-entree, degat-parechoc). Logos de marques masqués.
- Animations douces ; si « réduire les animations » est activé, tout s'affiche sans animation.
- AUCUNE couleur, taille ou durée en dur dans une page : tout vient de core/design_system/.

### Parcours (écrans dans l'ordre)
1. Intro (sombre) — 2. Bienvenue — 3. Inscription / connexion — 4. Vérification e-mail
(branchée avec Firebase) — 5. Accueil + barre Accueil / Mes scans / Garagistes / Assistant —
6. Scanner (sombre) — 7. Analyse (sombre) — 8. Estimation — 9. Garagistes —
10. Fiche garage — 11. Assistant.
Données pas encore fournies par le serveur : garagistes (exemples fictifs derrière
GarageRepository), mode « Essayer sans compte » (compte demandé avant l'analyse),
indicateurs Distance / Netteté (conseils fixes), micro (bientôt).

## 4. Architecture : Clean Architecture + SOLID
Règle d'or : les dépendances pointent vers le domain. Le domain ne connaît ni Flutter,
ni FastAPI, ni SQLAlchemy, ni Firebase, ni YOLO, ni Cloudinary.

### Mobile (mobile/lib/)
- core/design_system/ : MsColors (ms_colors.dart), ms_theme.dart (MsSize, MsDurations, MsText, MsTheme, MsImages), widgets/ms/
- core/di/ : injection de dépendances get_it (seul endroit où on instancie les services)
- core/network/ : client Dio + intercepteur du token
- core/storage/ : interface + implémentation du stockage sécurisé
- core/router/ : go_router
- core/error/ : Failure et exceptions communes
- l10n/ : fichiers ARB des traductions
- features/<nom>/domain/ : entités, interfaces de repository, use cases
- features/<nom>/data/ : datasources, modèles JSON (DTO), implémentations des repositories
- features/<nom>/presentation/ : bloc, pages, widgets
Features prévues : splash, onboarding, auth, home, capture, estimation, chat, history, profile.

Règles mobile :
- Un Bloc dépend d'use cases, jamais d'un datasource, de Dio ou de Firebase.
- Aucune classe ne crée ses dépendances elle-même : injection via constructeur + get_it.
- Pas de singleton maison ni de classe static pour les services.
- Un seul AuthBloc pour toute l'app, fourni à la racine (main.dart).
- Aucun texte visible en dur : tout passe par AppLocalizations.
- Une page ne dépasse pas ~200 lignes : extraire les widgets dans presentation/widgets/.

### Backend (backend/app/)
- domain/entities/ : entités métier (dataclasses)
- domain/repositories/ : interfaces (ABC) des repositories
- domain/services/ : interfaces DamageDetector, ImageStorage, ChatAssistant, TokenVerifier
- domain/use_cases/ : toute la logique métier
- infrastructure/ : implémentations concrètes (SQL, YOLO, Mock, Cloudinary, Claude, Firebase)
- api/v1/routes/ : reçoivent, appellent un use case, répondent. Aucune logique métier.
- api/v1/schemas/ : modèles Pydantic d'entrée/sortie
- api/v1/dependencies.py : injection de dépendances (Depends), get_current_user
- core/ : config, base de données, sécurité

Règles backend :
- Un use case dépend d'interfaces du domain, jamais d'une classe de infrastructure/.
- Les objets lourds (modèle YOLO) sont créés une seule fois au démarrage.
- Le mode mock est une classe séparée (MockDamageDetector) avec la même interface (Strategy).

## 5. Feuille de route
- [x] Phase 0 — Fondations : design system, 3 langues + RTL, injection de dépendances
- [x] Phase 1 — Page d'accueil animée + onboarding
- [ ] Phase 2 — Inscription Firebase : email vérifié + téléphone OTP
- [ ] Phase 3 — Photo : caméra + galerie + envoi au serveur
- [ ] Phase 4 — Écran d'estimation : neuf / occasion, prix en MAD
- [ ] Phase 5 — Chatbot assistant lié à l'estimation
- [ ] Phase 6 — Historique, profil, choix de la langue
Coche une phase quand elle est terminée et testée.

## 6. Façon de travailler
- Une demande = un seul type de changement (style OU structure OU logique).
- Ne pas modifier le rendu visuel sauf demande explicite.
- Après chaque étape : vérifier que `flutter analyze` ne remonte pas d'erreur.
- À la fin : lister les fichiers créés, modifiés et supprimés.
- Ne jamais lire, afficher ni committer backend/.env ni des clés secrètes.

## 7. Règles de travail (fixées par l'utilisateur le 7 décembre 2026)
1. Ponytail en mode lite : le code le plus simple qui marche, sans code inutile ni fonctionnalité que je n'ai pas demandée. MAIS l'architecture actuelle (couches, design patterns, SOLID) est voulue : garde-la et respecte-la.
2. Avant toute grosse fonctionnalité (chatbot, inscription SMS, estimation), utilise EGM : egm-brainstorm puis egm-draft. On valide la conception ensemble avant de coder.
3. Avant de modifier quoi que ce soit, montre-moi ton plan et attends ma validation. Ne change pas ce qui marche déjà sans me demander.
4. Après chaque modification, lance les tests et vérifie dans le navigateur que rien n'est cassé.
5. Explique-moi en français, simplement, ce que tu as fait et pourquoi.
