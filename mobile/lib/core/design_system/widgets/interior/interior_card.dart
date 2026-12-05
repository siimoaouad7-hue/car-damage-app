import 'package:flutter/material.dart';
import '../../app_interior_colors.dart';
import '../../app_spacing.dart';

/// Carte très arrondie à ombre douce (style Majorelle).
class InteriorCard extends StatelessWidget {
  const InteriorCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsetsDirectional.fromSTEB(18, 16, 18, 16),
    this.color,
    this.radius = AppInteriorLayout.cardRadius,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final m = AppInteriorColors.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? m.surface,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: m.shadow,
            blurRadius: AppInteriorLayout.shadowBlur,
            offset: const Offset(0, AppInteriorLayout.shadowY),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Pastille carrée arrondie (numéro, icône, initiales) sur fond teinté.
class InteriorBadge extends StatelessWidget {
  const InteriorBadge({super.key, required this.tint, required this.child});
  final Color tint;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: AppInteriorLayout.badgeSize,
        height: AppInteriorLayout.badgeSize,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tint,
          borderRadius: BorderRadius.circular(AppInteriorLayout.chipRadius),
        ),
        child: child,
      );
}
