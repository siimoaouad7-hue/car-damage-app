import 'package:car_damage_app/core/design_system/ms_theme.dart';
import 'package:car_damage_app/features/estimation/presentation/widgets/analysis_view.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
      theme: MsTheme.light,
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

void main() {
  testWidgets('analyse : étapes au minuteur, « Estimation prête » seulement à la réponse', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final done = find.byIcon(Icons.check_circle_rounded);
    await t.pumpWidget(_app(const AnalysisView(preview: null)));
    expect(find.text('Estimation prête'), findsOneWidget);
    expect(done, findsNWidgets(1)); // photo reçue
    await t.pump(const Duration(milliseconds: 1500));
    expect(done, findsNWidgets(2));
    await t.pump(const Duration(seconds: 10));
    expect(done, findsNWidgets(2)); // le minuteur s'arrête avant « Estimation prête »

    var shown = false;
    await t.pumpWidget(_app(AnalysisView(preview: null, ready: true, onReadyShown: () => shown = true)));
    await t.pump();
    expect(done, findsNWidgets(4));
    expect(shown, isFalse);
    await t.pump(const Duration(seconds: 1));
    expect(shown, isTrue);
  });
}
