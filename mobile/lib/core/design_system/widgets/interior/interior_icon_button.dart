import 'package:flutter/material.dart';
import '../../app_interior_colors.dart';
import '../../app_spacing.dart';
import 'motion.dart';

/// Bouton carré arrondi (retour, réglages, effacer…). L'icône « retour »
/// se retourne automatiquement en arabe.
class InteriorIconButton extends StatelessWidget {
  const InteriorIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.semanticLabel,
    this.background,
    this.foreground,
  });

  const InteriorIconButton.back({
    super.key,
    required this.onTap,
    required this.semanticLabel,
    this.background,
    this.foreground,
  }) : icon = Icons.arrow_back_ios_new_rounded;

  final IconData icon;
  final VoidCallback onTap;
  final String semanticLabel;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final m = AppInteriorColors.of(context);
    return Pressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: Container(
        width: AppInteriorLayout.iconButton,
        height: AppInteriorLayout.iconButton,
        decoration: BoxDecoration(
          color: background ?? m.surface,
          borderRadius: BorderRadius.circular(AppRadius.xxl),
          boxShadow: background == null
              ? [BoxShadow(color: m.shadow, blurRadius: AppInteriorLayout.shadowBlur)]
              : null,
        ),
        child: Icon(icon, size: AppIconSize.md, color: foreground ?? m.ink),
      ),
    );
  }
}
