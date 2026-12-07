import 'package:car_damage_app/core/design_system/ms_theme.dart';
import 'package:car_damage_app/core/di/injection.dart';
import 'package:car_damage_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:car_damage_app/features/auth/domain/usecases/get_current_user.dart';
import 'package:car_damage_app/features/auth/domain/usecases/login_user.dart';
import 'package:car_damage_app/features/auth/domain/usecases/logout_user.dart';
import 'package:car_damage_app/features/auth/domain/usecases/register_user.dart';
import 'package:car_damage_app/features/auth/domain/validation/password_strength.dart';
import 'package:car_damage_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:car_damage_app/features/auth/presentation/cubit/register_form_cubit.dart';
import 'package:car_damage_app/features/auth/presentation/pages/register_page.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements AuthRepository {
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

void main() {
  testWidgets('inscription : 3 champs + conditions, erreurs sous les champs au tap', (t) async {
    t.view.physicalSize = const Size(390, 1200);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    getIt.registerFactory(() => RegisterFormCubit(const PasswordStrengthEvaluator()));
    addTearDown(getIt.reset);
    final r = _Repo();
    await t.pumpWidget(BlocProvider(
      create: (_) => AuthBloc(loginUser: LoginUser(r), registerUser: RegisterUser(r), logoutUser: LogoutUser(r), getCurrentUser: GetCurrentUser(r)),
      child: MaterialApp(
        theme: MsTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const RegisterPage(),
      ),
    ));
    await t.pump(const Duration(seconds: 2));
    expect(find.byType(TextFormField), findsNWidgets(3)); // nom, e-mail, mot de passe
    await t.tap(find.text('Créer mon compte'));
    await t.pump();
    expect(find.text('Requis'), findsNWidgets(3));
    expect(find.text("Veuillez accepter les conditions d'utilisation"), findsOneWidget);
    await t.enterText(find.byType(TextFormField).at(2), 'azerty123');
    await t.pump();
    expect(find.text('Mot de passe trop courant, choisissez-en un autre'), findsOneWidget);
  });
}
