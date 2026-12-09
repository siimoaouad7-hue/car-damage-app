# Politique de confidentialité de MaScan — BROUILLON v1.0

> Brouillon technique rédigé à partir du code de l'app (état du 9 décembre 2026).
> **À faire relire par un juriste avant publication.** Les passages `[À DÉCIDER]`
> sont des choix à trancher. La déclaration à la CNDP (loi 09-08) est à faire avant
> l'ouverture au public.

Version : 1.0 — Date d'effet : [À DÉCIDER]

## 1. Responsable du traitement
[À DÉCIDER : nom de l'éditeur], [adresse], Maroc. Contact pour vos données :
[À DÉCIDER : e-mail]. Déclaration CNDP n° [en attente].

## 2. Les données que nous traitons
| Donnée | Pourquoi | Où elle est gardée |
|---|---|---|
| Adresse e-mail, nom, mot de passe (chiffré par Google) | Créer et sécuriser votre compte | Google Firebase (hors du Maroc) et notre serveur (e-mail, nom) |
| Rôle du compte (client, garagiste) | Afficher le bon espace | Notre serveur |
| Photos de véhicule | Calculer l'estimation, garder l'historique | Cloudinary (États-Unis) ; la position GPS et les autres métadonnées sont **retirées** avant l'enregistrement |
| Estimations (pièces, gravité, prix) | Historique, assistant | Notre serveur |
| Messages à l'assistant | Répondre à vos questions | Envoyés à Anthropic (États-Unis) pour générer la réponse ; **non conservés** sur notre serveur, seul le nombre de messages du jour est compté |
| Signalements « Ce n'est pas correct » | Corriger le modèle | Notre serveur |
| Date et version des conditions acceptées | Preuve de votre accord | Notre serveur |
| Fiche garage (photos, adresse, position, téléphone, ICE, RC) | Vérifier et afficher le garage | Notre serveur et Cloudinary |

Nous ne vendons pas vos données et ne faisons pas de publicité ciblée.

## 3. Transferts hors du Maroc
Certains prestataires sont situés hors du Maroc : Google (Firebase Authentication),
Cloudinary (stockage des photos) et Anthropic (assistant). Ces transferts sont
déclarés à la CNDP [en attente] et encadrés par les conditions de ces prestataires.
[À DÉCIDER : hébergeur du serveur et pays.]

## 4. Durée de conservation
- Compte et estimations : tant que le compte existe. [À DÉCIDER : suppression
  automatique après X ans d'inactivité ?]
- À la suppression du compte : effacement immédiat de vos estimations, photos,
  signalements et compteurs ; le compte Google Firebase est supprimé.
- [À DÉCIDER : durée de conservation des journaux techniques du serveur.]

## 5. Vos droits (loi 09-08)
Vous avez un droit d'accès, de rectification et d'opposition. Vous pouvez supprimer
votre compte vous-même dans l'app (Profil → Supprimer mon compte). Pour toute
autre demande : [e-mail de contact]. Vous pouvez aussi saisir la CNDP (www.cndp.ma).

## 6. Sécurité
Les échanges sont chiffrés (HTTPS). Chaque requête est vérifiée par notre serveur à
l'aide d'un jeton signé par Google. Les rôles garagiste et administrateur sont
attribués uniquement par notre serveur.

## 7. Mineurs
L'app n'est pas destinée aux personnes de moins de [À DÉCIDER : 18] ans.

## 8. Modifications
En cas de changement, la nouvelle version vous est présentée dans l'app.
