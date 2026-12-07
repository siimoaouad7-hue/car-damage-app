import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../domain/validation/auth_field_error.dart';

/// Traduit une erreur de saisie du domain en message affiché.
extension AuthFieldErrorText on AuthFieldError {
  String message(AppLocalizations l) => switch (this) {
        AuthFieldError.required => l.errorRequired,
        AuthFieldError.emailInvalid => l.errorEmailInvalid,
        AuthFieldError.emailTooLong => l.errorEmailTooLong,
        AuthFieldError.phoneInvalid => l.errorPhoneInvalid,
        AuthFieldError.passwordTooShort => l.errorPasswordMin,
        AuthFieldError.passwordTooLong => l.errorPasswordMax,
        AuthFieldError.passwordNeedsLetterAndDigit => l.errorPasswordLetterDigit,
        AuthFieldError.passwordEdgeSpaces => l.errorPasswordEdgeSpaces,
        AuthFieldError.passwordMismatch => l.errorPasswordMismatch,
        AuthFieldError.nameTooShort => l.errorNameShort,
        AuthFieldError.nameTooLong => l.errorNameLong,
        AuthFieldError.nameInvalidChars => l.errorNameChars,
        AuthFieldError.otpInvalid => l.errorOtpInvalid,
        AuthFieldError.termsRequired => l.errorTermsRequired,
      };
}

/// Adapte un validateur pur (domain) au format attendu par TextFormField.
String? Function(String?) localizedValidator(
  AppLocalizations l,
  AuthFieldError? Function(String?) validate,
) =>
    (value) => validate(value)?.message(l);
