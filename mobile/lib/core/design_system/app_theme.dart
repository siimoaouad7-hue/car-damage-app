import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_interior_colors.dart';
import 'app_interior_text.dart';

/// Thèmes Material de toute l'app, dérivés de la palette unique « Majorelle ».
/// Aucune couleur n'est redéfinie ici : tout vient d'AppColorScheme.
class AppTheme {
  AppTheme._();

  static final light = _build(AppColorScheme.light, AppInteriorColors.light, Brightness.light);
  static final dark = _build(AppColorScheme.dark, AppInteriorColors.dark, Brightness.dark);

  static ThemeData _build(AppColorScheme c, AppInteriorColors m, Brightness b) {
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
      extensions: [c, m],
      scaffoldBackgroundColor: c.bg,
      fontFamily: AppFonts.interiorLatin,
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
