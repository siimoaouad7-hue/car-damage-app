import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import 'auth_input_formatters.dart';
import 'auth_text_field.dart';

/// Champ mot de passe avec bouton « afficher / masquer » (zone tactile 48).
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    required this.validator,
    this.focusNode,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.onChanged,
    this.autofillHints = const [AutofillHints.password],
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?) validator;
  final FocusNode? focusNode;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final Iterable<String> autofillHints;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final l = AppLocalizations.of(context)!;
    return AuthTextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      label: widget.label,
      icon: Icons.lock_outline_rounded,
      obscure: _obscure,
      validator: widget.validator,
      textInputAction: widget.textInputAction,
      onSubmitted: widget.onSubmitted,
      onChanged: widget.onChanged,
      autofillHints: widget.autofillHints,
      keyboardType: TextInputType.visiblePassword,
      inputFormatters: AuthInputFormatters.password,
      suffix: IconButton(
        tooltip: _obscure ? l.actionShowPassword : l.actionHidePassword,
        constraints: const BoxConstraints.tightFor(
            width: AppAuthLayout.minTapTarget, height: AppAuthLayout.minTapTarget),
        onPressed: () => setState(() => _obscure = !_obscure),
        icon: Icon(
          _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: c.soft,
          size: AppIconSize.md,
        ),
      ),
    );
  }
}
