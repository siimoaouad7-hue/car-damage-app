import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../cubit/garages_cubit.dart';
import '../widgets/garage_tile.dart';

/// Onglet Garagistes : liste complète (mise en forme finale à l'écran 9).
class GaragesPage extends StatelessWidget {
  const GaragesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final garages = context.watch<GaragesCubit>().state;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(MsSize.screenPadding),
        children: [
          Text(l.navGarages, style: MsText.display(context)),
          const SizedBox(height: MsSize.xl),
          for (final g in garages)
            Padding(padding: const EdgeInsets.only(bottom: MsSize.sm), child: GarageTile(garage: g)),
        ],
      ),
    );
  }
}
