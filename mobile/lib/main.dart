import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import 'core/design_system/ms_theme.dart';
import 'core/design_system/widgets/ms/phone_column.dart';
import 'core/di/injection.dart';
import 'firebase_options.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/settings/presentation/cubit/settings_cubit.dart';
import 'features/settings/presentation/cubit/settings_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Tests locaux : --dart-define=FIREBASE_AUTH_EMULATOR=localhost:9099 (faux comptes, rien chez Google).
  const emulator = String.fromEnvironment('FIREBASE_AUTH_EMULATOR');
  if (emulator.isNotEmpty) {
    final hostPort = emulator.split(':');
    await FirebaseAuth.instance.useAuthEmulator(hostPort[0], int.parse(hostPort[1]));
  }
  await setupInjection();
  runApp(const CarDamageApp());
}

class CarDamageApp extends StatelessWidget {
  const CarDamageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingsCubit>(create: (_) => getIt<SettingsCubit>()..load()),
        // Un seul AuthBloc pour toute l'app.
        BlocProvider<AuthBloc>(lazy: false, create: (_) => getIt<AuthBloc>()..add(AuthStarted())),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (_, settings) => MaterialApp.router(
          onGenerateTitle: (ctx) => AppLocalizations.of(ctx)!.appTitle,
          debugShowCheckedModeBanner: false,
          theme: MsTheme.light,
          locale: settings.locale,
          routerConfig: getIt<GoRouter>(),
          builder: (_, child) => PhoneColumn(child: child!),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
  }
}
