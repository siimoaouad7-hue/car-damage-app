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
- Authentification : Firebase Authentication (vérification email + OTP SMS).
  Le mobile s'authentifie avec Firebase ; le backend vérifie le Firebase ID token
  (firebase-admin) et crée/retrouve l'utilisateur dans sa base.
  Ce choix est caché derrière l'interface AuthRepository : on doit pouvoir le remplacer
  sans toucher aux écrans ni aux use cases.
- Langues : flutter_localizations + gen-l10n, fichiers ARB dans mobile/lib/l10n/
  (app_fr.arb, app_ar.arb, app_en.arb). Français = langue de secours.
- Arabe = RTL : ne jamais utiliser left/right en dur. Utiliser EdgeInsetsDirectional,
  AlignmentDirectional, start/end, pour que l'écran se retourne automatiquement.
- Polices (fichiers locaux dans mobile/assets/fonts/) : Inter (texte : 400/500/600), Inter Tight (titres : 300/400/500), IBM Plex Sans Arabic (arabe : 400/500/600). Poppins et Cairo ne sont plus utilisées.
- Montants : toujours formatés en MAD avec intl (NumberFormat), jamais en dur.

## 3. Design (VALIDÉ — référence : design/welcome_reference.html)
Le prototype HTML validé est dans design/welcome_reference.html : lis-le pour les valeurs
exactes (couleurs, tailles, durées, textes FR/AR/EN). Reproduis-le fidèlement en Flutter.

- Style : constructeur automobile haut de gamme (Porsche, BMW, Mercedes) : épuré, précis,
  beaucoup d'espace, typographie fine, AUCUNE photo de voiture, AUCUN dessin façon dessin animé.
- Palette retenue : « Platine et bordeaux ». Thème CLAIR par défaut, thème sombre disponible.
  | Rôle        | Clair    | Sombre   |
  |-------------|----------|----------|
  | fond        | #EEEAE6  | #18161A  |
  | texte       | #241418  | #F1ECE8  |
  | texte doux  | #645659  | #A69EA0  |
  | secondaire  | #3E2A2F  | #D3CCCD  |
  | ligne       | #DDD5CF  | #2A262B  |
  | anneau      | #D3C9C2  | #332E34  |
  | tracé fort  | #241418  | #EBE5E1  |
  | tracé doux  | #8A7D7F  | #8A8285  |
  | accent      | #7A1F33  | #D08E9C  |
  | bouton fond | #7A1F33  | #F1ECE8  |
  | bouton texte| #FFFFFF  | #18161A  |
  | panneau     | #FFFFFF  | #1F1C21  |
  | sélection   | #E6E0DB  | #2B272D  |
  Le rouge vif reste réservé aux erreurs et à l'affichage des dégâts (écran d'estimation).
- Boutons : principal en forme de pilule (rayon 999), hauteur 54 ; secondaire texte seul.
- Typo : titres Inter Tight 30 px poids 400, interlettrage -0,02em ; surtitre 11 px majuscules
  interlettrage 0,22em ; texte 15 px interligne 1,6. En arabe : IBM Plex Sans Arabic,
  interlettrage 0 (jamais d'espacement de lettres en arabe), interligne 1,4.
- Page d'accueil (feature splash) :
  - Plateau tournant de showroom : 2 cercles fins, cadran gradué (60 graduations + 4 repères
    accent) qui tourne en 90 s, voiture vue de dessus (tracé fin) qui se dessine en 1,8 s puis
    tourne lentement sur elle-même en 40 s. Léger reflet de lumière en haut à gauche.
  - Textes en fondu montant (décalés de 150 ms, à partir de 1,2 s).
  - Menu « ⋯ » en haut à droite : Langue (Français / العربية / English) et Apparence
    (Sombre / Clair), choix mémorisés.
- Textes de l'accueil : niveau marque, sobres. NE PAS parler d'IA, de dégâts, de prix, de
  dirhams ni de neuf/occasion sur l'accueil (ces détails viennent dans les écrans suivants).
  FR : « EXPERTISE AUTOMOBILE » / « Une expertise d'exception pour votre véhicule. » /
  « Une évaluation rigoureuse et transparente, où que vous soyez au Maroc. » /
  boutons « Commencer » et « Se connecter ». AR et EN : voir le fichier de référence.
- Animations : douces, jamais fatigantes ; respecter MediaQuery.disableAnimations.
- AUCUNE couleur, taille ou durée en dur dans une page : tout vient de core/design_system/.

## 4. Architecture : Clean Architecture + SOLID
Règle d'or : les dépendances pointent vers le domain. Le domain ne connaît ni Flutter,
ni FastAPI, ni SQLAlchemy, ni Firebase, ni YOLO, ni Cloudinary.

### Mobile (mobile/lib/)
- core/design_system/ : AppColors, AppTextStyles, AppSpacing, AppDurations, AppTheme, widgets/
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
