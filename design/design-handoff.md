# Cahier de Passation UI/UX — Application Mobile **MaScan** (Flutter)

- **Cible :** Application mobile iOS & Android (`390 × 844 pt` de référence, responsive avec `SafeArea`).
- **Contexte produit :** Diagnostic visuel de dégâts automobiles par IA au Maroc (estimation en `MAD`), mise en relation avec des garagistes vérifiés (Oujda) et assistant conversationnel bilingue Français / Arabe (`LTR` / `RTL`).
- **Architecture fonctionnelle :** 4 modules — **Commun** (1–7), **Espace Client** (8–17), **Espace Garagiste** (18–23), **Espace Admin** (24–26).

---

## 1. Système de Couleurs (Règle stricte 60 / 30 / 10)

Aucune autre couleur ni aucun dégradé coloré n'est autorisé dans l'application.

| Rôle | Token | Code Hex | Usage strict |
| :--- | :--- | :--- | :--- |
| **60 % — Fond sombre** | `bgDark` | `#0B0B0C` | Écrans **1 (Intro)** et **2 (Bienvenue)** uniquement. |
| **60 % — Fond clair** | `bgLight` | `#F6F6F4` | Tous les écrans **3 à 26**. |
| **30 % — Surface carte** | `surface` | `#FFFFFF` | Cartes, champs de saisie, modales, barres de navigation. |
| **30 % — Texte principal** | `textPrimary` | `#0B0B0C` | Titres, libellés principaux, boutons primaires sur fond clair. |
| **30 % — Texte secondaire** | `textSecondary` | `#55534E` | Sous-titres descriptifs, corps de texte secondaire. |
| **30 % — Texte discret** | `textMuted` | `#716E67` | Légendes, métadonnées, sur-titres en majuscules. |
| **30 % — Bordure fine** | `borderSubtle` | `#0B0B0C` à **9 %** (`0x170B0B0C`) | Contours de cartes (`1 px`), séparateurs, champs au repos. |
| **10 % — Or vif** | `goldDarkBg` | `#D4AF37` | **Uniquement** sur `#0B0B0C` ou sur photo (viseur 4 coins, ligne de scan, points d'annotation, logo intro). |
| **10 % — Or foncé** | `goldLightBg` | `#8A6D1A` | **Uniquement** texte/icône doré sur fond clair `#F6F6F4` / `#FFFFFF` (totaux MAD, case cochée, onglet actif). Jamais d'or sur de l'or, jamais de grands aplats dorés. |
| **10 % — Vert validation** | `validGreen` | `#1E7A4C` | **Uniquement** badges « Vérifié » / « Validé », bouton « Valider » Admin et coche de succès. |
| **10 % — Rouge dégâts** | `damageRed` / `damageBg` | `#9A2C14` sur `#FBE7E1` | **Uniquement** zones de dégâts sur photo (contour `1.5 px`), badges « Enfoncement / Refusé » et suppression de compte. Le badge « Nouveau » est en or foncé `#8A6D1A` (jamais en rouge). |
| **Voile photo** | `photoScrim` | Noir `#0B0B0C` (`0 %` → `78 %`) | **Seul dégradé autorisé**, en bas des photos pour garantir la lisibilité du texte blanc superposé. |

---

## 2. Typographie & Support Bilingue (`FR` / `AR`)

- **Polices Google Fonts :**
  - Français : `Manrope` (graisses **`400` Regular**, **`500` Medium**, **`600` SemiBold** uniquement).
  - Arabe : `IBM Plex Sans Arabic` (graisses **`400`**, **`500`**, **`600`**) avec bascule automatique `Directionality(textDirection: TextDirection.rtl)`.
- **Règle des chiffres :** Activer `fontFeatures: [FontFeature.tabularFigures()]` sur tous les montants en `MAD`, numéros `ICE` / `RC`, téléphones et compteurs.

| Style | Taille / Interligne | Graisse | Espacement lettres | Usage |
| :--- | :--- | :--- | :--- | :--- |
| **Titre (`tTitle`)** | `28 sp` / `34 sp` | `600` (SemiBold) | `-0.02 em` (`-0.56`) | Titres principaux d'écran |
| **Sous-titre (`tSubtitle`)** | `17 sp` / `24 sp` | `500` (Medium) | `0` | Titres de cartes, sections, noms de garages |
| **Corps (`tBody`)** | `15 sp` / `22 sp` | `400` (Regular) | `0` | Textes courants, messages, champs |
| **Légende (`tCaption`)** | `13 sp` / `18 sp` | `400` (Regular) | `0` | Sous-infos, dates, distances, aides |
| **Sur-titre (`tKicker`)** | `11 sp` / `16 sp` | `600` (SemiBold) | `+0.08 em` (`+0.88`) | Petits titres en `UPPERCASE` |

---

## 3. Grille, Espacements, Arrondis & Traitement Photo

- **Grille stricte de `8 px` :**
  - Marges latérales de page : `24 px`.
  - Espacements verticaux et internes : `8 px`, `16 px`, `24 px`, `32 px`.
  - Zones tactiles minimales : `44 × 44 px` sur tous les éléments cliquables.
- **Arrondis & Ombres :**
  - Boutons principaux et secondaires : **pilule** (`BorderRadius.circular(999)`), hauteur fixe **`54 px`**.
  - Cartes et conteneurs photo : **`16 px`** (`BorderRadius.circular(16)`), sauf l'intro plein écran (`0 px`).
  - Champs de saisie : **`12 px`** (`BorderRadius.circular(12)`), hauteur **`48 px`**.
  - Ombre carte uniforme : `BoxShadow(color: Color(0x080B0B0C), blurRadius: 10, offset: Offset(0, 2))`.
- **Traitement photo uniforme & Emplacements stricts :**
  - Appliquer un filtre homogène (ton chaud légèrement désaturé, contraste doux `0.96`, léger vignettage radial sombre).
  - **Emplacements autorisés uniquement :**
    1. `intro-atelier` → Écran 1 (Intro) et galerie atelier (Écrans 18, 23, 25).
    2. `bienvenue-mecanicien` → Écran 2 (Bienvenue) et galerie atelier (Écrans 18, 25).
    3. `degat-parechoc` → Écrans 10 (Analyse), 11 (Estimation), 12 (Signalement), 22 (Demande garagiste), 26 (Signalement Admin).
    4. `garage-entree` → Écran 14 (Bannière fiche garage) et galerie atelier (Écrans 18, 23, 25).
  - **Partout ailleurs :** aucune photo, uniquement des icônes fines au trait (`1.8 px`, style Lucide).

---

## 4. Composants Réutilisables & États

1. **Bouton Principal (`MaPrimaryButton`) :** Hauteur `54 px`, pilule, fond `#0B0B0C` + texte `#FFFFFF` sur thème clair (inversé sur thème sombre). État désactivé : `opacity: 0.35`. Retour tactile au toucher : `scale(0.98)` sur `150 ms`.
2. **Bouton Secondaire (`MaSecondaryButton`) :** Hauteur `54 px`, pilule, fond `#FFFFFF`, bordure `1 px` `#0B0B0C` (18 % opacité), texte `#0B0B0C`.
3. **Champ de saisie (`MaTextField`) :** Hauteur `48 px`, rayon `12 px`, fond `#FFFFFF`, bordure `1 px` (`9 %` opacité). Au focus : bordure `#0B0B0C` + halo léger `3 px`. Message d'erreur rouge `#9A2C14` (`12 sp`) affiché sous le champ si invalide.
4. **Carte (`MaCard`) :** Rayon `16 px`, fond `#FFFFFF`, padding `16 px`, bordure `1 px` (`9 %` opacité), séparateurs internes `1 px`.
5. **Case à cocher dorée (`MaGoldCheckbox`) :** Carré `22 × 22 px`, rayon `6 px`. Non cochée : fond `#FFFFFF`, bordure `1.5 px`. Cochée : fond `#8A6D1A` avec coche blanche `#FFFFFF`.
6. **Viseur 4 coins dorés (`MaViewfinderCorners`) :** 4 équerres `22 × 22 px` (`2.5 px` d'épaisseur, couleur `#D4AF37`) positionnées aux 4 angles de la zone photo, avec animation d'inset (`16 px` → `34 px / 28 px`) pendant l'analyse.
7. **Barre de navigation inférieure (`MaBottomNav`) :**
   - **Client (5 onglets) :** *Accueil*, *Scans*, *Garagistes*, *Assistant*, *Profil*.
   - **Garagiste (3 onglets) :** *Demandes*, *Ma fiche*, *Statut*.
   - Élément actif en `#8A6D1A` (SemiBold `600`), inactifs en `#716E67`.
8. **Badges (`MaBadge`) :** Pilule `12 sp SemiBold` — *Validé/Vérifié* (`#1E7A4C` sur fond vert à 10 %), *Dégât/Refusé* (`#9A2C14` sur `#FBE7E1`), *Nouveau* (`#8A6D1A` sur noir à 6 %), *Neutre* (`#55534E` sur noir à 6 %).
9. **États complets d'écran :**
   - **Chargement :** Squelettes gris animés (`#ECECE8` ↔ `#E2E2DD`, `1.4 s` en boucle) sur Écran 10 et listes.
   - **Liste vide :** Icône fine + titre + explication courte + bouton d'action principal (Écran 16).
   - **Erreur :** Badge rouge + message explicite + bouton secondaire « Réessayer » (Écran 16).
   - **Succès :** Coche verte `#1E7A4C` animée + confirmation claire (Écrans 14, 23, 25, 26).

---

## 5. Animations, Transitions & Chorégraphie de l'Intro (5 secondes)

- **Transitions entre écrans :** Glissement latéral horizontal (`250 ms`, courbe `Curves.easeOutCubic`).
- **Micro-interactions :** Réduction d'échelle (`scale: 0.98`, `150 ms`) à l'appui sur boutons et cartes cliquables.
- **Accessibilité mouvement (`MediaQuery.disableAnimations` / `prefers-reduced-motion`) :** Si activé, désactiver toutes les animations et afficher directement l'état final.
- **Persistance de l'intro :** Enregistrer un booléen local (`has_seen_intro = true`). L'intro ne se rejoue pas automatiquement aux ouvertures suivantes (le bouton « Rejouer l'intro » existe seulement dans la démo HTML, pas dans l'app).

### Déroulé seconde par seconde de l'Écran 1 (Intro)
| Temps | Événement visuel |
| :--- | :--- |
| **`0,0 s`** | Écran noir `#0B0B0C` complet. |
| **`0,3 s`** | Les **4 coins dorés (`#D4AF37`)** se dessinent trait par trait (`700 ms`, `CustomPainter` avec `PathMetric`). |
| **`1,0 s`** | La photo **`intro-atelier`** apparaît en fondu à l'intérieur des coins (`opacity: 0 → 1`) avec un zoom continu très lent (`scale: 1.0 → 1.07`, effet Ken Burns sur `4,0 s`). Bouton discret « Passer » visible en haut à droite. |
| **`2,0 s`** | Une fine ligne horizontale dorée (`2 px`, `#D4AF37`) balaie la photo de haut en bas sur `1,2 s`. |
| **`3,0 s`** | Le logo **MaScan** et la phrase *« Votre réparation, estimée en un instant »* apparaissent en fondu montant (`translateY: 8 → 0`, `700 ms`). |
| **`4,0 s`** | Le bouton pilule blanc **« Commencer »** monte doucement en fondu (`700 ms`). |

---

## 6. Cartographie Complète des 26 Écrans

### Partie 1 — Commun (Écrans 1 à 7)
1. **Intro animée :** Photo `intro-atelier` + 4 coins dorés + slogan.
   - *Passer* → Écran **2** | *Commencer* → Écran **2**.
2. **Bienvenue :** Photo `bienvenue-mecanicien` + choix du profil.
   - *Je suis un particulier* → Écran **3** (rôle `client`) | *Je suis un garagiste* → Écran **3** (rôle `garagiste`) | *Déjà inscrit ? Se connecter* → Écran **6**.
3. **Inscription :** Champs Nom, E-mail, Mot de passe, case CGU dorée obligatoire.
   - *Retour* → Écran **2** | *Conditions d'utilisation / Politique de confidentialité* → Écran **4** | *Créer mon compte* (actif uniquement si case cochée) → Écran **7** | *Continuer avec Google* → Écran **5** | *Se connecter* → Écran **6**.
4. **Lecture des Conditions d'utilisation :** Texte légal Maroc (Loi 09-08) défilable.
   - *Retour / Retour à l'inscription* → Écran **3** (ou écran d'origine).
5. **Accord après une connexion Google :** Récapitulatif compte Google + case CGU dorée obligatoire.
   - *Retour* → Écran **3** | *Liens CGU/Confidentialité* → Écran **4** | *Continuer* (actif si coché) → Écran **8** (si particulier) ou Écran **18** (si garagiste).
6. **Connexion :** Champs E-mail, Mot de passe, lien mot de passe oublié.
   - *Retour* → Écran **2** | *Mot de passe oublié ?* → Affiche confirmation d'envoi | *Se connecter* → Écran **8** | *Continuer avec Google* → Écran **5**.
7. **Vérification de l'e-mail :** Affichage de l'adresse saisie + consignes.
   - *J'ai confirmé* → Écran **8** (si particulier) ou Écran **18** (si garagiste) | *Renvoyer l'e-mail* → Confirmation visuelle.

### Partie 2 — Espace Client (Écrans 8 à 17)
8. **Accueil Client :** Véhicule actif (`Dacia Logan`), carte d'action diagnostic, derniers scans, barre de navigation 5 onglets.
   - *Profil (icône haut)* → Écran **17** | *Scanner ma voiture* → Écran **9** | *Tout voir* → Écran **16** | *Carte dernier scan* → Écran **11**.
9. **Scanner :** Cadre de prise de vue avec 4 coins dorés `#D4AF37`.
   - *Retour* → Écran **8** | *Prendre une photo* → Écran **10** | *Galerie* → Écran **10**.
10. **Analyse en cours :** Photo `degat-parechoc`, 4 coins dorés resserrés, ligne de scan dorée, squelettes de chargement.
    - *Transition automatique (`1,8 s`) / Voir le résultat* → Écran **11**.
11. **Estimation :** Photo `degat-parechoc` annotée (coins dorés + zones abîmées entourées en rouge `#9A2C14`), sélecteur **Réparer / Remplacer** (`1 650 MAD` / `2 900 MAD`), détail des pièces.
    - *Retour* → Écran **8** | *Trouver un garagiste* → Écran **13** | *Ce n'est pas correct ?* → Écran **12**.
12. **Signaler une erreur :** Photo `degat-parechoc` interactive (toucher pour poser jusqu'à `5` points dorés), 3 cases à cocher, champ commentaire, case de consentement non cochée par défaut.
    - *Retour* → Écran **11** | *Envoyer le signalement* → Écran **11**.
13. **Garagistes :** Carte d'Oujda avec épingles de prix + liste des garages vérifiés (*Atelier Atlas Carrosserie*, *Garage Al Amal Auto*).
    - *Épingle carte / Carte garage* → Écran **14**.
14. **Fiche garage :** Bannière photo `garage-entree`, badge vert `Vérifié`, horaires, téléphone, services.
    - *Retour* → Écran **13** | *Demander un devis* → Confirmation d'envoi | *Itinéraire* → Ouverture itinéraire / carte Écran **13**.
15. **Assistant :** Fil de discussion bilingue Français (`LTR`) et Arabe (`RTL` avec `IBM Plex Sans Arabic`) sur la réparation du pare-chocs.
    - *Navigation barre inférieure* → Écrans **8, 13, 16, 17**.
16. **Mes scans :** Historique complet avec bascule d'états (*Liste*, *Vide*, *Erreur*).
    - *Carte scan* → Écran **11** | *Lancer un scan (état vide)* → Écran **9**.
17. **Profil :** Informations utilisateur, sélecteur de langue `FR / العربية`, liens légaux, suppression de compte avec confirmation.
    - *Conditions / Confidentialité* → Écran **4** | *Supprimer mon compte → Confirmer* → Écran **2**.

### Partie 3 — Espace Garagiste (Écrans 18 à 23)
18. **Inscription du garage :** Nom, `ICE` (obligatoire), `RC` (facultatif), emplacement sur carte d'Oujda, téléphone, horaires, 3 photos d'atelier.
    - *Retour* → Écran **2** | *Soumettre le dossier* → Écran **19**.
19. **En attente de validation :** Écran de suivi avec récapitulatif `ICE` et `3 / 3` photos reçues.
    - *Une fois validé par l'Admin* → Écran **21** | *Si refusé* → Écran **20**.
20. **Refusé avec motif :** Affichage du motif exact (ex. *« ICE introuvable »*).
    - *Corriger et renvoyer* → Écran **18**.
21. **Tableau de bord Garagiste :** Liste des demandes de devis reçues avec badge or `Nouveau`, barre de navigation 3 onglets.
    - *Carte demande* → Écran **22** | *Ma fiche* → Écran **23** | *Statut* → Écran **19**.
22. **Détail d'une demande :** Photo client `degat-parechoc`, estimation MaScan (`1 650 MAD`), champs *Votre prix (MAD)* et *Délai*.
    - *Retour* → Écran **21** | *Envoyer mon devis au client* → Écran **21**.
23. **Ma fiche garage :** Galerie photos atelier, champs modifiables (nom, horaires, téléphone).
    - *Enregistrer les modifications* → Confirmation verte.

### Partie 4 — Espace Admin (Écrans 24 à 26)
24. **Garages à vérifier :** Liste des ateliers en attente de validation (`ICE`, ville, nombre de photos).
    - *Examiner* → Écran **25** | *Icône drapeau / Voir les signalements IA* → Écran **26**.
25. **Vérification d'un garage :** Fiche `ICE` / `RC` / téléphone, carte, 3 miniatures photos sans décoration, champ *Motif* obligatoire pour refuser.
    - *Retour* → Écran **24** | *Valider* → Active le badge vérifié | *Refuser* (valide la présence d'un motif) → Écran **20**.
26. **Signalements « Ce n'est pas correct » :** Photo annotée avec les points dorés du client, catégorie cochée et commentaire.
    - *Retour* → Écran **24** | *Corriger l'étiquette* → Confirmation verte | *Ignorer* → Écran **24**.
---

## 7. Corrections et règles pour l'implémentation Flutter (validées par Simo)

1. **Photos :** utiliser uniquement les 4 photos de `mobile/assets/images` (pas les liens Unsplash de la démo HTML).
2. **Galeries d'atelier (écrans 18, 23, 25) :** dans l'app, ce sont les **vraies photos envoyées par le garagiste**. Les photos de la démo servent seulement d'exemple.
3. **Bouton Google :** logo « G » officiel de Google, selon ses règles de marque.
4. **Cartes (écrans 13, 18, 25) :** une vraie carte, pas le dessin schématique de la démo.
5. **Écran 19 :** pas de boutons « Simuler validation / refus ». Le statut change seulement quand l'admin décide.
6. **« Essayer sans compte » :** garder ce parcours existant.
7. **Rôles :** le rôle (client, garagiste, admin) est stocké et contrôlé par le serveur ; l'admin n'est jamais un choix à l'inscription.
8. **Assistant :** le texte arabe de la démo n'est qu'un exemple ; les vraies réponses viennent du fournisseur IA (Ollama ou Claude).
