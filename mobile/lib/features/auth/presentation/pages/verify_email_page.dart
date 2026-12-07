import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/app_snackbar.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/links/external_links.dart';
import '../../../../core/router/app_router.dart';
import '../widgets/resend_countdown.dart';

/// Écran 4 — Vérification de l'e-mail. Entrera dans le parcours avec
/// Firebase (Phase 2) : aujourd'hui le serveur n'envoie pas de lien, le
/// renvoi affiche donc « bientôt ».
class VerifyEmailPage extends StatelessWidget {
  const VerifyEmailPage({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(MsSize.screenPadding),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              MsBackButton(tooltip: l.actionBack, onTap: () => context.go(AppRoutes.register)),
              const Spacer(),
              const MsLogo(onDark: false),
            ]),
            const SizedBox(height: MsSize.xxl * 2),
            MsCascade(crossAxisAlignment: CrossAxisAlignment.center, children: [
              const _MailTile(),
              const SizedBox(height: MsSize.xl),
              Text(l.verifyTitle, textAlign: TextAlign.center, style: MsText.display(context)),
              const SizedBox(height: MsSize.md),
              Text(l.verifyBody, textAlign: TextAlign.center, style: MsText.body(context)),
              const SizedBox(height: MsSize.xs),
              Text(email,
                  textAlign: TextAlign.center,
                  style: MsText.subtitle(context),
                  textDirection: TextDirection.ltr),
              MsLink(label: l.verifyChangeAddress, onTap: () => context.go(AppRoutes.register)),
              const SizedBox(height: MsSize.lg),
              SizedBox(
                width: double.infinity,
                child: MsButton(
                  label: l.verifyOpenMailbox,
                  icon: Icons.mail_outline_rounded,
                  onTap: () => getIt<ExternalLinks>().openMailbox(),
                ),
              ),
              const SizedBox(height: MsSize.sm),
              ResendCountdown(onResend: () => showAppInfo(context, l.verifyResendSoon)),
            ]),
          ]),
        ),
      ),
    );
  }
}

/// Carré noir avec l'icône mail et les 4 coins or.
class _MailTile extends StatelessWidget {
  const _MailTile();

  @override
  Widget build(BuildContext context) => Container(
        width: MsSize.iconTile,
        height: MsSize.iconTile,
        decoration: BoxDecoration(
          color: MsColors.black,
          borderRadius: BorderRadius.circular(MsSize.radiusSm),
        ),
        padding: const EdgeInsets.all(MsSize.md),
        child: const GoldCorners(
          child: Center(
            child: Icon(Icons.mail_outline_rounded, color: MsColors.gold, size: MsSize.iconLarge),
          ),
        ),
      );
}
