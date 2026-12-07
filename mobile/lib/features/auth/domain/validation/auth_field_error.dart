/// Erreurs de saisie des formulaires d'authentification.
/// Le domain ne connaît pas les textes : la présentation les traduit.
///
/// Les mêmes codes (en snake_case) sont renvoyés par le serveur dans ses
/// réponses 422 : une seule liste de règles des deux côtés.
enum AuthFieldError {
  required('required'),
  emailInvalid('email_invalid'),
  emailTooLong('email_too_long'),
  phoneInvalid('phone_invalid'),
  passwordTooShort('password_too_short'),
  passwordTooLong('password_too_long'),
  passwordNeedsLetterAndDigit('password_letter_digit'),
  passwordEdgeSpaces('password_edge_spaces'),
  passwordMismatch('password_mismatch'),
  nameTooShort('name_too_short'),
  nameTooLong('name_too_long'),
  nameInvalidChars('name_invalid_chars'),
  otpInvalid('otp_invalid'),
  termsRequired('terms_required');

  const AuthFieldError(this.code);

  /// Code partagé avec le serveur.
  final String code;

  /// Retrouve l'erreur à partir du code renvoyé par le serveur.
  static AuthFieldError? fromCode(String code) {
    for (final e in values) {
      if (e.code == code) return e;
    }
    return null;
  }
}
