import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../estimation/domain/entities/estimation.dart';
import '../../../estimation/presentation/widgets/estimation_summary.dart';

/// Détail d'un scan passé, dans une feuille du bas : même résumé que
/// l'écran d'estimation (la photo n'est pas gardée sur le téléphone).
Future<void> showHistoryDetail(BuildContext context, Estimation e) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: MsColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(MsSize.radiusLg)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.all(MsSize.screenPadding),
          children: [
            Text(AppLocalizations.of(ctx)!.historyDetail, style: MsText.title(ctx)),
            const SizedBox(height: MsSize.lg),
            EstimationSummary(estimation: e),
          ],
        ),
      ),
    );
