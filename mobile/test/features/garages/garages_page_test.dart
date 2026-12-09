import 'package:car_damage_app/core/design_system/ms_theme.dart';
import 'package:car_damage_app/core/di/injection.dart';
import 'package:car_damage_app/core/links/external_links.dart';
import 'package:car_damage_app/features/garages/data/repositories/sample_garage_repository.dart';
import 'package:car_damage_app/features/garages/domain/entities/garage.dart';
import 'package:car_damage_app/features/garages/presentation/pages/garage_detail_page.dart';
import 'package:car_damage_app/features/garages/domain/usecases/get_nearby_garages.dart';
import 'package:car_damage_app/features/garages/presentation/cubit/garages_cubit.dart';
import 'package:car_damage_app/features/garages/presentation/pages/garages_page.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _Links implements ExternalLinks {
  final calls = <String>[];
  @override
  Future<void> call(String phone) async => calls.add('tel $phone');
  @override
  Future<void> directions(String destination) async => calls.add('maps $destination');
  @override
  Future<void> openMailbox() async {}
  @override
  Future<void> openWeb(String url) async => calls.add('web $url');
}

void main() {
  testWidgets('garagistes : nombre d\'ouverts, le plus proche mis en avant avec Appeler / Itinéraire', (t) async {
    t.view.physicalSize = const Size(390, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final links = _Links();
    getIt.registerSingleton<ExternalLinks>(links);
    addTearDown(getIt.reset);
    await t.pumpWidget(BlocProvider(
      create: (_) => GaragesCubit(GetNearbyGarages(const SampleGarageRepository()))..load(),
      child: MaterialApp(
        theme: MsTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: GaragesPage()),
      ),
    ));
    await t.pump(const Duration(seconds: 2));
    expect(find.text('3 garages ouverts'), findsOneWidget);
    expect(find.text('Ouvert · Ferme à 19:00'), findsOneWidget); // le plus proche
    expect(find.text('Fermé'), findsOneWidget);
    await t.tap(find.text('Appeler'));
    await t.tap(find.text('Itinéraire'));
    expect(links.calls, ['tel +212500000001', 'maps 12 rue des Orangers, Maârif, Casablanca']);
  });

  testWidgets('fiche garage : ouverte depuis la liste, horaires et retour', (t) async {
    t.view.physicalSize = const Size(390, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    getIt.registerSingleton<ExternalLinks>(_Links());
    addTearDown(getIt.reset);
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, __) => const Scaffold(body: GaragesPage())),
      GoRoute(path: '/garage', builder: (_, s) => GarageDetailPage(garage: s.extra! as Garage)),
    ]);
    await t.pumpWidget(BlocProvider(
      create: (_) => GaragesCubit(GetNearbyGarages(const SampleGarageRepository()))..load(),
      child: MaterialApp.router(
        theme: MsTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ));
    await t.pump(const Duration(seconds: 2));
    await t.tap(find.text('Garage Al Amal'));
    await t.pump();
    await t.pump(const Duration(seconds: 2));
    expect(find.text('\u206645 rue des Palmiers, Gauthier, Casablanca\u2069'), findsOneWidget);
    expect(find.text('\u206609:00 – 18:30\u2069'), findsOneWidget);
    expect(find.text('Envoyez votre estimation au garage avant de venir.'), findsOneWidget);
    await t.tap(find.byTooltip('Retour'));
    await t.pump();
    await t.pump(const Duration(seconds: 2));
    expect(find.text('3 garages ouverts'), findsOneWidget);
  });
}
