# Brancher Firebase (à faire une fois, avec ton compte)

Le code est prêt sur la branche `claude/etape2-firebase`. Il manque seulement le
fichier de configuration de l'app, que seul ton compte Google peut générer.
Aucune clé secrète n'est demandée : la configuration de l'app est publique par
nature, et le serveur vérifie les jetons avec les certificats publics de Google.

## 1. Outils (une seule fois)
```powershell
npm install -g firebase-tools
dart pub global activate flutterfire_cli
```
(`dart` est dans `C:\Users\ASUS ROG G17\.puro\envs\stable\flutter\bin\`.)

## 2. Connexion et configuration
```powershell
firebase login
```
```powershell
cd "C:\Users\ASUS ROG G17\car-damage-app\mobile"; flutterfire configure --project=mascan-b1549 --platforms=web,android,ios
```
Cette commande remplace `mobile/lib/firebase_options.dart` (aujourd'hui un bouchon
qui bloque le démarrage) et ajoute les fichiers Android / iOS.

## 3. Console Firebase (Authentication → Paramètres)
- **Domaines autorisés** : `localhost` doit y être (il l'est par défaut) pour tester
  Google dans le navigateur.
- **Règles de mot de passe** (facultatif) : 8 caractères minimum, comme avant.
- **Modèles d'e-mails** : langue française pour les liens de vérification et de
  réinitialisation.

## 4. Ce qui se passe ensuite
- Au premier lancement du serveur sur cette branche, la base passe en version 0003 :
  la colonne des mots de passe disparaît. Les anciens comptes sont retrouvés par
  leur e-mail à leur première connexion Firebase (il faut recréer le mot de passe
  avec « Mot de passe oublié » ou se connecter avec Google).
- Le serveur n'accepte que des e-mails confirmés et décide seul du rôle
  (client, garagiste en attente, garagiste, admin).

## Plus tard : clé de compte de service
Seule la suppression de compte (étape 4) en aura besoin. Elle se télécharge dans
la console (Paramètres du projet → Comptes de service), se range hors du dépôt
(par exemple `C:\Users\ASUS ROG G17\secrets\mascan-sa.json`) et ne se colle
jamais dans le chat. On en reparlera à ce moment-là.
