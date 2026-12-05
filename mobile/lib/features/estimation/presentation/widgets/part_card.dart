import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_interior_colors.dart';
import '../../../../core/design_system/app_interior_text.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/interior/interior.dart';
import '../../../../core/format/money_format.dart';
import '../../domain/entities/estimation.dart';

/// Une pièce : pastille numérotée teintée selon la gravité, nom (avec le
/// côté), gravité et confiance, prix dans le mode choisi (neuf / occasion).
class PartCard extends StatelessWidget {
  const PartCard({super.key, required this.index, required this.line, required this.usedParts});

  final int index;
  final EstimationLine line;
  final bool usedParts;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final m = AppInteriorColors.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final (tint, ink, label) = switch (line.damage.severity) {
      DamageSeverity.severe => (m.severeTint, m.severeInk, l.severitySevere),
      DamageSeverity.moderate => (m.moderateTint, m.moderateInk, l.severityModerate),
      DamageSeverity.light => (m.lightTint, m.lightInk, l.severityLight),
    };
    final confidence = l.estimationConfidence(formatPercent(context, line.damage.confidence));
    return InteriorCard(
      padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.lg, AppSpacing.field, AppSpacing.lg, AppSpacing.field),
      child: Row(
        children: [
          InteriorBadge(
            tint: tint,
            child: Text('${index + 1}', style: AppInteriorText.badge(context, color: ink).copyWith(fontSize: 13)),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.nameFor(lang), style: AppInteriorText.item(context)),
                const SizedBox(height: AppSpacing.xxs),
                Text('$label · $confidence', style: AppInteriorText.caption(context).copyWith(fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(formatMad(context, usedParts ? line.priceUsed : line.priceNew),
              style: AppInteriorText.price(context)),
        ],
      ),
    );
  }
}
