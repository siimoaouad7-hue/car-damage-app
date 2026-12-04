import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../domain/validation/moroccan_phone.dart';
import 'auth_text_field.dart';

/// Numéro de mobile marocain : préfixe +212, mise en forme « 6 12 34 56 78 »
/// pendant la saisie. Un numéro se lit toujours de gauche à droite :
/// le champ reste en LTR, même en arabe.
class PhoneField extends StatelessWidget {
  const PhoneField({
    super.key,
    required this.controller,
    required this.label,
    required this.validator,
    this.focusNode,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?) validator;
  final FocusNode? focusNode;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: AuthTextField(
        controller: controller,
        focusNode: focusNode,
        label: label,
        icon: Icons.phone_iphone_rounded,
        prefixText: '${MoroccanPhone.dialCode} ',
        keyboardType: TextInputType.phone,
        autofillHints: const [AutofillHints.telephoneNumberNational],
        inputFormatters: [_MoroccanPhoneFormatter()],
        validator: validator,
        onSubmitted: onSubmitted,
      ),
    );
  }
}

/// Reformate à chaque frappe et garde le curseur en fin de saisie.
class _MoroccanPhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = MoroccanPhone.format(newValue.text);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
