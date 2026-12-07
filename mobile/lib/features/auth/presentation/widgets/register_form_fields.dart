import 'package:flutter/widgets.dart';
import '../../domain/validation/auth_validators.dart';
import '../../domain/validation/moroccan_phone.dart';
import '../cubit/register_form_state.dart';
import 'form_field_check.dart';

/// Contrôleurs et focus du formulaire d'inscription, regroupés pour que
/// la page reste courte. Un contrôleur et un focus par champ : pendant la
/// transition email ↔ téléphone les deux champs coexistent.
class RegisterFormFields {
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();
  final nameFocus = FocusNode(), emailFocus = FocusNode(), phoneFocus = FocusNode();
  final passwordFocus = FocusNode(), confirmFocus = FocusNode();

  List<TextEditingController> get _controllers => [name, email, phone, password, confirm];

  /// Se met à jour à chaque frappe (pour l'état « prêt » du bouton).
  Listenable get changes => Listenable.merge(_controllers);

  /// Les champs dans l'ordre d'affichage, selon la méthode choisie.
  List<FormFieldCheck> checks(RegisterMethod method) => [
        FormFieldCheck(nameFocus, () => AuthValidators.name(name.text) == null),
        method == RegisterMethod.phone
            ? FormFieldCheck(phoneFocus, () => AuthValidators.phone(phone.text) == null)
            : FormFieldCheck(emailFocus, () => AuthValidators.email(email.text) == null),
        FormFieldCheck(passwordFocus, () => AuthValidators.password(password.text) == null),
        FormFieldCheck(confirmFocus,
            () => AuthValidators.confirmPassword(confirm.text, password.text) == null),
      ];

  String get normalizedName => AuthValidators.normalizeName(name.text);

  // Provisoire (Phase 2 : OTP SMS Firebase) : le numéro sert d'identifiant.
  String identifier(RegisterMethod method) => method == RegisterMethod.phone
      ? '212${MoroccanPhone.normalize(phone.text)}@phone.cardamage.ma'
      : AuthValidators.normalizeEmail(email.text);

  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in [nameFocus, emailFocus, phoneFocus, passwordFocus, confirmFocus]) {
      f.dispose();
    }
  }
}
