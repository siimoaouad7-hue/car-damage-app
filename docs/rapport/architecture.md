# MaScan — Architecture et résultats (support pour le rapport de PFE)

État au 9 décembre 2026. Les chiffres du modèle de dégâts viennent de
`ml/models/degats/run_v1/evaluation.json` (modèle 640 px, retenu).

---

## 1. Le produit en une phrase
MaScan est une application mobile grand public, lancée au Maroc : l'utilisateur
photographie sa voiture abîmée et obtient une **estimation indicative** du coût de
réparation en dirhams, avec des pièces neuves ou d'occasion, un assistant qui
explique l'estimation, et un annuaire de garagistes vérifiés.

## 2. Vue d'ensemble

```mermaid
flowchart LR
  subgraph Phone["Téléphone (Flutter : Android, iOS ; Web pour les tests)"]
    UI["Écrans<br/>(Bloc / Cubit)"] --> UC["Use cases"]
    UC --> REPO["Repositories<br/>(interfaces)"]
    REPO --> DS["Datasources<br/>Dio, Firebase SDK"]
  end

  DS -- "1. e-mail / Google" --> FB["Firebase Authentication<br/>(Google)"]
  FB -- "jeton signé (ID token)" --> DS
  DS -- "2. HTTPS + Bearer jeton" --> API

  subgraph Server["Serveur FastAPI (Python)"]
    API["Routes /api/v1"] --> SUC["Use cases (domain)"]
    SUC --> IFACE["Interfaces du domain"]
    IFACE --> INFRA["Infrastructure"]
  end

  INFRA -- "vérifie la signature<br/>(certificats publics)" --> FB
  INFRA --> YOLO["YOLOv8-seg<br/>pièces (+ dégâts)"]
  INFRA --> DB[("SQLite / PostgreSQL<br/>SQLAlchemy + Alembic")]
  INFRA --> CLD["Cloudinary<br/>photos sans GPS"]
  INFRA --> CL["API Claude<br/>assistant"]
```

Deux principes structurent tout le projet :
1. **Le serveur ne fait jamais confiance à l'app.** Chaque requête porte un jeton
   Firebase que le serveur vérifie lui-même ; le rôle (client, garagiste, admin) est
   stocké et décidé par le serveur.
2. **Clean Architecture + SOLID des deux côtés** : les dépendances pointent vers le
   domaine, qui ne connaît ni Flutter, ni FastAPI, ni Firebase, ni YOLO.

## 3. Application mobile (Flutter)

### 3.1 Couches
```
lib/
├── core/            design system (MsColors, MsTheme), injection get_it, réseau Dio,
│                    routeur go_router, erreurs (Failure), session Firebase
├── features/<nom>/
│   ├── domain/      entités, interfaces de repository, use cases (Dart pur)
│   ├── data/        datasources (Dio, Firebase), DTO JSON, implémentations
│   └── presentation/ Bloc/Cubit, pages, widgets
└── l10n/            traductions fr / ar / en (ARB, gen-l10n)
```
Features : `splash`, `onboarding`, `auth`, `home`, `capture`, `estimation`, `chat`,
`history`, `garages`, `settings`, `credits`.

### 3.2 Règles appliquées
| Règle | Comment | Pourquoi |
|---|---|---|
| Un Bloc ne dépend que d'use cases | `AuthBloc(loginUser, registerUser, …)` | Les écrans ignorent Dio et Firebase : on peut changer de fournisseur sans toucher l'interface. |
| Injection par constructeur + get_it | `core/di/injection.dart`, seul endroit qui instancie | Tests avec de faux repositories, pas de singletons cachés. |
| Erreurs typées | `Failure` (réseau, session, conflit, plafond…) traduite par `failure_message.dart` | Un message clair et traduit pour chaque cas, jamais une trace technique. |
| Aucun texte en dur | `AppLocalizations` (fr, ar, en) | Arabe de droite à gauche géré avec `EdgeInsetsDirectional`, `start/end`. |
| Design centralisé | `ms_colors.dart`, `ms_theme.dart` | Charte noir et or appliquée partout, aucune couleur dans les pages. |

