import 'package:flutter/material.dart';
import '../../../../core/design_system/app_spacing.dart';
import 'auth_input_formatters.dart';
import 'auth_text_field.dart';

/// Code de vérification reçu par SMS (Phase 2 : OTP Firebase).
/// Chiffres seulement, bloqué à 6, collage accepté, saisie automatique
/// du code SMS proposée par le clavier (AutofillHints.oneTimeCode).
/// Les chiffres se lisent de gauche à droite, même en arabe.
class OtpField extends StatelessWidget {
  const OtpField({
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
        icon: Icons.sms_outlined,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.oneTimeCode],
        inputFormatters: AuthInputFormatters.otp,
        letterSpacing: AppAuthLayout.otpLetterSpacing,
        validator: validator,
        onSubmitted: onSubmitted,
      ),
    );
  }
}
