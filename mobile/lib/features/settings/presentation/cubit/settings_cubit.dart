import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import 'settings_state.dart';

/// Langue et apparence de l'app, mémorisées entre deux lancements.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._repo) : super(const SettingsState());

  final SettingsRepository _repo;

  Future<void> load() async {
    final s = await _repo.load();
    emit(SettingsState(
      locale: Locale(s.languageCode),
      themeMode: s.darkMode ? ThemeMode.dark : ThemeMode.light,
    ));
  }

  Future<void> setLocale(Locale locale) => _update(state.copyWith(locale: locale));

  Future<void> setThemeMode(ThemeMode mode) => _update(state.copyWith(themeMode: mode));

  Future<void> _update(SettingsState next) async {
    emit(next);
    await _repo.save(AppSettings(
      languageCode: next.locale.languageCode,
      darkMode: next.themeMode == ThemeMode.dark,
    ));
  }
}
