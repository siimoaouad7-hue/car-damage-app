import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/router/app_router.dart';
import '../widgets/verified_badge.dart';

/// Écran 2 — Bienvenue : photo du mécanicien (zoom lent) avec le badge
/// « garagistes vérifiés », puis une feuille claire avec les 3 choix.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      // Fond = couleur de la feuille : la feuille remonte de 24 sur la photo.
      backgroundColor: MsColors.background,
      body: Column(children: [
        Expanded(
          child: Stack(fit: StackFit.expand, children: [
            ClipRect(
              child: SlowZoom(
                child: Image.asset(MsImages.welcomeMechanic, fit: BoxFit.cover, alignment: Alignment.topCenter),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(MsSize.screenPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const MsLogo(),
                    const Spacer(),
                    VerifiedBadge(label: l.welcomeBadge),
                    const SizedBox(height: MsSize.xl),
                  ],
                ),
              ),
            ),
          ]),
        ),
        const _WelcomeSheet(),
      ]),
    );
  }
}

class _WelcomeSheet extends StatelessWidget {
  const _WelcomeSheet();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Container(
      // La feuille recouvre le bas de la photo (coins arrondis sur la photo).
      transform: Matrix4.translationValues(0, -MsSize.radiusLg, 0),
      decoration: const BoxDecoration(
        color: MsColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(MsSize.radiusLg)),
      ),
      padding: const EdgeInsets.fromLTRB(
          MsSize.screenPadding, MsSize.xl, MsSize.screenPadding, 0),
      child: SafeArea(
        top: false,
        child: MsCascade(children: [
          Text(l.welcomeTitle, style: MsText.title(context)),
          const SizedBox(height: MsSize.xl),
          MsButton(label: l.welcomeCreateAccount, onTap: () => context.go(AppRoutes.register)),
          const SizedBox(height: MsSize.md),
          MsButton(
            label: l.welcomeLogin,
            tone: MsButtonTone.white,
            onTap: () => context.go(AppRoutes.login),
          ),
          const SizedBox(height: MsSize.sm),
          // shortcut: mène à l'inscription tant que l'écran Scanner (6) n'existe pas.
          MsLink(label: l.welcomeTryGuest, onTap: () => context.go(AppRoutes.register)),
          Text(l.guestNotice, textAlign: TextAlign.center, style: MsText.caption(context)),
        ]),
      ),
    );
  }
}
