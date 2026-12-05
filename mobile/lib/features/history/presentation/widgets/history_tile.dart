import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_interior_colors.dart';
import '../../../../core/design_system/app_interior_text.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/interior/interior.dart';
import '../../../../core/format/money_format.dart';
import '../../../estimation/domain/entities/estimation.dart';
import 'history_detail_sheet.dart';

/// Une estimation passée : pastille du nombre de pièces, pièces, date,
/// total neuf et occasion. Ouvre le détail.
class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key, required this.estimation});
  final Estimation estimation;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final m = AppInteriorColors.of(context);
    final date = estimation.createdAt;
    final lang = Localizations.localeOf(context).languageCode;
    return Pressable(
      onTap: () => showHistoryDetail(context, estimation),
      child: InteriorCard(
        child: Row(
          children: [
            InteriorBadge(
              tint: m.infoTint,
              child: Text('${estimation.lines.length}',
                  style: AppInteriorText.badge(context, color: m.infoInk).copyWith(fontSize: 15)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    estimation.lines.isEmpty
                        ? l.historyPartsCount(0)
                        : estimation.lines.map((e) => e.nameFor(lang)).join(l.listSeparator),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppInteriorText.item(context),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    [
                      if (date != null) formatShortDate(context, date),
                      l.historyPartsCount(estimation.lines.length),
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppInteriorText.caption(context),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(formatMad(context, estimation.totalNew), style: AppInteriorText.price(context, color: m.hero)),
                Text(formatMad(context, estimation.totalUsed), style: AppInteriorText.caption(context)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
