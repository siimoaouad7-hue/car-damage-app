import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

/// Préférences stockées localement (SharedPreferences injecté).
class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._prefs);

  final SharedPreferences _prefs;

  static const _kLocale = 'locale';
  static const _kDark = 'dark';

  @override
  Future<AppSettings> load() async => AppSettings(
        languageCode: _prefs.getString(_kLocale) ?? const AppSettings().languageCode,
        darkMode: _prefs.getBool(_kDark) ?? const AppSettings().darkMode,
      );

  @override
  Future<void> save(AppSettings s) async {
    await _prefs.setString(_kLocale, s.languageCode);
    await _prefs.setBool(_kDark, s.darkMode);
  }
}
