import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';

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
    final checked = field.value ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MergeSemantics(
          child: InkWell(
            onTap: () => onChanged(!checked),
            borderRadius: BorderRadius.circular(MsSize.sm),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
              child: Row(
                children: [
                  Checkbox(
                    value: checked,
                    onChanged: (v) => onChanged(v ?? false),
                    activeColor: MsColors.black,
                    checkColor: MsColors.gold,
                    side: BorderSide(color: field.hasError ? MsColors.damage : MsColors.textMuted),
                  ),
                  Expanded(
                    child: Text.rich(TextSpan(
                      style: MsText.label(context),
                      children: [
                        TextSpan(text: prefix),
                        TextSpan(text: link, style: MsText.label(context, color: MsColors.goldDark)),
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
            padding: const EdgeInsetsDirectional.only(start: kMinInteractiveDimension),
            child: Text(field.errorText!, style: MsText.caption(context, color: MsColors.damage)),
          ),
      ],
    );
  }
}
