import 'dart:async';
import 'package:car_damage_app/core/design_system/ms_theme.dart';
import 'package:car_damage_app/core/di/injection.dart';
import 'package:car_damage_app/core/media/live_camera.dart';
import 'package:car_damage_app/core/media/pending_photo.dart';
import 'package:car_damage_app/core/media/photo_picker.dart';
import 'package:car_damage_app/features/auth/domain/entities/auth_user.dart';
import 'package:car_damage_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:car_damage_app/features/auth/domain/usecases/get_current_user.dart';
import 'package:car_damage_app/features/auth/domain/usecases/login_user.dart';
import 'package:car_damage_app/features/auth/domain/usecases/logout_user.dart';
import 'package:car_damage_app/features/auth/domain/usecases/register_user.dart';
import 'package:car_damage_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:car_damage_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:car_damage_app/features/capture/presentation/pages/scanner_page.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

const _photo = PickedPhoto(bytes: [1, 2, 3], filename: 'degat.jpg');

class _Camera implements LiveCamera {
  _Camera({this.fails = false});
  final bool fails;
  final lights = StreamController<double>();
  @override
  Future<void> start() async => fails ? throw Exception('pas de caméra') : null;
  @override
  Widget preview() => const ColoredBox(color: Colors.grey);
  @override
  Stream<double>? get light => lights.stream;
  @override
  Future<PickedPhoto> capture() async => _photo;
  @override
  Future<void> dispose() => lights.close();
}

class _Picker implements PhotoPicker {
  @override
  Future<PickedPhoto?> pick(PhotoSource source) async => _photo;
}

class _Repo implements AuthRepository {
  _Repo(this.user);
  final AuthUser? user;
  @override
  Future<AuthUser?> currentUser() async => user;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

Future<void> _pump(WidgetTester t, {required LiveCamera camera, AuthUser? user, ValueChanged<Object?>? onResult}) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  getIt
    ..registerFactory<LiveCamera>(() => camera)
    ..registerSingleton<PhotoPicker>(_Picker())
    ..registerSingleton<PendingPhoto>(PendingPhoto());
  addTearDown(getIt.reset);
  final r = _Repo(user);
  final router = GoRouter(routes: [
    GoRoute(
      path: '/',
      builder: (ctx, _) => TextButton(
        onPressed: () async {
          final r = await ctx.push('/scan');
          onResult?.call(r);
        },
        child: const Text('ouvrir'),
      ),
    ),
    GoRoute(path: '/scan', builder: (_, __) => const ScannerPage()),
    GoRoute(path: '/register', builder: (_, __) => const Text('page inscription')),
  ]);
  await t.pumpWidget(BlocProvider(
    lazy: false,
    create: (_) => AuthBloc(
        loginUser: LoginUser(r), registerUser: RegisterUser(r), logoutUser: LogoutUser(r),
        getCurrentUser: GetCurrentUser(r))
      ..add(AuthStarted()),
    child: MaterialApp.router(
      theme: MsTheme.light,
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  ));
  await t.pump();
  await t.tap(find.text('ouvrir'));
  await t.pump();
  await t.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('connecté : repères, lumière mesurée, la photo prise est rendue', (t) async {
    final camera = _Camera();
    Object? result;
    await _pump(t, camera: camera, user: const AuthUser(id: 'u', fullName: 'Ali', email: ''), onResult: (r) => result = r);
    expect(find.text('Photo 1 sur 1'), findsOneWidget);
    expect(find.text('Environ 1 m'), findsOneWidget);
    camera.lights.add(0.1);
    await t.pump();
    expect(find.text('Trop sombre'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Prendre la photo'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(result, same(_photo));
  });

  testWidgets('invité sans caméra : message, puis la galerie demande un compte', (t) async {
    await _pump(t, camera: _Camera(fails: true));
    expect(find.text('Caméra indisponible. Importez une photo depuis la galerie.'), findsOneWidget);
    await t.tap(find.byTooltip('Galerie'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Créez votre compte gratuit'), findsOneWidget);
    expect(getIt<PendingPhoto>().take(), isNotNull); // photo gardée pour après l'inscription
    await t.tap(find.text('Créer un compte'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.text('page inscription'), findsOneWidget);
  });
}
