import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/router/app_router.dart';
import '../../../settings/presentation/widgets/language_switch.dart';
import '../widgets/intro_scan_zone.dart';

/// Écran 1 — Intro (sombre) : photo de l'atelier qui zoome lentement, scan
/// de la voiture, titre avec un trait or qui se trace, bouton « Commencer ».
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: MsColors.black,
      body: Stack(fit: StackFit.expand, children: [
        IntroScanZone(doneLabel: l.introScanDone),
        const _Shade(top: true),
        const _Shade(top: false),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(MsSize.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Row(children: [MsLogo(), Spacer(), LanguageSwitch()]),
                const Spacer(),
                Text(l.introTitle, style: MsText.display(context, color: MsColors.white)),
                const SizedBox(height: MsSize.md),
                const _GoldUnderline(),
                const SizedBox(height: MsSize.xl),
                MsButton(
                  label: l.introStart,
                  tone: MsButtonTone.gold,
                  onTap: () => context.go(AppRoutes.register),
                ),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}

/// Dégradé noir en haut (lisibilité du logo) ou en bas (titre et bouton).
class _Shade extends StatelessWidget {
  const _Shade({required this.top});

  final bool top;

  @override
  Widget build(BuildContext context) => Align(
        alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
        child: FractionallySizedBox(
          heightFactor: top ? 0.22 : 0.42,
          widthFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: top ? Alignment.topCenter : Alignment.bottomCenter,
                end: top ? Alignment.bottomCenter : Alignment.topCenter,
                colors: const [MsColors.scrim, MsColors.transparentBlack],
              ),
            ),
          ),
        ),
      );
}

/// Trait or qui se trace sous le titre (du début vers la fin de la ligne).
class _GoldUnderline extends StatelessWidget {
  const _GoldUnderline();

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: msMotion(context) ? 0 : 1, end: 1),
          duration: MsDurations.underline,
          curve: Curves.easeOutCubic,
          builder: (_, v, __) => Container(
            width: MsSize.underlineWidth * v,
            height: MsSize.cornerStroke,
            color: MsColors.gold,
          ),
        ),
      );
}
