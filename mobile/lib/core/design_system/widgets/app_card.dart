import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_spacing.dart';

/// Panneau blanc (clair) / anthracite (sombre) à bord fin et ombre douce.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.xxl),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: c.panel,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        border: Border.all(color: c.line),
        boxShadow: [
          BoxShadow(
            color: c.fg.withValues(alpha: 0.06),
            blurRadius: AppLayout.cardShadowBlur,
            offset: const Offset(0, AppLayout.cardShadowY),
          ),
        ],
      ),
      child: child,
    );
  }
}
