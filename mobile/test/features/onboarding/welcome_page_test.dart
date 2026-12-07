import 'package:car_damage_app/core/design_system/ms_theme.dart';
import 'package:car_damage_app/features/onboarding/presentation/pages/welcome_page.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('bienvenue : 3 choix, message « sans compte », « Se connecter » ouvre la connexion',
      (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final router = GoRouter(initialLocation: '/welcome', routes: [
      GoRoute(path: '/welcome', builder: (_, __) => const WelcomePage()),
      GoRoute(path: '/login', builder: (_, __) => const Text('page connexion')),
      GoRoute(path: '/register', builder: (_, __) => const Text('page inscription')),
    ]);
    await t.pumpWidget(MaterialApp.router(
      theme: MsTheme.light,
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ));
    await t.pump(const Duration(seconds: 8));
    expect(find.text('Entre de bonnes mains, dès la première photo'), findsOneWidget);
    expect(find.text('Créer un compte'), findsOneWidget);
    expect(find.text('Essayer sans compte'), findsOneWidget);
    expect(find.text("Un compte gratuit sera demandé pour recevoir l'estimation"), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.tap(find.text('Se connecter'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.text('page connexion'), findsOneWidget);
  });
}
