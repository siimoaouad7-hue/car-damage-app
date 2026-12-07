import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/router/app_router.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../garages/presentation/cubit/garages_cubit.dart';
import '../../../garages/presentation/widgets/garage_tile.dart';
import '../../../settings/presentation/widgets/settings_sheet.dart';
import 'scan_card.dart';

/// Écran 5 — Accueil : salutation, carte « Scanner / Galerie » et
/// garagistes ouverts les plus proches.
class HomeDashboard extends StatelessWidget {
  const HomeDashboard({super.key, required this.onCamera, required this.onGallery});

  final VoidCallback onCamera;
  final VoidCallback onGallery;

  /// Nombre de garagistes montrés sur l'accueil (la liste complète est dans l'onglet).
  static const _garagesShown = 3;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final name = context.select<AuthBloc, String>(
        (b) => switch (b.state) { AuthSuccess(:final user) => user.fullName.trim(), _ => '' });
    final firstName = name.split(RegExp(r'\s+')).first;
    final garages = context.watch<GaragesCubit>().state.where((g) => g.isOpen).take(_garagesShown);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(MsSize.screenPadding),
        children: [
          Row(children: [
            const MsLogo(onDark: false),
            const Spacer(),
            _Initials(name: name, tooltip: l.settingsTitle, onTap: () => showSettingsSheet(context)),
          ]),
          const SizedBox(height: MsSize.xl),
          MsCascade(children: [
            Text(firstName.isEmpty ? l.homeHelloAnon : l.homeHello(firstName), style: MsText.display(context)),
            const SizedBox(height: MsSize.xs),
            Text(l.homeQuestion, style: MsText.body(context)),
            const SizedBox(height: MsSize.xl),
            ScanCard(onCamera: onCamera, onGallery: onGallery),
            const SizedBox(height: MsSize.xl),
            Text(l.homeNearbyGarages, style: MsText.subtitle(context)),
            const SizedBox(height: MsSize.md),
            Column(children: [
              for (final g in garages)
                Padding(padding: const EdgeInsets.only(bottom: MsSize.sm), child: GarageTile(garage: g, onTap: () => context.push(AppRoutes.garage, extra: g))),
            ]),
          ]),
        ],
      ),
    );
  }
}

/// Pastille ronde avec les initiales ; ouvre les réglages.
class _Initials extends StatelessWidget {
  const _Initials({required this.name, required this.tooltip, required this.onTap});

  final String name;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final initials = name.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).take(2).map((w) => w[0]).join().toUpperCase();
    return Tooltip(
      message: tooltip,
      child: Material(
        color: MsColors.black,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: MsSize.avatar,
            child: Center(
              child: initials.isEmpty
                  ? const Icon(Icons.person_outline_rounded, color: MsColors.gold, size: MsSize.icon)
                  : Text(initials, style: MsText.label(context, color: MsColors.gold)),
            ),
          ),
        ),
      ),
    );
  }
}
