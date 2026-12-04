import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/widgets/widgets.dart';
import '../../../../core/format/money_format.dart';
import '../../../estimation/domain/entities/estimation.dart';
import 'history_detail_sheet.dart';

/// Une estimation passée : date, nombre de pièces, totaux.
class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key, required this.estimation});
  final Estimation estimation;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final c = AppColorScheme.of(context);
    final date = estimation.createdAt;
    final lang = Localizations.localeOf(context).languageCode;
    return GestureDetector(
      onTap: () => showHistoryDetail(context, estimation),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (date != null)
                    Text(formatShortDate(context, date).toUpperCase(),
                        style: AppTextStyles.menuHeader(context)),
                  const SizedBox(height: AppSpacing.xs),
                  Text(l.historyPartsCount(estimation.lines.length),
                      style: AppTextStyles.itemTitle(context)),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    estimation.lines.map((e) => e.nameFor(lang)).join(l.listSeparator),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption(context),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(formatMad(context, estimation.totalNew),
                    style: AppTextStyles.itemTitle(context).copyWith(color: c.accentUi)),
                const SizedBox(height: AppSpacing.xs),
                Text(formatMad(context, estimation.totalUsed),
                    style: AppTextStyles.caption(context)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