### 3.3 Authentification
`FirebaseAuthDataSource` implémente `AuthSession` (est-ce connecté ? quel jeton ?).
Le routeur écoute cette session : connexion, déconnexion et e-mail confirmé
redirigent automatiquement. L'intercepteur Dio ajoute un jeton frais à chaque requête
et déconnecte proprement si le serveur répond 401.

## 4. Serveur (FastAPI)

### 4.1 Couches
```
app/
├── domain/
│   ├── entities/        User, Part, Estimation, DetectedDamage… (dataclasses)
│   ├── repositories/    interfaces (ABC)
│   ├── services/        DamageDetector, ImageStorage, ChatAssistant, TokenVerifier
│   └── use_cases/       toute la logique métier
├── infrastructure/      SQL (SQLAlchemy), YOLO, Mock, Cloudinary, Claude, Firebase
├── api/v1/              routes (reçoivent, appellent un use case, répondent), schémas Pydantic
└── core/                configuration, base de données, conteneur de services
```

### 4.2 Patrons de conception
| Patron | Où | Pourquoi |
|---|---|---|
| Repository | `AbstractUserRepository` → `SqlUserRepository` | La logique métier ne dépend pas de SQL ; tests en mémoire (`tests/fakes.py`). |
| Strategy | `DamageDetector` → `YoloDamageDetector` / `MockDamageDetector` | Développer sans GPU, tester sans modèle, même interface. |
| Injection de dépendances | `api/v1/dependencies.py` (Depends) | Chaque requête reçoit des use cases déjà assemblés. |
| Singleton applicatif | `core/container.py` : modèle YOLO chargé une fois au démarrage | Le modèle pèse plusieurs centaines de Mo : on ne le recharge jamais par requête. |

### 4.3 Parcours d'une analyse
1. L'app envoie la photo (réduite à 2048 px maximum).
2. `AnalyzeDamageUseCase` vérifie la taille et le vrai format (signature des octets).
3. YOLO détecte les pièces, dans un thread séparé pour ne pas bloquer le serveur.
4. Filtres de fiabilité (`keep_reliable`) : confiance ≥ 70 %, une seule détection par
   zone (recouvrement > 80 %), pièces coupées par le bord ignorées sauf gros plan.
5. Côté gauche / droit déduit de la position, prix neuf et occasion lus dans le
   catalogue, totaux calculés.
6. La photo est stockée **sans métadonnées ni position GPS**, puis l'estimation est
   enregistrée. Si rien n'est fiable : « reprenez la photo », et rien n'est stocké.

### 4.4 Sécurité et vie privée
- Jeton Firebase vérifié à chaque requête (signature, audience, émetteur), e-mail
  confirmé exigé.
- Rôles côté serveur : l'app peut seulement choisir « client » ou « garagiste » ; un
  garagiste démarre « en attente » jusqu'à la validation d'un admin.
