import 'package:flutter/widgets.dart';

/// Un champ d'un formulaire, dans l'ordre d'affichage : son focus et un
/// test de validité silencieux (sans afficher d'erreur).
class FormFieldCheck {
  const FormFieldCheck(this.focus, this.isValid);

  final FocusNode? focus;
  final bool Function() isValid;
}

extension FormFieldChecks on List<FormFieldCheck> {
  /// Tout est valide : le bouton principal peut s'afficher « prêt ».
  bool get allValid => every((c) => c.isValid());

  /// Après un envoi refusé : focus sur le premier champ à corriger, pour
  /// que l'utilisateur (et le lecteur d'écran) aille droit à l'erreur.
  void focusFirstInvalid() {
    for (final c in this) {
      if (!c.isValid()) {
        c.focus?.requestFocus();
        return;
      }
    }
  }
}
