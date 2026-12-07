import 'dart:convert';

import 'auth_field_error.dart';
import 'moroccan_phone.dart';

/// Validateurs purs (sans Flutter) : faciles à tester et réutilisables
/// par n'importe quel écran. Chacun renvoie null si la valeur est valide.
///
/// Les mêmes règles sont appliquées par le serveur (backend/app/core/
/// validation.py) : le client aide l'utilisateur, le serveur fait foi.
abstract final class AuthValidators {
  // ── Limites (identiques côté serveur) ──────────────────────────────────
  static const emailMaxLength = 254; // RFC 5321 : chemin complet
  static const emailLocalMaxLength = 64; // partie avant le @
  static const nameMinLength = 2;
  static const nameMaxLength = 50;
  static const passwordMinLength = 8;
  static const passwordMaxLength = 64;
  /// Limite du hachage bcrypt du serveur : 64 lettres arabes (2 octets
  /// chacune) la dépasseraient.
  static const passwordMaxBytes = 72;
  static const otpLength = 6;

  // Partie locale « atome » RFC 5322 (sans guillemets) : pas de point au
  // début, à la fin, ni deux points de suite. Domaine : étiquettes de
  // 1 à 63 caractères sans tiret aux bords, extension de 2 lettres ou plus.
  static final _email = RegExp(
    r"^[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+(\.[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+)*"
    r'@([A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+[A-Za-z]{2,24}$',
  );

  /// Lettres de toutes les langues (latin accentué, arabe…), espace,
  /// tiret et apostrophes droite / typographique.
  static final nameAllowedChars = RegExp(r"[\p{L}\p{M} '’-]", unicode: true);
  static final _nameOnlyAllowed = RegExp(r"^[\p{L}\p{M} '’-]+$", unicode: true);
  static final _letter = RegExp(r'\p{L}', unicode: true);
  static final _digit = RegExp(r'\d');
  static final _spaces = RegExp(r'\s+');
  static final _otp = RegExp(r'^\d{6}$');

  // ── Normalisation (avant envoi) ────────────────────────────────────────

  /// Email : espaces retirés aux bords, minuscules (les fournisseurs ne
  /// distinguent pas la casse ; on évite deux comptes « Ali@ » et « ali@ »).
  static String normalizeEmail(String value) => value.trim().toLowerCase();

  /// Nom : espaces multiples ramenés à un seul, bords nettoyés.
  static String normalizeName(String value) => value.trim().replaceAll(_spaces, ' ');

  // ── Validateurs ────────────────────────────────────────────────────────

  static AuthFieldError? email(String? value) {
    final v = normalizeEmail(value ?? '');
    if (v.isEmpty) return AuthFieldError.required;
    if (v.length > emailMaxLength) return AuthFieldError.emailTooLong;
    if (!_email.hasMatch(v)) return AuthFieldError.emailInvalid;
    return v.split('@').first.length > emailLocalMaxLength ? AuthFieldError.emailInvalid : null;
  }

  static AuthFieldError? name(String? value) {
    final v = normalizeName(value ?? '');
    if (v.isEmpty) return AuthFieldError.required;
    if (!_nameOnlyAllowed.hasMatch(v)) return AuthFieldError.nameInvalidChars;
    if (v.length > nameMaxLength) return AuthFieldError.nameTooLong;
    final letters = _letter.allMatches(v).length;
    return (v.length < nameMinLength || letters < nameMinLength)
        ? AuthFieldError.nameTooShort
        : null;
  }

  /// Mot de passe d'un NOUVEAU compte : toutes les règles.
  static AuthFieldError? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return AuthFieldError.required;
    if (v.trim() != v) return AuthFieldError.passwordEdgeSpaces;
    if (v.length < passwordMinLength) return AuthFieldError.passwordTooShort;
    if (v.length > passwordMaxLength || utf8.encode(v).length > passwordMaxBytes) {
      return AuthFieldError.passwordTooLong;
    }
    return (_letter.hasMatch(v) && _digit.hasMatch(v))
        ? null
        : AuthFieldError.passwordNeedsLetterAndDigit;
  }

  /// Mot de passe à la CONNEXION : seulement « non vide ». Les comptes
  /// créés avant le durcissement des règles doivent pouvoir se connecter,
  /// et on ne donne aucun indice sur le format attendu.
  static AuthFieldError? loginPassword(String? value) =>
      (value ?? '').isEmpty ? AuthFieldError.required : null;

  static AuthFieldError? confirmPassword(String? value, String original) {
    final v = value ?? '';
    if (v.isEmpty) return AuthFieldError.required;
    return v == original ? null : AuthFieldError.passwordMismatch;
  }

  static AuthFieldError? phone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return AuthFieldError.required;
    return MoroccanPhone.normalize(v) == null ? AuthFieldError.phoneInvalid : null;
  }

  /// Code de vérification reçu par SMS : exactement 6 chiffres.
  static AuthFieldError? otp(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return AuthFieldError.required;
    return _otp.hasMatch(v) ? null : AuthFieldError.otpInvalid;
  }

  static AuthFieldError? terms(bool accepted) =>
      accepted ? null : AuthFieldError.termsRequired;
}
