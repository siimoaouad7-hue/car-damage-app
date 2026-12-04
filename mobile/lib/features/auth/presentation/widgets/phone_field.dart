import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_durations.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';

/// Champ numéro de téléphone marocain (+212).
class PhoneField extends StatefulWidget {
  const PhoneField({super.key, required this.controller, required this.errorMsg});

  final TextEditingController controller;
  final String errorMsg;

  // Indicatif et exemple de format : données du Maroc, pas du texte d'interface.
  static const _dialCode = '+212';
  static const _flag = '🇲🇦';
  static const _example = '6 XX XX XX XX';
  static const _minDigits = 9;

  @override
  State<PhoneField> createState() => _PhoneFieldState();
}

class _PhoneFieldState extends State<PhoneField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final tint = _focused ? c.accentUi : c.muted;
    const pad = EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.field, vertical: AppLayout.fieldPaddingV);
    return AnimatedContainer(
      key: const ValueKey('phone'),
      duration: AppDurations.focus,
      decoration: BoxDecoration(
        color: c.panel,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: _focused ? c.accentUi : c.line, width: _focused ? 1.5 : 1),
      ),
      child: Focus(
        onFocusChange: (v) => setState(() => _focused = v),
        child: Row(
          children: [
            Padding(
              padding: pad,
              // Le numéro s'écrit toujours de gauche à droite, même en arabe.
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Row(children: [
                  Text(PhoneField._flag, style: AppTextStyles.formInput(context)),
                  const SizedBox(width: AppSpacing.tight),
                  Text(PhoneField._dialCode,
                      style: AppTextStyles.menuItem(context).copyWith(color: tint)),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(Icons.keyboard_arrow_down_rounded, color: tint, size: AppIconSize.sm),
                ]),
              ),
            ),
            Container(width: 1, height: AppIconSize.lg, color: c.line),
            Expanded(
              child: TextFormField(
                controller: widget.controller,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                style: AppTextStyles.formInput(context),
                decoration: InputDecoration(
                  hintText: PhoneField._example,
                  hintStyle: AppTextStyles.caption(context)
                      .copyWith(color: c.muted.withValues(alpha: 0.5)),
                  border: InputBorder.none,
                  contentPadding: pad,
                  errorStyle: AppTextStyles.fieldError(context),
                ),
                validator: (v) => v == null || v.trim().length < PhoneField._minDigits
                    ? widget.errorMsg
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
