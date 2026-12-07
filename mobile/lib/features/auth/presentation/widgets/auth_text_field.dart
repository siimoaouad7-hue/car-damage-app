import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';

/// Champ blanc arrondi : label flottant, icône, contour or foncé au focus,
/// erreur sous le champ, validation au fil de la saisie après la première
/// interaction.
class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    required this.validator,
    this.focusNode,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.autofillHints,
    this.obscure = false,
    this.suffix,
    this.prefixText,
    this.inputFormatters,
    this.onChanged,
    this.textCapitalization = TextCapitalization.none,
    this.letterSpacing,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?) validator;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;
  final bool obscure;
  final Widget? suffix;
  final String? prefixText;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final TextCapitalization textCapitalization;
  final double? letterSpacing;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(MsSize.radiusSm),
          borderSide: BorderSide(color: color, width: width),
        );
    // Couleur selon l'état : rouge si erreur, or foncé au focus, sinon discret.
    Color tint(Set<WidgetState> s) => s.contains(WidgetState.error)
        ? MsColors.damage
        : s.contains(WidgetState.focused)
            ? MsColors.goldDark
            : MsColors.textMuted;

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onFieldSubmitted: onSubmitted,
      onChanged: onChanged,
      textCapitalization: textCapitalization,
      autofillHints: autofillHints,
      obscureText: obscure,
      enableSuggestions: !obscure,
      autocorrect: false,
      inputFormatters: inputFormatters,
      cursorColor: MsColors.goldDark,
      style: MsText.body(context, color: MsColors.black).copyWith(letterSpacing: letterSpacing),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: MsText.body(context, color: MsColors.textMuted),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
            (s) => MsText.label(context, color: tint(s))),
        prefixIcon: Icon(icon, size: MsSize.icon),
        prefixIconColor: WidgetStateColor.resolveWith(tint),
        prefixText: prefixText,
        prefixStyle: MsText.body(context, color: MsColors.textMuted),
        suffixIcon: suffix,
        filled: true,
        fillColor: MsColors.card,
        contentPadding: const EdgeInsetsDirectional.symmetric(vertical: MsSize.lg),
        enabledBorder: border(MsColors.border),
        focusedBorder: border(MsColors.goldDark, 1.5),
        errorBorder: border(MsColors.damage),
        focusedErrorBorder: border(MsColors.damage, 1.5),
        errorStyle: MsText.caption(context, color: MsColors.damage),
        errorMaxLines: 2,
      ),
    );
  }
}
