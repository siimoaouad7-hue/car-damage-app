import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_durations.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';

class AppField extends StatefulWidget {
  const AppField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.obscure = false,
    this.keyboardType,
    this.validator,
    this.suffixIcon,
    this.prefixText,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;
  final String? prefixText;

  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return AnimatedContainer(
      duration: AppDurations.focus,
      decoration: BoxDecoration(
        color: c.panel,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: _focused ? c.accentUi : c.line,
          width: _focused ? 1.5 : 1,
        ),
      ),
      child: Focus(
        onFocusChange: (v) => setState(() => _focused = v),
        child: TextFormField(
          controller: widget.controller,
          obscureText: widget.obscure,
          keyboardType: widget.keyboardType,
          validator: widget.validator,
          style: AppTextStyles.formInput(context),
          decoration: InputDecoration(
            labelText: widget.label,
            labelStyle: AppTextStyles.formLabel(context).copyWith(
              color: _focused ? c.accentUi : c.muted,
            ),
            prefixIcon: Icon(widget.icon, size: 20,
                color: _focused ? c.accentUi : c.soft),
            prefixText: widget.prefixText,
            prefixStyle: AppTextStyles.formInput(context).copyWith(color: c.accentUi),
            suffixIcon: widget.suffixIcon,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg, vertical: 18),
            errorStyle: const TextStyle(
                color: AppColorScheme.errorText, fontSize: 11),
          ),
        ),
      ),
    );
  }
}
