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

/// Empêche deux espaces de suite et un espace en tête.
class _NoDoubleSpaceFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final t = newValue.text;
    return (t.startsWith(' ') || t.contains('  ')) ? oldValue : newValue;
  }
}

/// Numéro marocain : chiffres seulement, premier chiffre 5/6/7, 9 chiffres
/// au plus (10 si l'on tape le 0 national, qui est absorbé car +212 est
/// déjà affiché), mise en forme « 6 12 34 56 78 » à chaque frappe.
///
/// On n'utilise pas digitsOnly + LengthLimiting : ils compteraient les
/// espaces de mise en forme. La règle est dans MoroccanPhone (testée).
class MoroccanPhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = MoroccanPhone.editableDigits(newValue.text);
    if (digits == null) return oldValue; // premier chiffre refusé
    final oldDigits = MoroccanPhone.digitsOf(oldValue.text);
    final typedDigits = MoroccanPhone.digitsOf(newValue.text);
    // Déjà 9 chiffres : une frappe de plus est refusée (pas de troncature
    // silencieuse qui ferait disparaître le dernier chiffre).
    if (oldDigits.length >= MoroccanPhone.digitsLength && typedDigits.length > oldDigits.length) {
      return oldValue;
    }
    // Effacement d'un espace de mise en forme : on efface le chiffre d'avant.
    if (digits == oldDigits && newValue.text.length < oldValue.text.length && digits.isNotEmpty) {
      digits = digits.substring(0, digits.length - 1);
    }
    final text = MoroccanPhone.format(digits);
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}
