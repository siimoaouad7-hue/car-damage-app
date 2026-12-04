import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../widgets/splash_showroom.dart';
import '../widgets/splash_content.dart';
import '../widgets/splash_menu.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool _menuOpen = false;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final l = AppLocalizations.of(context)!;
    final size = MediaQuery.of(context).size;

    // Taille du plateau : 77 % de la largeur, max 300 (prototype : 300 / 390)
    final platSize = math.min(
      size.width * AppSplashLayout.plateauWidthRatio,
      AppSplashLayout.plateauMaxSize,
    );
    // Plateau centré horizontalement (prototype : left 45 sur 390 = centré)
    final platStart = (size.width - platSize) / 2;
    final platTop = size.height * AppSplashLayout.plateauTopRatio;

    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(
        children: [
          // ── Plateau showroom ───────────────────────────────────────────────
          PositionedDirectional(
            start: platStart,
            top: platTop,
            width: platSize,
            height: platSize,
            child: const SplashShowroom(),
          ),

          // ── En-tête : logo + bouton menu ──────────────────────────────────
          PositionedDirectional(
            top: AppSplashLayout.headerTop,
            start: AppSpacing.xxl,
            end: AppSpacing.lg,
            child: Row(
              children: [
                Text(l.appBrand, style: AppTextStyles.logo.copyWith(color: c.fg)),
                const Spacer(),
                _MenuButton(
                  colors: c,
                  label: l.menuPreferences,
                  onTap: () => setState(() => _menuOpen = true),
                ),
              ],
            ),
          ),

          // ── Textes + boutons (bas de page) ────────────────────────────────
          PositionedDirectional(
            start: AppSpacing.xxl,
            end: AppSpacing.xxl,
            top: size.height * AppSplashLayout.contentTopRatio,
            bottom: AppSpacing.xxxl,
            child: const SplashContent(),
          ),

          // ── Menu Préférences ───────────────────────────────────────────────
          if (_menuOpen)
            Positioned.fill(
              child: SplashMenu(onClose: () => setState(() => _menuOpen = false)),
            ),
        ],
      ),
    );
  }
}

// ── Bouton ⋯ ──────────────────────────────────────────────────────────────────

class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.colors, required this.label, required this.onTap});

  final AppColorScheme colors;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: AppSplashLayout.menuButtonSize,
          height: AppSplashLayout.menuButtonSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: colors.line),
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Dot(color: colors.fg),
                const SizedBox(width: AppSplashLayout.menuDotGap),
                _Dot(color: colors.fg),
                const SizedBox(width: AppSplashLayout.menuDotGap),
                _Dot(color: colors.fg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: AppSplashLayout.menuDotSize,
    height: AppSplashLayout.menuDotSize,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}
