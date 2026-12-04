import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_durations.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../domain/validation/password_strength.dart';

/// Jauge discrète à 4 segments + libellé (« Robustesse : Bon »).
/// Repliée tant que le champ est vide.
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({super.key, required this.strength});

  final PasswordStrength strength;

  static const _segmentCount = 4;

  String _label(AppLocalizations l) => switch (strength) {
        PasswordStrength.none || PasswordStrength.weak => l.passwordStrengthWeak,
        PasswordStrength.fair => l.passwordStrengthFair,
        PasswordStrength.good => l.passwordStrengthGood,
        PasswordStrength.strong => l.passwordStrengthStrong,
      };

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final l = AppLocalizations.of(context)!;
    final label = l.passwordStrengthLabel(_label(l));
    // Replié tant que le champ est vide : pas d'espace vide dans le formulaire.
    return AnimatedSize(
      duration: AppDurations.focus,
      alignment: AlignmentDirectional.topStart,
      child: strength == PasswordStrength.none
          ? const SizedBox(width: double.infinity)
          : Semantics(
              label: label,
              child: ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
                  child: Row(
                    children: [
                      for (var i = 0; i < _segmentCount; i++) ...[
                        if (i > 0) const SizedBox(width: AppAuthLayout.strengthBarGap),
                        Expanded(
                          child: AnimatedContainer(
                            duration: AppDurations.switchAnim,
                            height: AppAuthLayout.strengthBarHeight,
                            decoration: BoxDecoration(
                              color: i < strength.segments ? c.accentUi : c.line,
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(width: AppSpacing.md),
                      Text(label, style: AppTextStyles.hint(context)),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