- Assistant : l'app n'envoie que l'identifiant de l'estimation ; le serveur écrit
  lui-même le contexte (pas d'injection de consignes) ; plafond de 30 messages par jour.
- Suppression du compte : effacement de toutes les données et photos (loi 09-08,
  exigence de Google Play et de l'App Store).
- Migrations de la base versionnées avec Alembic.

## 5. Choix techniques et raisons
| Choix | Alternative écartée | Raison |
|---|---|---|
| Flutter | Natif Kotlin + Swift | Un seul code pour Android et iOS ; arabe RTL bien géré. |
| flutter_bloc | Provider, Riverpod | États explicites et testables, séparation nette écran / logique. |
| FastAPI | Django, Node.js | Python, comme YOLO ; asynchrone ; validation Pydantic ; documentation automatique. |
| YOLOv8-seg (Ultralytics) | Mask R-CNN, détection seule | Rapide sur CPU et GPU, masques précis, entraînement simple. Licence AGPL à trancher (voir `docs/juridique/`). |
| Firebase Authentication | JWT maison | Vérification d'e-mail, mot de passe oublié, Google, protection contre les essais répétés, sans stocker de mots de passe. |
| SQLAlchemy async + Alembic | ORM synchrone | Le serveur reste disponible pendant les accès à la base ; schéma versionné. |
| Cloudinary | Disque du serveur | Stockage durable et CDN ; `LocalImageStorage` pour le développement. |
| API Claude | Modèle local | Qualité des réponses en français, arabe et anglais, sans GPU dédié. |

## 6. Modèles d'intelligence artificielle

### 6.1 Modèle des pièces (utilisé aujourd'hui)
YOLOv8s-seg entraîné sur `carparts-seg` (environ 6 000 images, 19 pièces) :
environ **85 % de mAP50** sur sa base de validation.

### 6.2 Modèle des dégâts (`run_v1`, 640 px, retenu)
- Architecture : YOLOv8s-seg pré-entraîné COCO, 100 époques, images 640 px, lot de 8.
- Données : 4 bases sous licence libre (≈ 2 400 photos, 6 types) + 190 photos de
  voitures intactes (Open Images), découpage 70 / 15 / 15, test utilisé **une seule
  fois** à la fin.

**Résultats sur le jeu de test (masques)**

| Dégât | Précision | Rappel | mAP50 |
|---|---|---|---|
| Enfoncement (`dent`) | 0,50 | 0,24 | 0,24 |
| Rayure (`scratch`) | 0,47 | 0,08 | 0,09 |
| Fissure (`crack`) | 0,46 | 0,09 | 0,08 |
| Verre éclaté (`glass_shatter`) | 0,74 | 0,69 | 0,76 |
| Phare / feu cassé (`lamp_broken`) | 0,71 | 0,64 | 0,61 |
| Pneu à plat (`tire_flat`) | 0,95 | 1,00 | 1,00 |
| **Moyenne** | | | **0,46** (boîtes : 0,49) |

**Seuil de décision** choisi sur la validation : confiance 0,685, qui donne une
précision moyenne de **0,85** (cible atteinte) mais un rappel moyen de **0,36**
(cible : 0,70, non atteinte). À ce seuil, **aucune fausse alerte** sur les 28 photos
de voitures intactes du test (4 photos sur 28 à un seuil de 0,25).

**Lecture des résultats**
- Les dégâts « francs » (verre, phares, pneus) sont bien reconnus.
- Les dégâts fins (rayures, fissures, petits enfoncements) sont mal retrouvés : peu
  d'exemples (67 fissures seulement), dégâts petits par rapport à l'image, reflets.
- Le modèle est **prudent** : quand il signale un dégât, il a raison dans 85 % des
  cas, mais il en oublie beaucoup. C'est le choix voulu (une fausse alerte coûte plus
  cher en confiance qu'un oubli que l'utilisateur peut signaler).
- Essai en 1024 px (meilleure finesse pour les petits dégâts) : comparaison en cours
  sur la validation ; à compléter.

### 6.3 Limites et suite
1. Pas encore de photos marocaines : collecte prévue au garage d'Oujda
   (`docs/data/guide-collecte-oujda.md`), d'abord comme jeu de test.
2. Gravité déduite de la confiance du modèle : règle provisoire, à remplacer par la
   surface du dégât sur la pièce.
3. Prix : catalogue moyen par pièce ; main-d'œuvre et peinture à valider avec un
   carrossier.
4. Le modèle des dégâts n'est pas encore branché au serveur : il le sera quand il
   atteindra les cibles.

## 7. Qualité et tests
- Serveur : **127 tests** (pytest) : use cases avec faux repositories, routes,
  vérification des jetons, migrations, suppression de compte, double appui,
  cas limites du prix, des filtres de détection et des rôles.
- App : **154 tests** (flutter_test) : blocs, use cases, écrans en français et en arabe.
- `flutter analyze` : aucune erreur ni avertissement.
- Les tests tournent sur CPU, sans modèle ni réseau.

## 8. Données et conformité
- Licences des bases et crédits : `docs/data/LICENCES.md`, page « Crédits » de l'app.
- CGU et politique de confidentialité (brouillons) : `docs/juridique/`.
- Loi 09-08 : déclaration CNDP à faire ; transferts hors du Maroc (Google, Cloudinary,
  Anthropic) déclarés dans la politique de confidentialité.
