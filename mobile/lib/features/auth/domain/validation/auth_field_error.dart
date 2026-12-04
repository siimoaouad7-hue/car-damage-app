/// Erreurs de saisie des formulaires d'authentification.
/// Le domain ne connaît pas les textes : la présentation les traduit.
enum AuthFieldError {
  required,
  emailInvalid,
  phoneInvalid,
  passwordTooShort,
  passwordMismatch,
  nameTooShort,
  termsRequired,
}
