import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/format/money_format.dart';
import '../../../estimation/domain/entities/estimation.dart';
import 'history_detail_sheet.dart';

/// Un scan passé : nombre de pièces (carré noir), pièces, date, total neuf
/// et occasion. Ouvre le détail.
class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key, required this.estimation});
  final Estimation estimation;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final date = estimation.createdAt;
    final lang = Localizations.localeOf(context).languageCode;
    return Material(
      color: MsColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MsSize.radiusSm),
        side: const BorderSide(color: MsColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showHistoryDetail(context, estimation),
        child: Padding(
          padding: const EdgeInsets.all(MsSize.md),
          child: Row(children: [
            Container(
              width: MsSize.avatar,
              height: MsSize.avatar,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: MsColors.black, borderRadius: BorderRadius.circular(MsSize.md)),
              child: Text('${estimation.lines.length}', style: MsText.subtitle(context, color: MsColors.gold)),
            ),
            const SizedBox(width: MsSize.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  estimation.lines.isEmpty
                      ? l.historyPartsCount(0)
                      : estimation.lines.map((e) => e.nameFor(lang)).join(l.listSeparator),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: MsText.subtitle(context),
                ),
                Text(
                  [if (date != null) formatShortDate(context, date), l.historyPartsCount(estimation.lines.length)]
                      .join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: MsText.caption(context),
                ),
              ]),
            ),
            const SizedBox(width: MsSize.sm),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(formatMad(context, estimation.totalNew), style: MsText.subtitle(context)),
              Text(formatMad(context, estimation.totalUsed), style: MsText.caption(context)),
            ]),
          ]),
        ),
      ),
    );
  }
}
