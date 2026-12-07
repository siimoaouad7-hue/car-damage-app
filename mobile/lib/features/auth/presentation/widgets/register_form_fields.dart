import 'package:flutter/widgets.dart';
import '../../domain/validation/auth_validators.dart';
import 'form_field_check.dart';

/// Contrôleurs et focus du formulaire d'inscription, regroupés pour que
/// la page reste courte. Inscription par email seulement : l'onglet
/// Téléphone revient en Phase 2, avec le vrai code SMS (Firebase).
class RegisterFormFields {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();
  final nameFocus = FocusNode(), emailFocus = FocusNode();
  final passwordFocus = FocusNode(), confirmFocus = FocusNode();

  List<TextEditingController> get _controllers => [name, email, password, confirm];

  /// Se met à jour à chaque frappe (pour l'état « prêt » du bouton).
  Listenable get changes => Listenable.merge(_controllers);

  /// Les champs dans l'ordre d'affichage.
  List<FormFieldCheck> get checks => [
        FormFieldCheck(nameFocus, () => AuthValidators.name(name.text) == null),
        FormFieldCheck(emailFocus, () => AuthValidators.email(email.text) == null),
        FormFieldCheck(passwordFocus, () => AuthValidators.password(password.text) == null),
        FormFieldCheck(confirmFocus,
            () => AuthValidators.confirmPassword(confirm.text, password.text) == null),
      ];

  String get normalizedName => AuthValidators.normalizeName(name.text);

  String get normalizedEmail => AuthValidators.normalizeEmail(email.text);

  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in [nameFocus, emailFocus, passwordFocus, confirmFocus]) {
      f.dispose();
    }
  }
}
