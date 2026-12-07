import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import 'settings_state.dart';

/// Langue de l'app, mémorisée entre deux lancements. (Pas de choix clair /
/// sombre : la charte MaScan fixe le fond de chaque écran.)
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._repo) : super(const SettingsState());

  final SettingsRepository _repo;

  Future<void> load() async {
    final s = await _repo.load();
    emit(SettingsState(locale: Locale(s.languageCode)));
  }

  Future<void> setLocale(Locale locale) async {
    emit(SettingsState(locale: locale));
    await _repo.save(AppSettings(languageCode: locale.languageCode));
  }
}
