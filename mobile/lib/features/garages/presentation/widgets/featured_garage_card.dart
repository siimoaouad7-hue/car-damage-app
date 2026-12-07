import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/format/money_format.dart';
import '../../domain/entities/garage.dart';
import 'garage_tile.dart';

/// Garagiste mis en avant (le plus proche ouvert) : carte noire avec
/// « Appeler » et « Itinéraire ».
class FeaturedGarageCard extends StatelessWidget {
  const FeaturedGarageCard({
    super.key,
    required this.garage,
    required this.onCall,
    required this.onDirections,
    this.onTap,
  });

  final Garage garage;
  final VoidCallback onCall;
  final VoidCallback onDirections;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Material(
      color: MsColors.black,
      borderRadius: BorderRadius.circular(MsSize.radiusLg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(MsSize.screenPadding),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.garageNearest.toUpperCase(), style: MsText.eyebrow(context, color: MsColors.gold)),
            const SizedBox(height: MsSize.sm),
            Text(garage.name, style: MsText.title(context, color: MsColors.white)),
            const SizedBox(height: MsSize.xs),
            Text(
              '${specialtyLabel(l, garage.specialty)} · ${garage.district} · ${formatKm(context, garage.distanceKm)}',
              style: MsText.body(context, color: MsColors.onDarkSecondary),
            ),
            Text('${l.garageOpen} · ${l.garageClosesAt(garage.closesAt)}',
                style: MsText.label(context, color: MsColors.gold)),
            const SizedBox(height: MsSize.lg),
            Row(children: [
              Expanded(
                child: MsButton(label: l.garageCall, icon: Icons.call_outlined, tone: MsButtonTone.gold, onTap: onCall),
              ),
              const SizedBox(width: MsSize.md),
              Expanded(
                child: MsButton(
                  label: l.garageDirections,
                  icon: Icons.directions_outlined,
                  tone: MsButtonTone.white,
                  onTap: onDirections,
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
