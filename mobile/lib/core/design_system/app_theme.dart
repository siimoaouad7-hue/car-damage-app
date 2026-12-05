import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_interior_colors.dart';
import 'app_interior_text.dart';

/// Thèmes Material dérivés de la palette « Platine et bordeaux ».
/// Aucune couleur n'est redéfinie ici : tout vient d'AppColorScheme.
class AppTheme {
  AppTheme._();

  static final light = _build(AppColorScheme.light, Brightness.light);
  static final dark = _build(AppColorScheme.dark, Brightness.dark);

  /// Intérieur de l'app (après connexion) : style « Majorelle ».
  static final interiorLight = _interior(AppInteriorColors.light, Brightness.light);
  static final interiorDark = _interior(AppInteriorColors.dark, Brightness.dark);

  /// Même structure que les autres thèmes : les widgets communs (messages,
  /// chargement, feuilles du bas) suivent la palette Majorelle sans changement.
  static ThemeData _interior(AppInteriorColors m, Brightness b) {
    final c = AppColorScheme(
      bg: m.canvas, fg: m.ink, muted: m.inkSoft, second: m.ink, line: m.line,
      ring: m.line, strong: m.ink, soft: m.inkSoft, accent: m.hero,
      glow: m.hero.withValues(alpha: 0.08), eyebrow: m.terracotta,
      btnBg: m.hero, btnFg: m.onHero, panel: m.surface, sel: m.infoTint,
      accentUi: m.hero, scrim: m.shadow,
    );
    final base = _build(c, b);
    return base.copyWith(
      extensions: [c, m],
      textTheme: base.textTheme.apply(fontFamily: AppFonts.interiorLatin),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: m.canvas),
    );
  }

  static ThemeData _build(AppColorScheme c, Brightness b) {
    final scheme = ColorScheme(
      brightness: b,
      primary: c.btnBg,
      onPrimary: c.btnFg,
      secondary: c.accentUi,
      onSecondary: c.panel,
      surface: c.panel,
      onSurface: c.fg,
      error: AppColorScheme.errorText,
      onError: AppColorScheme.errorBg,
    );
    TextStyle navLabel(Set<WidgetState> s) => TextStyle(
          fontSize: 12,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
          color: s.contains(WidgetState.selected) ? c.fg : c.muted,
        );
    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      extensions: [c],
      scaffoldBackgroundColor: c.bg,
      fontFamily: 'Inter',
      dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.accentUi),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.accentUi,
        selectionColor: c.accentUi.withValues(alpha: 0.2),
        selectionHandleColor: c.accentUi,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.panel,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.sel,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(navLabel),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
              color: s.contains(WidgetState.selected) ? c.accentUi : c.soft,
            )),
      ),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: c.bg),
      appBarTheme: AppBarTheme(
        backgroundColor: c.bg,
        foregroundColor: c.fg,
        elevation: 0,
        centerTitle: true,
      ),
    );
  }
}
