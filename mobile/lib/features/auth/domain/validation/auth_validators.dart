import 'auth_field_error.dart';
import 'moroccan_phone.dart';

/// Validateurs purs (sans Flutter) : faciles à tester et réutilisables
/// par n'importe quel écran. Chacun renvoie null si la valeur est valide.
abstract final class AuthValidators {
  /// Longueur minimale imposée par le serveur.
  static const passwordMinLength = 6;
  static const nameMinLength = 2;

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  static AuthFieldError? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return AuthFieldError.required;
    return _email.hasMatch(v) ? null : AuthFieldError.emailInvalid;
  }

  static AuthFieldError? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return AuthFieldError.required;
    return v.length < nameMinLength ? AuthFieldError.nameTooShort : null;
  }

  static AuthFieldError? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return AuthFieldError.required;
    return v.length < passwordMinLength ? AuthFieldError.passwordTooShort : null;
  }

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

  static AuthFieldError? terms(bool accepted) =>
      accepted ? null : AuthFieldError.termsRequired;
}
