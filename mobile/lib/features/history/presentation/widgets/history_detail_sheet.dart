import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../../estimation/presentation/widgets/damage_line_tile.dart';
import '../../../estimation/presentation/widgets/price_summary.dart';
import '../../../estimation/domain/entities/estimation.dart';

/// Détail d'une estimation dans une feuille du bas.
Future<void> showHistoryDetail(BuildContext context, Estimation e) {
  final c = AppColorScheme.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: c.bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
    ),
    builder: (ctx) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(AppSpacing.xxl),
        children: [
          Text(AppLocalizations.of(ctx)!.historyDetail, style: AppTextStyles.sectionTitle(ctx)),
          const SizedBox(height: AppSpacing.lg),
          PriceSummary(totalNew: e.totalNew, totalUsed: e.totalUsed),
          const SizedBox(height: AppSpacing.md),
          for (final line in e.lines) DamageLineTile(line: line),
        ],
      ),
    ),
  );
}
