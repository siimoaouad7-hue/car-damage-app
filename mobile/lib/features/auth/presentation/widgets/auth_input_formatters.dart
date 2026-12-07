import 'package:flutter/services.dart';
import '../../domain/validation/auth_validators.dart';
import '../../domain/validation/moroccan_phone.dart';

/// Filtres de saisie : on empêche de TAPER ce qui serait forcément refusé
/// (espace dans un email, chiffre dans un nom, 11e chiffre d'un numéro…).
/// Le validateur reste la référence ; ces filtres évitent juste l'erreur.
abstract final class AuthInputFormatters {
  static final email = <TextInputFormatter>[
    FilteringTextInputFormatter.deny(RegExp(r'\s')),
    LengthLimitingTextInputFormatter(AuthValidators.emailMaxLength),
  ];

  static final name = <TextInputFormatter>[
    FilteringTextInputFormatter.allow(AuthValidators.nameAllowedChars),
    _NoDoubleSpaceFormatter(),
    LengthLimitingTextInputFormatter(AuthValidators.nameMaxLength),
  ];

  static final password = <TextInputFormatter>[
    LengthLimitingTextInputFormatter(AuthValidators.passwordMaxLength),
  ];

  /// Chiffres seulement, bloqué à 6. Un collage « Votre code : 123 456 »
  /// garde les 6 chiffres.
  static final otp = <TextInputFormatter>[
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(AuthValidators.otpLength),
  ];

  static final phone = <TextInputFormatter>[MoroccanPhoneFormatter()];
}

/// Réduit les espaces répétés à un seul et retire l'espace en tête.
/// On corrige au lieu de refuser : un collage « Ali  Ben » donne « Ali Ben »
/// au lieu d'être rejeté en bloc.
class _NoDoubleSpaceFormatter extends TextInputFormatter {
  static final _repeated = RegExp(r' {2,}');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final t = newValue.text.replaceAll(_repeated, ' ').replaceFirst(RegExp('^ '), '');
    if (t == newValue.text) return newValue;
    final removed = newValue.text.length - t.length;
    final caret = (newValue.selection.end - removed).clamp(0, t.length);
    return TextEditingValue(text: t, selection: TextSelection.collapsed(offset: caret));
  }
}

/// Numéro marocain : chiffres seulement, « 0 » puis 5/6/7, 10 chiffres au
/// plus, mise en forme « 06 12 34 56 78 » à chaque frappe. Taper « 6 »
/// ajoute le 0 ; un collage « +212 6… » devient « 06… ».
///
/// On n'utilise pas digitsOnly + LengthLimiting : ils compteraient les
/// espaces de mise en forme. La règle est dans MoroccanPhone (testée).
class MoroccanPhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = MoroccanPhone.editableDigits(newValue.text);
    if (digits == null) return oldValue; // premier chiffre refusé
    // Seul le 0 national est tapé : on le garde à l'écran.
    if (digits.isEmpty) {
      final t = newValue.text.replaceAll(RegExp(r'\D'), '') == '0' ? '0' : '';
      return TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
    }
    final oldDigits = MoroccanPhone.digitsOf(oldValue.text);
    final typedDigits = MoroccanPhone.digitsOf(newValue.text);
    // Déjà 10 chiffres (0 compris) : une frappe de plus est refusée (pas de troncature
    // silencieuse qui ferait disparaître le dernier chiffre).
    if (oldDigits.length >= MoroccanPhone.digitsLength && typedDigits.length > oldDigits.length) {
      return oldValue;
    }
    // Effacement d'un espace de mise en forme : on efface le chiffre d'avant.
    if (digits == oldDigits && newValue.text.length < oldValue.text.length) {
      digits = digits.substring(0, digits.length - 1);
    }
    final text = MoroccanPhone.format(digits);
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}
