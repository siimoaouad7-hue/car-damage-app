import 'package:car_damage_app/core/design_system/app_theme.dart';
import 'package:car_damage_app/core/di/injection.dart';
import 'package:car_damage_app/core/design_system/widgets/interior/interior.dart';
import 'package:car_damage_app/core/media/photo_picker.dart';
import 'package:car_damage_app/features/auth/domain/repositories/auth_repository.dart';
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
import 'package:car_damage_app/features/history/presentation/cubit/history_cubit.dart';
import 'package:car_damage_app/features/home/presentation/cubit/home_tab_cubit.dart';
import 'package:car_damage_app/features/home/presentation/pages/home_page.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements EstimationRepository, ChatRepository, AuthRepository, PhotoPicker {
  @override
  dynamic noSuchMethod(Invocation i) => Future.value(<Estimation>[]);
}

void main() {
  testWidgets('accueil connecté : contenu visible, barre de navigation en bas', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    final r = _Repo();
    getIt
      ..registerFactory(() => HomeTabCubit())
      ..registerFactory(() => HistoryCubit(GetMyEstimations(r)))
      ..registerFactory(() => EstimationBloc(analyzeDamage: AnalyzeDamage(r)))
      ..registerFactory(() => ChatCubit(SendChatMessage(r)))
      ..registerSingleton<PhotoPicker>(r);
    addTearDown(getIt.reset);
    await tester.pumpWidget(BlocProvider(
      create: (_) => AuthBloc(loginUser: LoginUser(r), registerUser: RegisterUser(r), logoutUser: LogoutUser(r)),
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomePage(),
      ),
    ));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Salam !'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // La barre est en bas et ne prend que sa hauteur.
    final nav = tester.getRect(find.byType(InteriorNavBar));
    expect(nav.height, lessThan(120));
    expect(nav.bottom, 844);
  });
}
