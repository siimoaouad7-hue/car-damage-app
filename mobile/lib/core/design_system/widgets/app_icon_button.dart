import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_spacing.dart';

/// Petit bouton carré à bord fin (retour, rafraîchir, effacer…).
/// L'icône « retour » se retourne automatiquement en arabe (RTL).
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.semanticLabel,
  });

  /// Bouton retour, orienté selon le sens de lecture.
  const AppIconButton.back({super.key, required this.onTap, required this.semanticLabel})
      : icon = Icons.arrow_back_ios_new_rounded;

  final IconData icon;
  final VoidCallback onTap;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: AppSpacing.backBtnSize,
          height: AppSpacing.backBtnSize,
          decoration: BoxDecoration(
            color: c.panel,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: c.line),
          ),
          child: Icon(icon, size: AppIconSize.xs, color: c.soft),
        ),
      ),
    );
  }
}
