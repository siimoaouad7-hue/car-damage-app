import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/links/external_links.dart';
import '../../../../core/router/app_router.dart';
import '../cubit/garages_cubit.dart';
import '../widgets/featured_garage_card.dart';
import '../widgets/garage_tile.dart';

/// Écran 9 — Garagistes : photo d'entrée de garage, nombre de garages
/// ouverts, le plus proche ouvert mis en avant, puis les autres.
class GaragesPage extends StatelessWidget {
  const GaragesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final garages = context.watch<GaragesCubit>().state;
    final open = garages.where((g) => g.isOpen).toList();
    final featured = open.isEmpty ? null : open.first;
    return ListView(padding: EdgeInsets.zero, children: [
      SizedBox(
        height: MsSize.headerPhoto + MediaQuery.paddingOf(context).top,
        child: Stack(fit: StackFit.expand, children: [
          Image.asset(MsImages.garageEntrance, fit: BoxFit.cover, excludeFromSemantics: true),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [MsColors.transparentBlack, MsColors.scrim],
              ),
            ),
          ),
          PositionedDirectional(
            start: MsSize.screenPadding,
            end: MsSize.screenPadding,
            bottom: MsSize.screenPadding,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.navGarages, style: MsText.display(context, color: MsColors.white)),
              const SizedBox(height: MsSize.xs),
              Text(l.garagesOpenCount(open.length), style: MsText.label(context, color: MsColors.gold)),
            ]),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.all(MsSize.screenPadding),
        child: MsCascade(children: [
          if (featured != null) ...[
            FeaturedGarageCard(
              garage: featured,
              onCall: () => getIt<ExternalLinks>().call(featured.phone),
              onDirections: () => getIt<ExternalLinks>().directions(featured.address),
              onTap: () => context.push(AppRoutes.garage, extra: featured),
            ),
            const SizedBox(height: MsSize.lg),
          ],
          for (final g in garages.where((g) => g != featured))
            Padding(padding: const EdgeInsets.only(bottom: MsSize.sm), child: GarageTile(garage: g, onTap: () => context.push(AppRoutes.garage, extra: g))),
        ]),
      ),
    ]);
  }
}
