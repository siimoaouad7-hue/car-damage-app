import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/format/money_format.dart';
import '../../domain/entities/estimation.dart';

/// Une pièce : numéro (comme sur la photo), nom, état et fourchette
/// occasion – neuf ; le prix du choix actif est mis en avant.
class PartRow extends StatelessWidget {
  const PartRow({super.key, required this.index, required this.line, required this.usedParts});

  final int index;
  final EstimationLine line;
  final bool usedParts;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final (state, color) = switch (line.damage.severity) {
      DamageSeverity.severe => (l.severitySevere, MsColors.damage),
      DamageSeverity.moderate => (l.severityModerate, MsColors.goldDark),
      DamageSeverity.light => (l.severityLight, MsColors.open),
    };
    TextStyle price(bool active) =>
        active ? MsText.label(context, color: MsColors.black) : MsText.caption(context);
    return Container(
      padding: const EdgeInsets.all(MsSize.md),
      decoration: BoxDecoration(
        color: MsColors.card,
        borderRadius: BorderRadius.circular(MsSize.radiusSm),
        border: Border.all(color: MsColors.border),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: MsSize.avatar,
          height: MsSize.avatar,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: MsColors.black, borderRadius: BorderRadius.circular(MsSize.md)),
          child: Text('${index + 1}', style: MsText.subtitle(context, color: MsColors.gold)),
        ),
        const SizedBox(width: MsSize.md),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(line.nameFor(lang), style: MsText.subtitle(context)),
            Text(state, style: MsText.caption(context, color: color)),
            const SizedBox(height: MsSize.xs),
            Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(formatMad(context, line.priceUsed), style: price(usedParts)),
              Text(' – ', style: MsText.caption(context)),
              Text(formatMad(context, line.priceNew), style: price(!usedParts)),
            ]),
          ]),
        ),
      ]),
    );
  }
}
