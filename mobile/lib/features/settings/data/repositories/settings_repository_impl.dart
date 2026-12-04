import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SharedPreferences? _prefs;

  Future<SharedPreferences> _get() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  @override
  Future<AppSettings> load() async {
    final p = await _get();
    final lang = p.getString('locale') ?? 'fr';
    final dark = p.getBool('dark') ?? false;
    return AppSettings(
      locale: Locale(lang),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    );
  }

  @override
  Future<void> save(AppSettings s) async {
    final p = await _get();
    await p.setString('locale', s.locale.languageCode);
    await p.setBool('dark', s.themeMode == ThemeMode.dark);
  }
}
