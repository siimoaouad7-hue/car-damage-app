import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/widgets/widgets.dart';
import '../../domain/entities/estimation.dart';
import 'damage_line_tile.dart';
import 'price_summary.dart';

/// Résultat : photo, totaux neuf / occasion, détail des pièces.
class EstimationResultView extends StatelessWidget {
  const EstimationResultView({
    super.key,
    required this.estimation,
    required this.preview,
    required this.onRestart,
  });

  final Estimation estimation;
  final Uint8List? preview;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.xxl, AppSpacing.sm, AppSpacing.xxl, AppSpacing.xxxl),
      children: [
        if (preview != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xxl),
            child: SizedBox(
              height: AppLayout.previewHeight,
              child: Image.memory(preview!, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        PriceSummary(totalNew: estimation.totalNew, totalUsed: estimation.totalUsed),
        const SizedBox(height: AppSpacing.xxl),
        Text(l.estimationDamages, style: AppTextStyles.sectionTitle(context)),
        const SizedBox(height: AppSpacing.md),
        if (estimation.lines.isEmpty)
          AppCard(child: Text(l.estimationNoDamage, style: AppTextStyles.body(context)))
        else
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              children: [
                for (final (i, line) in estimation.lines.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  DamageLineTile(line: line),
                ],
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.xxl),
        AppPrimaryButton(label: l.estimationRestart, onTap: onRestart),
      ],
    );
  }
}
