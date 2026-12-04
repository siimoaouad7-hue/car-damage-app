import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/format/money_format.dart';
import '../../domain/entities/estimation.dart';

/// Une pièce endommagée : nom, gravité (pastille), confiance, prix.
class DamageLineTile extends StatelessWidget {
  const DamageLineTile({super.key, required this.line});
  final EstimationLine line;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final c = AppColorScheme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final (color, label) = switch (line.damage.severity) {
      DamageSeverity.severe => (AppColorScheme.damageSevere, l.severitySevere),
      DamageSeverity.moderate => (AppColorScheme.damageModerate, l.severityModerate),
      DamageSeverity.light => (AppColorScheme.damageLight, l.severityLight),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: AppSpacing.sm,
            height: AppSpacing.sm,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.nameFor(lang), style: AppTextStyles.itemTitle(context)),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '$label · ${l.estimationConfidence(formatPercent(context, line.damage.confidence))}',
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(formatMad(context, line.priceNew),
                  style: AppTextStyles.itemTitle(context).copyWith(color: c.accentUi)),
              const SizedBox(height: AppSpacing.xs),
              Text(formatMad(context, line.priceUsed), style: AppTextStyles.caption(context)),
            ],
          ),
        ],
      ),
    );
  }
}
