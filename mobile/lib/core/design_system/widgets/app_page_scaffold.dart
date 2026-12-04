import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';
import 'app_backdrop.dart';
import 'app_page_header.dart';

/// Squelette des écrans connectés : fond + décor showroom, surtitre,
/// titre avec trait bordeaux, actions à droite (à gauche en arabe),
/// puis le contenu. Remplace l'AppBar Material par défaut.
class AppPageScaffold extends StatelessWidget {
  const AppPageScaffold({
    super.key,
    required this.title,
    required this.body,
    this.eyebrow,
    this.subtitle,
    this.actions = const [],
    this.bottom,
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final List<Widget> actions;
  final Widget body;

  /// Zone fixe en bas (ex. barre de saisie du chat).
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(
        children: [
          const Positioned.fill(child: AppBackdrop()),
          SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppLayout.maxPageWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                          AppSpacing.xxl, AppSpacing.xxl, AppSpacing.lg, AppSpacing.lg),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (eyebrow != null) ...[
                                  Text(eyebrow!, style: AppTextStyles.eyebrow(context)),
                                  const SizedBox(height: AppSpacing.sm),
                                ],
                                AppPageHeader(title: title, subtitle: subtitle),
                              ],
                            ),
                          ),
                          for (final a in actions) ...[
                            const SizedBox(width: AppSpacing.sm),
                            a,
                          ],
                        ],
                      ),
                    ),
                    Expanded(child: body),
                    if (bottom != null) bottom!,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
