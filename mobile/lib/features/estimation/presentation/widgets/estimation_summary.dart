import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_interior_text.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/interior/interior.dart';
import '../../domain/entities/estimation.dart';
import 'part_card.dart';
import 'total_card.dart';

/// Total + liste des pièces, avec le choix neuf / occasion partagé.
/// Utilisé par l'écran de résultat et par le détail de l'historique.
class EstimationSummary extends StatefulWidget {
  const EstimationSummary({super.key, required this.estimation});
  final Estimation estimation;

  @override
  State<EstimationSummary> createState() => _EstimationSummaryState();
}

class _EstimationSummaryState extends State<EstimationSummary> {
  bool _used = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final e = widget.estimation;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TotalCard(
          totalNew: e.totalNew,
          totalUsed: e.totalUsed,
          usedParts: _used,
          onModeChanged: (v) => setState(() => _used = v),
        ),
        const SizedBox(height: AppInteriorLayout.gap + AppSpacing.xs),
        Text(l.estimationDamages, style: AppInteriorText.headline(context)),
        const SizedBox(height: AppSpacing.md),
        if (e.lines.isEmpty)
          InteriorCard(child: Text(l.estimationNoDamage, style: AppInteriorText.body(context)))
        else
          for (final (i, line) in e.lines.indexed) ...[
            if (i > 0) const SizedBox(height: AppInteriorLayout.gapSm),
            RiseIn.indexed(i + 2, child: PartCard(index: i, line: line, usedParts: _used)),
          ],
      ],
    );
  }
}
