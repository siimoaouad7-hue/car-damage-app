import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';

/// Champ « ligne fine » premium : label flottant, icône fine, trait qui
/// passe à la couleur d’accent au focus (animé par Flutter), erreur sous le champ,
/// validation au fil de la saisie après la première interaction.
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
    final c = AppColorScheme.of(context);
    UnderlineInputBorder line(Color color, double width) => UnderlineInputBorder(
          borderSide: BorderSide(color: color, width: width),
        );
    // Couleur selon l'état : accent au focus, rouge si erreur, sinon doux.
    Color tint(Set<WidgetState> s, Color idle) => s.contains(WidgetState.error)
        ? AppColorScheme.errorText
        : s.contains(WidgetState.focused)
            ? c.accentUi
            : idle;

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
      cursorColor: c.accentUi,
      style: AppTextStyles.formInput(context).copyWith(letterSpacing: letterSpacing),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppTextStyles.formLabel(context).copyWith(color: c.muted),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith((s) =>
            AppTextStyles.formLabel(context).copyWith(color: tint(s, c.muted))),
        prefixIcon: Icon(icon, size: AppIconSize.md),
        prefixIconColor: WidgetStateColor.resolveWith((s) => tint(s, c.soft)),
        prefixText: prefixText,
        prefixStyle: AppTextStyles.formInput(context).copyWith(color: c.muted),
        suffixIcon: suffix,
        isDense: true,
        filled: false,
        contentPadding: const EdgeInsetsDirectional.symmetric(
            vertical: AppAuthLayout.fieldPaddingV),
        enabledBorder: line(c.line, AppAuthLayout.underline),
        focusedBorder: line(c.accentUi, AppAuthLayout.underlineFocused),
        errorBorder: line(AppColorScheme.errorText, AppAuthLayout.underline),
        focusedErrorBorder:
            line(AppColorScheme.errorText, AppAuthLayout.underlineFocused),
        errorStyle: AppTextStyles.fieldError(context),
        errorMaxLines: 2,
      ),
    );
  }
}
