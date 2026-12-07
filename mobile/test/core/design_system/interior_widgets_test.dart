import 'package:car_damage_app/core/design_system/app_theme.dart';
import 'package:car_damage_app/core/design_system/widgets/interior/interior.dart';
import 'package:car_damage_app/features/estimation/domain/entities/estimation.dart';
import 'package:car_damage_app/features/estimation/presentation/widgets/estimation_summary.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {String lang = 'fr', bool reduceMotion = false}) => MaterialApp(
      locale: Locale(lang),
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion, size: const Size(390, 844)),
        child: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );

const _estimation = Estimation(
  id: 'e1',
  imageUrl: '',
  totalNew: 8500,
  totalUsed: 2700,
  createdAt: null,
  lines: [
    EstimationLine(
      partName: 'Porte avant (côté droit)',
      partNames: {'fr': 'Porte avant (côté droit)', 'ar': 'الباب الأمامي (الجانب الأيمن)'},
      damage: DetectedDamage(partLabel: 'front_door', confidence: 0.96, severity: DamageSeverity.severe),
      priceNew: 4500,
      priceUsed: 1500,
    ),
    EstimationLine(
      partName: 'Porte arrière',
      damage: DetectedDamage(partLabel: 'back_door', confidence: 0.9, severity: DamageSeverity.moderate),
      priceNew: 4000,
      priceUsed: 1200,
    ),
  ],
);

/// Le format intl français sépare les milliers par une espace insécable :
/// on compare les textes en normalisant les espaces.
Finder _amount(String text) => find.byWidgetPredicate((w) =>
    w is Text && (w.data ?? '').replaceAll(RegExp(r'[\s  ]'), ' ') == text);

void main() {
  testWidgets('le choix « Bonne occasion » change le total et les prix des pièces', (tester) async {
    await tester.pumpWidget(_app(const EstimationSummary(estimation: _estimation)));
    await tester.pumpAndSettle();
    expect(_amount('8 500 DH'), findsOneWidget);
    expect(_amount('4 500 DH'), findsOneWidget);

    await tester.tap(find.text('Bonne occasion'));
    await tester.pumpAndSettle();
    expect(_amount('1 500 DH'), findsOneWidget);
    expect(_amount('2 700 DH'), findsOneWidget); // total occasion, compteur terminé
  });

  testWidgets('avec « réduire les animations », tout est visible tout de suite', (tester) async {
    await tester.pumpWidget(_app(const RiseIn(child: Text('Bonjour')), reduceMotion: true));
    final opacity = tester.widget<Opacity>(
        find.ancestor(of: find.text('Bonjour'), matching: find.byType(Opacity)));
    expect(opacity.opacity, 1);
  });

  testWidgets('en arabe : nom arabe de la pièce et mise en page de droite à gauche', (tester) async {
    await tester.pumpWidget(_app(const EstimationSummary(estimation: _estimation), lang: 'ar'));
    await tester.pumpAndSettle();
    expect(find.text('الباب الأمامي (الجانب الأيمن)'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(EstimationSummary))), TextDirection.rtl);
    expect(tester.takeException(), isNull);
  });

  testWidgets('la barre de navigation ne prend que sa hauteur', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: const SizedBox.expand(key: Key('contenu')),
        bottomNavigationBar: InteriorNavBar(
          index: 0,
          onSelected: (_) {},
          items: const [
            InteriorNavItem(icon: Icons.photo_camera_rounded, label: 'Estimation'),
            InteriorNavItem(icon: Icons.history_rounded, label: 'Historique'),
          ],
        ),
      ),
    ));
    expect(tester.getSize(find.byKey(const Key('contenu'))).height, greaterThan(400));
  });
}
