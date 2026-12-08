import 'package:car_damage_app/core/design_system/ms_theme.dart';
import 'package:car_damage_app/features/auth/domain/entities/auth_user.dart';
import 'package:car_damage_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:car_damage_app/features/auth/presentation/pages/verify_email_page.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/auth_bloc_for.dart';

/// E-mail jamais confirmé : la page reste affichée.
class _Repo implements AuthRepository {
  @override
  Future<AuthUser?> checkEmailVerified() async => null;
  @override
  dynamic noSuchMethod(Invocation i) => Future<void>.value();
}

void main() {
  testWidgets('vérification e-mail : adresse en gras, compte à rebours 0:45 puis lien', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      theme: MsTheme.light,
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider(
        create: (_) => authBlocFor(_Repo()),
        child: const VerifyEmailPage(email: 'ali@site.ma'),
      ),
    ));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Vérifiez votre boîte mail'), findsOneWidget);
    expect(find.text('ali@site.ma'), findsOneWidget);
    expect(find.textContaining('Renvoyer le lien dans 0:4'), findsOneWidget);
    for (var i = 0; i < 45; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    expect(find.text('Renvoyer le lien'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
