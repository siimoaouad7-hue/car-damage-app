import 'package:car_damage_app/core/design_system/ms_theme.dart';
import 'package:car_damage_app/features/settings/domain/entities/app_settings.dart';
import 'package:car_damage_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:car_damage_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:car_damage_app/features/splash/presentation/pages/splash_page.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _Settings implements SettingsRepository {
  AppSettings saved = const AppSettings();
  @override
  Future<AppSettings> load() async => saved;
  @override
  Future<void> save(AppSettings s) async => saved = s;
}

Future<_Settings> _pump(WidgetTester t, {bool reduceMotion = false, String lang = 'fr'}) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final repo = _Settings();
  await t.pumpWidget(BlocProvider(
    create: (_) => SettingsCubit(repo),
    child: MaterialApp(
      theme: MsTheme.light,
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(size: const Size(390, 844), disableAnimations: reduceMotion),
        child: const SplashPage(),
      ),
    ),
  ));
  return repo;
}

void main() {
  testWidgets('intro : titre, bouton, et « Scan terminé » après 2,4 s', (t) async {
    await _pump(t);
    expect(find.text('Le bon prix, le bon garage'), findsOneWidget);
    expect(find.text('Commencer'), findsOneWidget);
    AnimatedOpacity tag() => t.widget<AnimatedOpacity>(
        find.ancestor(of: find.text('Scan terminé'), matching: find.byType(AnimatedOpacity)).first);
    expect(tag().opacity, 0);
    await t.pump(const Duration(milliseconds: 2500));
    expect(tag().opacity, 1);
    await t.pump(const Duration(seconds: 8)); // fin du zoom
  });

  testWidgets('animations réduites : tout est affiché d’emblée', (t) async {
    await _pump(t, reduceMotion: true);
    await t.pump();
    expect(t.widget<AnimatedOpacity>(
        find.ancestor(of: find.text('Scan terminé'), matching: find.byType(AnimatedOpacity)).first).opacity, 1);
  });

  testWidgets('arabe : textes traduits, langue mémorisée au tap', (t) async {
    final repo = await _pump(t, reduceMotion: true, lang: 'ar');
    expect(find.text('ابدأ'), findsOneWidget);
    await t.tap(find.text('EN'));
    await t.pump();
    expect(repo.saved.languageCode, 'en');
  });
}
