# Plan du nouveau design (étape 3)

Référence : `design/mascan_demo.html` (26 écrans) et `design/design-handoff.md`.
Ce plan dit ce qui existe déjà, ce qui est nouveau, et dans quel ordre le faire.
Rien n'est encore codé. Les espaces garagiste et admin passent d'abord par EGM
(voir `docs/questions.md`).

## 1. Ce qui change partout
- **Charte** : déjà proche (noir, or, gris `#716E67`, Manrope + IBM Plex Sans Arabic).
  À ajuster dans `core/design_system/` seulement : cartes à 16 de rayon, champs de
  48 de haut à 12 de rayon, ombre unique, chiffres tabulaires pour les montants.
- **Écrans sombres** : seulement l'intro (1) et la bienvenue (2). Le scanner et
  l'analyse, sombres aujourd'hui, deviennent clairs.
- **Barre du bas client** : 5 onglets (ajout de *Profil*, qui remplace la feuille
  Réglages d'aujourd'hui).
- **Transitions** : glissement latéral de 250 ms ; tout coupé si « réduire les
  animations » est actif (déjà géré pour les cascades).

## 2. Les 26 écrans
| N° | Écran | État aujourd'hui | Travail | Serveur |
|---|---|---|---|---|
| 1 | Intro animée | Existe (`splash`) | Adapter la chorégraphie de 5 s, garder « déjà vue » | — |
| 2 | Bienvenue | Existe (`onboarding`) | Ajouter le choix *particulier / garagiste* | Existe (type de compte) |
| 3 | Inscription | Existe | Adapter ; logo « G » officiel | — |
| 4 | Lecture des CGU | **Nouveau** | Écran de texte défilable (brouillons de `docs/juridique/`) | — |
| 5 | Accord après Google | **Nouveau** | Case CGU obligatoire | **Nouveau** : date + version acceptées |
| 6 | Connexion | Existe | Adapter | — |
| 7 | Vérification e-mail | Existe | Ajouter « J'ai confirmé » | — |
| 8 | Accueil client | Existe | Refaire : véhicule, carte diagnostic, derniers scans | Véhicule : voir question |
| 9 | Scanner | Existe (sombre) | Passer en clair | — |
| 10 | Analyse | Existe (sombre) | Passer en clair, squelettes de chargement | — |
| 11 | Estimation | Existe | Adapter ; libellés du sélecteur : voir question | Selon la question |
| 12 | Signaler une erreur | Existe (feuille simple) | Refaire : jusqu'à 5 points, 3 cases, consentement | Ajouter points + catégories |
| 13 | Garagistes | Existe (liste) | Ajouter une vraie carte d'Oujda | Garages réels après l'espace garagiste |
| 14 | Fiche garage | Existe | Adapter ; bouton « Demander un devis » | **Nouveau** : demandes de devis |
| 15 | Assistant | Existe | Adapter | Existe (Ollama / Claude) |
| 16 | Mes scans | Existe | États liste / vide / erreur | Existe |
| 17 | Profil | Existe en partie (feuille Réglages) | Écran complet, langue, liens légaux, suppression | Existe |
| 18 | Inscription du garage | **Nouveau** | ICE, RC, carte, téléphone, horaires, 3 photos | **Nouveau** |
| 19 | En attente | **Nouveau** | Suivi du dossier | **Nouveau** |
| 20 | Refusé avec motif | **Nouveau** | Motif + corriger | **Nouveau** |
| 21 | Tableau de bord garagiste | **Nouveau** | Demandes reçues | **Nouveau** |
| 22 | Détail d'une demande | **Nouveau** | Prix + délai | **Nouveau** |
| 23 | Ma fiche garage | **Nouveau** | Modifier infos et photos | **Nouveau** |
| 24 | Garages à vérifier (admin) | **Nouveau** | File de contrôle | **Nouveau** |
| 25 | Vérification d'un garage | **Nouveau** | Valider / refuser avec motif | **Nouveau** |
| 26 | Signalements « Ce n'est pas correct » | **Nouveau** | Voir, corriger l'étiquette, ignorer | Signalements existent ; correction **nouvelle** |

Bilan : 15 écrans existent et sont à adapter, 11 sont nouveaux (2 communs,
6 garagiste, 3 admin).

## 3. Ordre proposé
1. **Socle** : ajustements du design system, barre du bas à 5 onglets, transitions.
2. **Commun** (1 à 7), avec les écrans nouveaux 4 et 5 et l'enregistrement de
   l'accord CGU côté serveur.
3. **Client** (8 à 17) : l'app existante dans la nouvelle forme ; écran 14 sans
   « Demander un devis » tant que l'espace garagiste n'existe pas (pas de bouton
   qui ne marche pas).
4. **Garagiste** (18 à 23), après EGM : serveur d'abord (garages, photos, statut,
   demandes de devis), puis écrans. Le bouton « Demander un devis » (14) arrive ici.
5. **Admin** (24 à 26), après EGM : validation des garages, puis signalements.

Chaque bloc : sa branche, ses tests, captures téléphone et PC, et ton accord avant
la fusion.
