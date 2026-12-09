# Nettoyage proposé (étape 2) — rien n'est encore supprimé

Liste établie le 9 décembre 2026 en cherchant ce que plus rien n'utilise :
fichiers jamais importés, clés de traduction jamais lues, dépendances jamais
appelées. Elle tient compte du nouveau design (`design/design-handoff.md`), qui n'a
plus d'inscription par téléphone. **J'attends ton accord avant de supprimer.**

Jamais touchés : modèles utilisés (`ml/models/`, `yolov8s-seg.pt`), photos de test et
bases d'images (`ml/datasets/`, `datasets/`), `.env`, dossiers `runs`.

## A. Code mort (app)
| Élément | Pourquoi il ne sert plus |
|---|---|
| `mobile/lib/features/auth/presentation/widgets/otp_field.dart` (+ son test dans `input_formatters_test.dart`) | Champ du code SMS : l'inscription par téléphone a été abandonnée (Firebase e-mail + Google, nouveau design sans téléphone). Aucun écran ne l'affiche. |
| `AuthValidators.otp`, `otpLength`, `AuthInputFormatters.otp`, `AuthFieldError.otpInvalid` et leurs tests | Seulement utilisés par le champ SMS. |
| Clés de traduction `fieldOtp`, `errorOtpInvalid`, `registerTabEmail`, `registerTabPhone`, `appBrand` (fr, ar, en) | Plus aucun écran ne les lit (onglets e-mail / téléphone retirés). |

**Gardé exprès :** `phone_field.dart`, `MoroccanPhone`, `AuthValidators.phone`,
`MoroccanPhoneFormatter` : jamais affichés aujourd'hui, mais l'inscription du garage
(écran 18) et « Ma fiche garage » (écran 23) demandent un téléphone marocain.

## B. Code mort (serveur)
| Élément | Pourquoi |
|---|---|
| `normalize_email` dans `backend/app/core/validation.py` (+ ses tests) | L'e-mail vient maintenant du jeton Firebase, déjà vérifié. |
| Réglage `YOLO_MODEL_PATH` dans `config.py` et `.env.example` | Ancien modèle de dégâts jamais livré ; le serveur lit `PARTS_MODEL_PATH`. Gardé seulement pour ne pas casser un ancien `.env` (il n'est pas lu, la suppression est sans risque). |

**Gardé :** `normalize_moroccan_phone` (téléphone du garage, écran 18).

## C. Dépendances
| Dépendance | Proposition |
|---|---|
| `firebase-admin` (serveur) | Jamais importée : la vérification du jeton utilise `google-auth`. La remplacer par ce qu'on utilise vraiment (`google-auth`, `cachecontrol`, `requests`) : installation plus légère. |
| `httpx==0.27.2` dans `requirements-dev.txt` | ✅ **Déjà corrigé** (c'était un conflit avec `httpx==0.28.1` ajouté pour Ollama : une installation neuve aurait échoué). Commit sur la branche de l'étape 1. |
| App (`pubspec.yaml`) | Toutes utilisées. Rien à retirer. |

## D. Fichiers et maquettes
| Élément | Proposition |
|---|---|
| `design/screens/estimation-voiture-bleue-filtre.jpg` (suivi par Git) | Ancienne capture, citée nulle part. Remplacée par `design/mascan_demo.html`. |
| Maquettes de l'étape 3 publiées en artefact (« espaces client / garagiste / admin ») | Remplacées par ton nouveau design. Je peux les supprimer si tu le confirmes. |
| `docs/revue-projet.md` (revue du 7/12) | Dépassée par `docs/audit-2026-12-08.md` et le suivi. |
| `docs/reprise-entrainement-et-audit.md` | Notes de reprise après la coupure du 8/12, dépassées par le suivi. |
| `CLAUDE.md`, sections 1 à 3 | **À mettre à jour, pas à supprimer** : il parle encore du code SMS, d'écrans sombres pour le scanner et de l'ancienne charte. |

## E. Fichiers locaux, hors Git (sur ton PC seulement)
| Élément | Taille | Proposition |
|---|---|---|
| `mobile/build/` (scripts temporaires, constructions web) | 212 Mo | Supprimer : tout se reconstruit. |
| `firebase-debug.log` | petit | Supprimer (journal de l'émulateur). |
| `backend/car_damage.avant-firebase.db` | 284 octets | Sauvegarde vide d'avant Firebase : supprimer. |
| `backend/dev_test_account.json` | petit | Ancien compte de test d'avant Firebase (je ne l'ai pas ouvert : il peut contenir un mot de passe). Supprimer. |
| `backend/uploads/` | 3,7 Mo | Photos envoyées pendant les tests : à garder ou vider, **à toi de voir** (ce sont des photos de test). |
