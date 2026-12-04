import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/widgets/widgets.dart';
import '../../../../core/router/app_router.dart';
import 'auth_showroom_header.dart';

/// Squelette commun à la connexion et à l'inscription : barre (retour +
/// marque), plateau showroom (Hero depuis l'accueil), surtitre, titre,
/// sous-titre, puis le contenu ; tout entre en cascade.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.children,
    this.plateauSize = AppAuthLayout.plateauSize,
  });

  final String eyebrow, title, subtitle;
  final List<Widget> children;
  final double plateauSize;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xxl, vertical: AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppLayout.maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    AppIconButton.back(
                      semanticLabel: l.actionBack,
                      onTap: () => context.go(AppRoutes.splash),
                    ),
                    const Spacer(),
                    Text(l.appBrand, style: AppTextStyles.logo.copyWith(color: c.muted)),
                  ]),
                  const SizedBox(height: AppSpacing.lg),
                  AuthShowroomHeader(size: plateauSize),
                  const SizedBox(height: AppSpacing.xxl),
                  StaggeredEntrance(
                    children: [
                      Text(eyebrow, style: AppTextStyles.eyebrow(context)),
                      const SizedBox(height: AppSpacing.md),
                      Semantics(
                        header: true,
                        child: Text(title, style: AppTextStyles.title(context)),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(subtitle, style: AppTextStyles.body(context)),
                      const SizedBox(height: AppSpacing.xxl),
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
