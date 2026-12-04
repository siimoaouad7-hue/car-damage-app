import 'package:flutter/material.dart';

class AppSettings {
  const AppSettings({
    this.locale = const Locale('fr'),
    this.themeMode = ThemeMode.light,
  });

  final Locale locale;
  final ThemeMode themeMode;
}
