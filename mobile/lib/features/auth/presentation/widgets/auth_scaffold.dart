import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/router/app_router.dart';

/// Squelette clair commun à la connexion et à l'inscription : retour +
/// logo, surtitre, titre, sous-titre, puis le contenu, le tout en cascade.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String eyebrow, title, subtitle;
  final List<Widget> children;

  static const _maxWidth = 480.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(MsSize.screenPadding),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    MsBackButton(
                      tooltip: l.actionBack,
                      onTap: () => context.go(AppRoutes.welcome),
                    ),
                    const Spacer(),
                    const MsLogo(onDark: false),
                  ]),
                  const SizedBox(height: MsSize.xxl),
                  MsCascade(
                    children: [
                      Text(eyebrow.toUpperCase(), style: MsText.eyebrow(context)),
                      const SizedBox(height: MsSize.sm),
                      Semantics(header: true, child: Text(title, style: MsText.display(context))),
                      const SizedBox(height: MsSize.sm),
                      Text(subtitle, style: MsText.body(context)),
                      const SizedBox(height: MsSize.xl),
                      ...children,
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
