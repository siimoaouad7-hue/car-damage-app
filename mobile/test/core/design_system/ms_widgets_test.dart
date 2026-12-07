import 'package:car_damage_app/core/design_system/widgets/ms/ms.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {bool reduceMotion = false}) => MaterialApp(
      theme: MsTheme.light,
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Scaffold(body: child),
      ),
    );

void main() {
  testWidgets('animations réduites : cascade affichée d’emblée, pas de ligne de scan', (t) async {
    await t.pumpWidget(_app(
      const Stack(children: [
        MsCascade(children: [Text('A'), Text('B')]),
        ScanLine(),
      ]),
      reduceMotion: true,
    ));
    final opacities = t.widgetList<Opacity>(find.byType(Opacity)).map((o) => o.opacity);
    expect(opacities, everyElement(1.0));
    expect(find.byType(Positioned), findsNothing);
  });

  testWidgets('bouton pas prêt : estompé mais cliquable', (t) async {
    var taps = 0;
    await t.pumpWidget(_app(MsButton(label: 'Créer', ready: false, onTap: () => taps++)));
    expect(t.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity, MsSize.idleOpacity);
    await t.tap(find.text('Créer'));
    expect(taps, 1);
  });

  testWidgets('coins or et logo s’affichent', (t) async {
    await t.pumpWidget(_app(const Column(children: [
      SizedBox(width: 100, height: 60, child: GoldCorners()),
      MsLogo(),
    ])));
    expect(find.text(MsLogo.name), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
