import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_interior_colors.dart';
import '../../../../core/design_system/app_interior_text.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/interior/interior.dart';
import '../../../../core/format/money_format.dart';

/// Carte encre du total : le montant compte jusqu'à sa valeur et se
/// recalcule quand on bascule pièces neuves / bonne occasion.
class TotalCard extends StatelessWidget {
  const TotalCard({
    super.key,
    required this.totalNew,
    required this.totalUsed,
    required this.usedParts,
    required this.onModeChanged,
  });

  final double totalNew;
  final double totalUsed;
  final bool usedParts;
  final ValueChanged<bool> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final m = AppInteriorColors.of(context);
    return PopIn(
      child: InteriorCard(
        color: m.deep,
        radius: AppInteriorLayout.heroRadius,
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.resultTotalLabel, style: AppInteriorText.caption(context, color: m.onDeep.withValues(alpha: 0.75))),
            const SizedBox(height: AppSpacing.sm),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: AnimatedAmount(
                value: usedParts ? totalUsed : totalNew,
                format: (v) => formatMad(context, v),
                style: AppInteriorText.display(context, color: m.onDeep),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            PillToggle(
              labels: (l.estimationNewParts, l.estimationUsedParts),
              selected: usedParts ? 1 : 0,
              onChanged: (i) => onModeChanged(i == 1),
            ),
          ],
        ),
      ),
    );
  }
}
