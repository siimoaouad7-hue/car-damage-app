import 'package:flutter/material.dart';
import '../../app_durations.dart';
import '../../app_interior_colors.dart';
import '../../app_interior_text.dart';
import '../../app_spacing.dart';
import 'motion.dart';

/// Une destination de la barre de navigation.
class InteriorNavItem {
  const InteriorNavItem({required this.icon, required this.label});
  final IconData icon;
  final String label;
}

/// Barre de navigation flottante en pilule : l'onglet actif s'élargit en
/// pastille bleue avec son libellé.
class InteriorNavBar extends StatelessWidget {
  const InteriorNavBar({super.key, required this.items, required this.index, required this.onSelected});

  final List<InteriorNavItem> items;
  final int index;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final m = AppInteriorColors.of(context);
    final duration = motionEnabled(context) ? AppInteriorDurations.toggle : Duration.zero;
    return SafeArea(
      top: false,
      // Marges égales des deux côtés : pas besoin de version « directionnelle ».
      minimum: const EdgeInsets.fromLTRB(
          AppInteriorLayout.pagePadding, 0, AppInteriorLayout.pagePadding, AppSpacing.md),
      // heightFactor 1 : la barre ne prend que sa propre hauteur (un Center
      // seul s'étirerait sur tout l'écran dans bottomNavigationBar).
      child: Align(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppLayout.maxPageWidth - AppInteriorLayout.pagePadding * 2),
          child: Container(
            height: AppInteriorLayout.navHeight,
            padding: const EdgeInsets.all(AppInteriorLayout.navPadding),
            decoration: BoxDecoration(
              color: m.surface,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              boxShadow: [BoxShadow(color: m.shadow, blurRadius: AppInteriorLayout.shadowBlur, offset: const Offset(0, AppInteriorLayout.shadowY))],
            ),
            child: Row(
              children: [
                for (final (i, item) in items.indexed)
                  Expanded(
                    flex: i == index ? 3 : 2,
                    child: Semantics(
                      selected: i == index,
                      child: Pressable(
                        onTap: () => onSelected(i),
                        semanticLabel: item.label,
                        child: AnimatedContainer(
                          duration: duration,
                          curve: Curves.easeOutCubic,
                          decoration: BoxDecoration(
                            color: i == index ? m.hero : Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: ExcludeSemantics(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(item.icon, size: AppIconSize.md, color: i == index ? m.onHero : m.inkSoft),
                                if (i == index) ...[
                                  const SizedBox(width: AppSpacing.sm),
                                  Flexible(
                                    child: Text(item.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppInteriorText.badge(context, color: m.onHero).copyWith(fontSize: 13)),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
