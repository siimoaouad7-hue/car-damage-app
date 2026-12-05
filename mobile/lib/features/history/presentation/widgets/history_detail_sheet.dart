import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_interior_colors.dart';
import '../../../../core/design_system/app_interior_text.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/interior/interior.dart';
import '../../../estimation/domain/entities/estimation.dart';
import '../../../estimation/presentation/widgets/estimation_summary.dart';

/// Détail d'une estimation passée, dans une feuille du bas : même total
/// animé (neuf / occasion) et mêmes cartes de pièces que le résultat.
Future<void> showHistoryDetail(BuildContext context, Estimation e) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppInteriorColors.of(context).canvas,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppInteriorLayout.heroRadius)),
    ),
    builder: (ctx) => InteriorTheme(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.all(AppInteriorLayout.pagePadding),
          children: [
            Text(AppLocalizations.of(ctx)!.historyDetail, style: AppInteriorText.headline(ctx)),
            const SizedBox(height: AppInteriorLayout.gap),
            EstimationSummary(estimation: e),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    ),
  );
}
