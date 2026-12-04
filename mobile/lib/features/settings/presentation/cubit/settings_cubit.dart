import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._repo) : super(const SettingsState());

  final SettingsRepository _repo;

  Future<void> load() async {
    final s = await _repo.load();
    emit(SettingsState(locale: s.locale, themeMode: s.themeMode));
  }

  Future<void> setLocale(Locale locale) async {
    final next = state.copyWith(locale: locale);
    emit(next);
    await _repo.save(AppSettings(locale: next.locale, themeMode: next.themeMode));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final next = state.copyWith(themeMode: mode);
    emit(next);
    await _repo.save(AppSettings(locale: next.locale, themeMode: next.themeMode));
  }
}
