import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';

/// Case « J'accepte les conditions d'utilisation » intégrée au Form :
/// son erreur s'affiche dessous, comme pour les champs texte.
class TermsCheckbox extends FormField<bool> {
  TermsCheckbox({
    super.key,
    required bool value,
    required ValueChanged<bool> onChanged,
    required String prefix,
    required String link,
    required String? Function(bool) validate,
  }) : super(
          initialValue: value,
          validator: (v) => validate(v ?? false),
          builder: (field) => _TermsRow(
            field: field,
            prefix: prefix,
            link: link,
            onChanged: (v) {
              HapticFeedback.selectionClick();
              field.didChange(v);
              onChanged(v);
            },
          ),
        );
}

class _TermsRow extends StatelessWidget {
  const _TermsRow({required this.field, required this.prefix,
      required this.link, required this.onChanged});

  final FormFieldState<bool> field;
  final String prefix, link;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final checked = field.value ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MergeSemantics(
          child: InkWell(
            onTap: () => onChanged(!checked),
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppAuthLayout.minTapTarget),
              child: Row(
                children: [
                  Checkbox(
                    value: checked,
                    onChanged: (v) => onChanged(v ?? false),
                    activeColor: c.accentUi,
                    checkColor: c.btnFg,
                    side: BorderSide(color: field.hasError ? AppColorScheme.errorText : c.soft),
                  ),
                  Expanded(
                    child: Text.rich(TextSpan(
                      style: AppTextStyles.caption(context),
                      children: [
                        TextSpan(text: prefix),
                        TextSpan(text: link, style: AppTextStyles.captionLink(context)),
                      ],
                    )),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (field.hasError)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: AppAuthLayout.minTapTarget),
            child: Text(field.errorText!, style: AppTextStyles.fieldError(context)),
          ),
      ],
    );
  }
}
