import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static final light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    extensions: const [AppColorScheme.light],
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF7A1F33),
      onPrimary: Color(0xFFFFFFFF),
      secondary: Color(0xFF3E2A2F),
      onSecondary: Color(0xFFFFFFFF),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF241418),
      error: Color(0xFFE53935),
      onError: Color(0xFFFFFFFF),
    ),
    scaffoldBackgroundColor: AppColorScheme.light.bg,
    fontFamily: 'Inter',
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFEEEAE6),
      foregroundColor: Color(0xFF241418),
      elevation: 0,
      centerTitle: true,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColorScheme.light.panel,
      indicatorColor: AppColorScheme.light.sel,
    ),
  );

  static final dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    extensions: const [AppColorScheme.dark],
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFD08E9C),
      onPrimary: Color(0xFF18161A),
      secondary: Color(0xFFD3CCCD),
      onSecondary: Color(0xFF18161A),
      surface: Color(0xFF1F1C21),
      onSurface: Color(0xFFF1ECE8),
      error: Color(0xFFE57373),
      onError: Color(0xFF18161A),
    ),
    scaffoldBackgroundColor: AppColorScheme.dark.bg,
    fontFamily: 'Inter',
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF18161A),
      foregroundColor: Color(0xFFF1ECE8),
      elevation: 0,
      centerTitle: true,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColorScheme.dark.panel,
      indicatorColor: AppColorScheme.dark.sel,
    ),
  );
}
