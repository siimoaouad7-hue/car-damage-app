import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';

/// Carte noire de l'accueil : photo d'atelier assombrie, ligne or qui
/// balaie, et les deux entrées « Scanner » (caméra) / « Galerie ».
class ScanCard extends StatelessWidget {
  const ScanCard({super.key, required this.onCamera, required this.onGallery});

  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Container(
      height: MsSize.scanCardHeight,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: MsColors.black, borderRadius: BorderRadius.circular(MsSize.radiusLg)),
      child: Stack(children: [
        Positioned.fill(child: Image.asset(MsImages.introWorkshop, fit: BoxFit.cover, excludeFromSemantics: true)),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [MsColors.transparentBlack, MsColors.scrim],
              ),
            ),
          ),
        ),
        const ScanLine(),
        Padding(
          padding: const EdgeInsets.all(MsSize.xl),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Spacer(),
            Text(l.homeScanTitle, style: MsText.subtitle(context, color: MsColors.white)),
            const SizedBox(height: MsSize.lg),
            Row(children: [
              Expanded(
                child: MsButton(
                  label: l.homeScan,
                  icon: Icons.photo_camera_outlined,
                  tone: MsButtonTone.gold,
                  onTap: onCamera,
                ),
              ),
              const SizedBox(width: MsSize.md),
              Expanded(
                child: MsButton(
                  label: l.homeGallery,
                  icon: Icons.photo_library_outlined,
                  tone: MsButtonTone.white,
                  onTap: onGallery,
                ),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}
