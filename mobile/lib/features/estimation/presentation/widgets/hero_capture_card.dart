import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_interior_colors.dart';
import '../../../../core/design_system/app_interior_text.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/interior/interior.dart';

/// Carte principale bleu Majorelle : motif zellige qui glisse, badge,
/// question, voiture qui flotte, et deux choix côte à côte :
/// photo instantanée (caméra) ou import depuis la galerie.
class HeroCaptureCard extends StatelessWidget {
  const HeroCaptureCard({super.key, required this.onCamera, required this.onGallery});

  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final m = AppInteriorColors.of(context);
    return PopIn(
      child: Container(
        height: AppInteriorLayout.heroHeight,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: m.hero,
          borderRadius: BorderRadius.circular(AppInteriorLayout.heroRadius),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: AnimatedZellige(starColor: m.saffron, ringColor: m.onHero)),
            PositionedDirectional(
              end: AppSpacing.lg,
              top: AppSpacing.xxxl + AppSpacing.xl,
              child: ExcludeSemantics(
                child: Bob(
                  child: Icon(Icons.directions_car_outlined,
                      size: AppInteriorLayout.heroCarIcon, color: m.saffron),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.tight),
                    decoration: BoxDecoration(color: m.saffron, borderRadius: BorderRadius.circular(AppRadius.pill)),
                    child: Text(l.homeHeroBadge, style: AppInteriorText.badge(context, color: m.onSaffron)),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: AppInteriorLayout.heroTextWidth,
                    child: Text(l.homeHeroTitle, style: AppInteriorText.hero(context, color: m.onHero)),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      // Plus de place pour le libellé le plus long (photo instantanée).
                      Expanded(
                        flex: 3,
                        child: _HeroAction(
                          label: l.estimationTakePhoto,
                          icon: Icons.photo_camera_outlined,
                          filled: true,
                          onTap: onCamera,
                        ),
                      ),
                      const SizedBox(width: AppInteriorLayout.gapSm),
                      Expanded(
                        flex: 2,
                        child: _HeroAction(
                          label: l.homeGallery,
                          icon: Icons.photo_library_outlined,
                          filled: false,
                          onTap: onGallery,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroAction extends StatelessWidget {
  const _HeroAction({required this.label, required this.icon, required this.filled, required this.onTap});
  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final m = AppInteriorColors.of(context);
    final fg = filled ? m.hero : m.onHero;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        height: AppInteriorLayout.actionHeight,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: filled ? m.onHero : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: filled ? null : Border.all(color: m.onHero.withValues(alpha: 0.7), width: 1.5),
        ),
        child: ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: AppIconSize.md, color: fg),
              const SizedBox(width: AppSpacing.sm),
              // Rétrécit légèrement plutôt que de couper le texte (« … »).
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, maxLines: 1, style: AppInteriorText.button(context).copyWith(color: fg)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
