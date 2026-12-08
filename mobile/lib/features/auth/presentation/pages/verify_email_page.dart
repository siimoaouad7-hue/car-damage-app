import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/links/external_links.dart';
import '../../../../core/router/app_router.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../widgets/auth_failure_listener.dart';
import '../widgets/resend_countdown.dart';

/// Écran 4 — Vérification de l'e-mail. Vérifie régulièrement si le lien a
/// été ouvert : dès que c'est le cas, l'utilisateur arrive à l'accueil.
class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key, required this.email});

  final String email;

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  late final Timer _poll;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthBloc>();
    _poll = Timer.periodic(MsDurations.verifyPoll, (_) => auth.add(EmailVerificationChecked()));
  }

  @override
  void dispose() {
    _poll.cancel();
    super.dispose();
  }

  /// Autre adresse : on quitte ce compte non confirmé et on revient à l'inscription.
  void _changeAddress() {
    context.read<AuthBloc>().add(LogoutRequested());
    context.go(AppRoutes.register);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final email = widget.email;
    return AuthResultListener(child: Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(MsSize.screenPadding),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              MsBackButton(tooltip: l.actionBack, onTap: _changeAddress),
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
              MsLink(label: l.verifyChangeAddress, onTap: _changeAddress),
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
              ResendCountdown(onResend: () => context.read<AuthBloc>().add(VerificationEmailResent())),
            ]),
          ]),
        ),
      ),
    ));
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
