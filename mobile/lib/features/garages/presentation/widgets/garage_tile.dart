import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/format/money_format.dart';
import '../../domain/entities/garage.dart';

/// Nom traduit du métier d'un garagiste.
String specialtyLabel(AppLocalizations l, GarageSpecialty s) => switch (s) {
      GarageSpecialty.bodywork => l.garageSpecBodywork,
      GarageSpecialty.mechanics => l.garageSpecMechanics,
      GarageSpecialty.paint => l.garageSpecPaint,
    };

/// Carte d'un garagiste : nom, métier · quartier · distance, note, heure de fermeture.
class GarageTile extends StatelessWidget {
  const GarageTile({super.key, required this.garage, this.onTap});

  final Garage garage;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final rating = NumberFormat.decimalPattern(lang)
      ..minimumFractionDigits = 1
      ..maximumFractionDigits = 1;
    return Material(
      color: MsColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MsSize.radiusSm),
        side: const BorderSide(color: MsColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(MsSize.md),
          child: Row(children: [
            Container(
              width: MsSize.avatar,
              height: MsSize.avatar,
              decoration: BoxDecoration(color: MsColors.black, borderRadius: BorderRadius.circular(MsSize.md)),
              child: const Icon(Icons.build_outlined, color: MsColors.gold, size: MsSize.icon),
            ),
            const SizedBox(width: MsSize.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(garage.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: MsText.subtitle(context)),
                Text(
                  '${specialtyLabel(l, garage.specialty)} · ${garage.district} · ${formatKm(context, garage.distanceKm)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: MsText.caption(context),
                ),
              ]),
            ),
            const SizedBox(width: MsSize.sm),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.star_rounded, color: MsColors.gold, size: MsSize.lg),
                Text(rating.format(garage.rating), style: MsText.label(context, color: MsColors.black)),
              ]),
              Text(garage.isOpen ? l.garageClosesAt(garage.closesAt) : l.garageClosed,
                  style: MsText.caption(context, color: garage.isOpen ? MsColors.open : MsColors.textMuted)),
            ]),
          ]),
        ),
      ),
    );
  }
}
