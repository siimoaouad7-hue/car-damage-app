# AutoScan

Application mobile qui estime le prix de réparation d'une voiture à partir d'une
photo, en dirhams (MAD), pour le marché marocain.

## Fonctionnalités

| Fonctionnalité | État |
|---|---|
| Page d'accueil animée (plateau tournant de showroom) | ✅ |
| Inscription et connexion par email + mot de passe | ✅ |
| Validation stricte des formulaires (app et serveur) | ✅ |
| Photo depuis l'appareil photo ou la galerie, envoi au serveur | ✅ |
| Détection des pièces de carrosserie sur la photo (IA) | ✅ |
| Estimation en MAD : pièces neuves ou bonne occasion | ✅ |
| Assistant (chat) qui connaît l'estimation et conseille l'utilisateur | ✅ |
| Historique des estimations | ✅ |
| Trois langues : français, arabe (droite à gauche), anglais | ✅ |
| Thème clair et thème sombre | ✅ |
| Détection des **dégâts** (et pas seulement des pièces) | en cours |
| Inscription par téléphone avec code SMS (Firebase) | en cours |
| Applications Android et iOS (aujourd'hui : version web de test) | en cours |
| Profil utilisateur | en cours |

## Technologies

- **Application** : Flutter (Dart), flutter_bloc, go_router, Dio, get_it
- **Serveur** : FastAPI (Python), SQLAlchemy async, SQLite en développement / PostgreSQL
- **IA de vision** : YOLOv8 segmentation (Ultralytics), entraîné sur des pièces de carrosserie
- **Assistant** : API Claude (Anthropic)
- **Images** : Cloudinary (stockage local en développement)
- **Authentification** : jeton JWT aujourd'hui ; Firebase Authentication (email vérifié + SMS) en cours
- **Architecture** : Clean Architecture (domain / data / presentation), principes SOLID

## Installation et lancement (Windows)

### Prérequis
- Python 3.12 ou plus récent
- Flutter (canal stable)
- Git

### 1. Récupérer le projet
```powershell
git clone https://github.com/siimoaouad7-hue/car-damage-app.git
cd car-damage-app
```

### 2. Serveur (backend)
```powershell
cd backend
python -m venv .venv
.venv\Scripts\python.exe -m pip install -r requirements-dev.txt
copy .env.example .env
```
Ouvrez ensuite `backend\.env` et remplissez vos propres valeurs (clé secrète, clés
d'API). Ce fichier ne doit jamais être envoyé sur GitHub. Sans clé Claude ni clé
Cloudinary, le serveur utilise un assistant de démonstration et un stockage local.

### 3. Modèle IA
Le fichier du modèle n'est pas dans le dépôt (trop lourd). Il est dans la
release privée `modele-parts-v2` ; pour le récupérer (GitHub CLI connecté) :
```powershell
gh release download modele-parts-v2 -p best.pt -D ml/models/parts/run_v2/weights
```
Il doit se trouver ici : `ml/models/parts/run_v2/weights/best.pt`.
Sans ce fichier, le serveur démarre avec un détecteur de démonstration.
Pour entraîner votre propre modèle : voir [ml/README.md](ml/README.md).

### 4. Application
```powershell
cd mobile
flutter pub get
```

### 5. Tout lancer
Depuis la racine du projet :
```powershell
.\start_autoscan.bat -Rebuild
```
Le script démarre le serveur (http://127.0.0.1:8000), construit l'application web
et l'ouvre dans le navigateur (http://localhost:8765). Sans `-Rebuild`, il
réutilise la dernière version construite.

Pour un serveur à une autre adresse (par exemple sur téléphone) :
```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/v1
```

### Tests
```powershell
cd backend; .venv\Scripts\python.exe -m pytest
cd ..\mobile; flutter test
```

## Structure du projet

```
backend/   Serveur FastAPI : domain (règles métier), infrastructure (SQL, YOLO, Claude), api (routes)
mobile/    Application Flutter : core (design system, réseau, routes) et features (auth, estimation, chat, historique)
ml/        Scripts d'entraînement du modèle YOLOv8 (les données et les poids ne sont pas versionnés)
scripts/   Script de lancement local
docs/      Documentation (revue du projet)
design/    Maquettes de référence
```

## Captures d'écran

| Accueil | Connexion | Estimation | Résultat | Assistant |
|---|---|---|---|---|
| *(à venir)* | *(à venir)* | *(à venir)* | *(à venir)* | *(à venir)* |

## Auteur

**Mohammed AOUAD** — étudiant ingénieur en intelligence artificielle à l'EHEIM
[linkedin.com/in/mohammed-aouad-ia](https://www.linkedin.com/in/mohammed-aouad-ia)
