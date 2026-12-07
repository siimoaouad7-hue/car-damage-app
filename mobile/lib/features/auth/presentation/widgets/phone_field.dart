import 'package:flutter/material.dart';
import 'auth_input_formatters.dart';
import 'auth_text_field.dart';

/// Numéro de mobile marocain, mise en forme « 06 12 34 56 78 »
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
        keyboardType: TextInputType.phone,
        autofillHints: const [AutofillHints.telephoneNumberNational],
        inputFormatters: AuthInputFormatters.phone,
        validator: validator,
        onSubmitted: onSubmitted,
      ),
    );
  }
}
