import 'package:car_damage_app/core/design_system/ms_theme.dart';
import 'package:car_damage_app/core/di/injection.dart';
import 'package:car_damage_app/core/links/external_links.dart';
import 'package:car_damage_app/features/credits/domain/credits.dart';
import 'package:car_damage_app/features/credits/presentation/pages/credits_page.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Links implements ExternalLinks {
  final opened = <String>[];
  @override
  Future<void> openWeb(String url) async => opened.add(url);
  @override
  dynamic noSuchMethod(Invocation i) => Future<void>.value();
}

void main() {
  testWidgets('crédits : bases citées avec leur licence, la ligne ouvre la source', (t) async {
    final links = _Links();
    getIt.registerSingleton<ExternalLinks>(links);
    addTearDown(getIt.reset);
    await t.pumpWidget(MaterialApp(
      theme: MsTheme.light,
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const CreditsPage(),
    ));
    expect(find.text('Crédits'), findsOneWidget);
    expect(find.text('Cardamageproject, Roboflow Universe · CC BY 4.0'), findsOneWidget);
    await t.tap(find.text('Car damage detection'));
    expect(links.opened, [datasetCredits[2].$4]);
    expect(photoCredits, hasLength(190)); // chaque photo CC BY est citée
  });
}
