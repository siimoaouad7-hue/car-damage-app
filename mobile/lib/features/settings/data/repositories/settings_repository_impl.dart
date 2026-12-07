import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

/// Préférences stockées localement (SharedPreferences injecté).
class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._prefs);

  final SharedPreferences _prefs;

  static const _kLocale = 'locale';

  @override
  Future<AppSettings> load() async => AppSettings(
        languageCode: _prefs.getString(_kLocale) ?? const AppSettings().languageCode,
      );

  @override
  Future<void> save(AppSettings s) => _prefs.setString(_kLocale, s.languageCode);
}
