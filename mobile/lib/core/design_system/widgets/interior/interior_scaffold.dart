import 'package:flutter/material.dart';
import '../../app_interior_colors.dart';
import '../../app_interior_text.dart';
import '../../app_spacing.dart';

/// Squelette des écrans intérieurs : fond crème, en-tête (bouton à gauche
/// optionnel, titre, actions à droite — inversé en arabe), contenu.
class InteriorScaffold extends StatelessWidget {
  const InteriorScaffold({
    super.key,
    required this.body,
    this.title,
    this.subtitle,
    this.header,
    this.leading,
    this.actions = const [],
    this.bottom,
  });

  final String? title;
  final String? subtitle;

  /// En-tête personnalisé (remplace titre + sous-titre).
  final Widget? header;
  final Widget? leading;
  final List<Widget> actions;
  final Widget body;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final m = AppInteriorColors.of(context);
    return Scaffold(
      backgroundColor: m.canvas,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.maxPageWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                      AppInteriorLayout.pagePadding, AppInteriorLayout.pageTop,
                      AppInteriorLayout.pagePadding, AppSpacing.md),
                  child: Row(
                    children: [
                      if (leading != null) ...[leading!, const SizedBox(width: AppSpacing.md)],
                      Expanded(child: header ?? _TitleBlock(title: title, subtitle: subtitle)),
                      for (final a in actions) ...[const SizedBox(width: AppSpacing.sm), a],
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
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({this.title, this.subtitle});
  final String? title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null) Text(title!, style: AppInteriorText.title(context)),
          if (subtitle != null) Text(subtitle!, style: AppInteriorText.caption(context)),
        ],
      );
}
