import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/format/money_format.dart';
import '../../../../core/links/external_links.dart';
import '../../domain/entities/garage.dart';
import '../widgets/garage_tile.dart';

/// Écran 10 — Fiche garage : photo, nom, adresse, ouvert / fermé, horaires,
/// conseil d'envoyer l'estimation, « Appeler » et « Itinéraire ».
class GarageDetailPage extends StatelessWidget {
  const GarageDetailPage({super.key, required this.garage});

  final Garage garage;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final g = garage;
    final rating = (NumberFormat.decimalPattern(Localizations.localeOf(context).languageCode)
          ..minimumFractionDigits = 1
          ..maximumFractionDigits = 1)
        .format(g.rating);
    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        SizedBox(
          height: MsSize.headerPhoto + MediaQuery.paddingOf(context).top,
          child: Stack(fit: StackFit.expand, children: [
            Image.asset(MsImages.garageEntrance, fit: BoxFit.cover, excludeFromSemantics: true),
            PositionedDirectional(
              top: MediaQuery.paddingOf(context).top + MsSize.md,
              start: MsSize.md,
              child: MsBackButton(onDark: true, tooltip: l.actionBack, onTap: () => context.pop()),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(MsSize.screenPadding),
          child: MsCascade(children: [
            Text(g.name, style: MsText.display(context)),
            const SizedBox(height: MsSize.xs),
            Text('${specialtyLabel(l, g.specialty)} · ★ $rating · ${formatKm(context, g.distanceKm)}',
                style: MsText.label(context)),
            // Adresse en lettres latines : isolée de gauche à droite (sinon « … Casablanca 45 » en arabe).
            Text('\u2066${g.address}\u2069', style: MsText.body(context)),
            const SizedBox(height: MsSize.md),
            Align(alignment: AlignmentDirectional.centerStart, child: _OpenBadge(garage: g)),
            const SizedBox(height: MsSize.xl),
            Text(l.garageHours, style: MsText.subtitle(context)),
            const SizedBox(height: MsSize.sm),
            _HoursRow(day: l.garageWeekdays, hours: '${g.opensAt} – ${g.closesAt}'),
            _HoursRow(day: l.garageSunday, hours: l.garageClosed),
            const SizedBox(height: MsSize.xl),
            Container(
              padding: const EdgeInsets.all(MsSize.lg),
              decoration: BoxDecoration(color: MsColors.black, borderRadius: BorderRadius.circular(MsSize.radiusSm)),
              child: Row(children: [
                const Icon(Icons.receipt_long_outlined, color: MsColors.gold, size: MsSize.icon),
                const SizedBox(width: MsSize.md),
                Expanded(child: Text(l.garageSendTip, style: MsText.body(context, color: MsColors.white))),
              ]),
            ),
            const SizedBox(height: MsSize.xl),
            Row(children: [
              Expanded(
                child: MsButton(
                  label: l.garageCall,
                  icon: Icons.call_outlined,
                  onTap: () => getIt<ExternalLinks>().call(g.phone),
                ),
              ),
              const SizedBox(width: MsSize.md),
              Expanded(
                child: MsButton(
                  label: l.garageDirections,
                  icon: Icons.directions_outlined,
                  tone: MsButtonTone.white,
                  onTap: () => getIt<ExternalLinks>().directions(g.address),
                ),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class _OpenBadge extends StatelessWidget {
  const _OpenBadge({required this.garage});
  final Garage garage;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final color = garage.isOpen ? MsColors.open : MsColors.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: MsSize.md, vertical: MsSize.xs),
      decoration: BoxDecoration(
        color: MsColors.card,
        borderRadius: BorderRadius.circular(MsSize.pill),
        border: Border.all(color: MsColors.border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: MsSize.dot, height: MsSize.dot, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: MsSize.sm),
        Text(garage.isOpen ? '${l.garageOpen} · ${l.garageClosesAt(garage.closesAt)}' : l.garageClosed,
            style: MsText.label(context, color: color)),
      ]),
    );
  }
}

class _HoursRow extends StatelessWidget {
  const _HoursRow({required this.day, required this.hours});
  final String day;
  final String hours;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: MsSize.xs),
        child: Row(children: [
          Expanded(child: Text(day, style: MsText.body(context))),
          Text('\u2066$hours\u2069', style: MsText.label(context, color: MsColors.black)),
        ]),
      );
}
