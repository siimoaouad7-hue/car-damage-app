import 'package:car_damage_app/core/media/pending_photo.dart';
import 'package:car_damage_app/core/design_system/ms_theme.dart';
import 'package:car_damage_app/core/di/injection.dart';
import 'package:car_damage_app/core/media/photo_picker.dart';
import 'package:car_damage_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:car_damage_app/features/auth/domain/usecases/get_current_user.dart';
import 'package:car_damage_app/features/auth/domain/usecases/login_user.dart';
import 'package:car_damage_app/features/auth/domain/usecases/logout_user.dart';
import 'package:car_damage_app/features/auth/domain/usecases/register_user.dart';
import 'package:car_damage_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:car_damage_app/features/chat/domain/repositories/chat_repository.dart';
import 'package:car_damage_app/features/chat/domain/usecases/send_chat_message.dart';
import 'package:car_damage_app/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:car_damage_app/features/estimation/domain/entities/estimation.dart';
import 'package:car_damage_app/features/estimation/domain/repositories/estimation_repository.dart';
import 'package:car_damage_app/features/estimation/domain/usecases/analyze_damage.dart';
import 'package:car_damage_app/features/estimation/domain/usecases/get_my_estimations.dart';
import 'package:car_damage_app/features/estimation/presentation/bloc/estimation_bloc.dart';
import 'package:car_damage_app/features/garages/data/repositories/sample_garage_repository.dart';
import 'package:car_damage_app/features/garages/domain/usecases/get_nearby_garages.dart';
import 'package:car_damage_app/features/garages/presentation/cubit/garages_cubit.dart';
import 'package:car_damage_app/features/history/presentation/cubit/history_cubit.dart';
import 'package:car_damage_app/features/home/presentation/cubit/home_tab_cubit.dart';
import 'package:car_damage_app/features/home/presentation/pages/home_page.dart';
import 'package:car_damage_app/features/home/presentation/widgets/home_nav_bar.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements EstimationRepository, ChatRepository, AuthRepository, PhotoPicker {
  @override
  dynamic noSuchMethod(Invocation i) => Future.value(<Estimation>[]);
}

void main() {
  testWidgets('accueil : salutation, carte Scanner / Galerie, garagistes ouverts, barre de 4 onglets en bas', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    final r = _Repo();
    getIt
      ..registerFactory(() => HomeTabCubit())
      ..registerFactory(() => HistoryCubit(GetMyEstimations(r)))
      ..registerFactory(() => EstimationBloc(analyzeDamage: AnalyzeDamage(r)))
      ..registerFactory(() => ChatCubit(SendChatMessage(r)))
      ..registerFactory(() => GaragesCubit(GetNearbyGarages(const SampleGarageRepository())))
      ..registerSingleton<PhotoPicker>(r)
      ..registerSingleton<PendingPhoto>(PendingPhoto());
    addTearDown(getIt.reset);
    await tester.pumpWidget(BlocProvider(
      create: (_) => AuthBloc(loginUser: LoginUser(r), registerUser: RegisterUser(r), logoutUser: LogoutUser(r), getCurrentUser: GetCurrentUser(r)),
      child: MaterialApp(
        theme: MsTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomePage(),
      ),
    ));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Bonjour'), findsOneWidget); // pas de session dans ce test
    expect(find.text('Scanner'), findsOneWidget);
    expect(find.text('Galerie'), findsOneWidget);
    expect(find.text('Atelier Atlas Carrosserie'), findsOneWidget);
    expect(find.text('Carrosserie Bab Marrakech'), findsNothing); // fermé : pas sur l'accueil
    for (final tab in ['Accueil', 'Mes scans', 'Garagistes', 'Assistant']) {
      expect(find.text(tab), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
    // La barre est en bas et ne prend que sa hauteur.
    final nav = tester.getRect(find.byType(HomeNavBar));
    expect(nav.height, lessThan(120));
    expect(nav.bottom, 844);
  });
}
