import 'dart:ui';
import 'package:car_damage_app/core/design_system/widgets/ms/phone_column.dart';
import 'package:car_damage_app/features/estimation/presentation/widgets/damage_photo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('la photo est posée en entier, centrée (contain)', () {
    // Photo 1000 × 500 dans un cadre 400 × 300 : 400 × 200, bandes de 50 en haut et en bas.
    expect(containRect(const Size(1000, 500), const Size(400, 300)), const Rect.fromLTWH(0, 50, 400, 200));
  });

  // Photo de la voiture bleue (500 × 333), zone « coffre » renvoyée par le serveur.
  const image = Size(500, 333);
  const coffre = [0.18, 0.0, 0.84, 0.86];
  for (final (name, screen) in [
    ('téléphone', Size(390, 300)),
    ('tablette', Size(480, 300)),
    ('ordinateur', Size(1440, 300)),
  ]) {
    test('zone au même endroit de la photo sur $name', () {
      final photo = containRect(image, screen);
      final zone = zoneRect(photo, coffre);
      // Centre de la zone, en fraction de la photo affichée : toujours (0,51 ; 0,43).
      expect((zone.center.dx - photo.left) / photo.width, closeTo(0.51, 1e-9));
      expect((zone.center.dy - photo.top) / photo.height, closeTo(0.43, 1e-9));
      expect(photo.left >= 0 && photo.right <= screen.width && photo.bottom <= screen.height, isTrue);
    });
  }

  for (final (name, w, expected) in [('téléphone', 390.0, 390.0), ('tablette', 768.0, 480.0), ('ordinateur', 1440.0, 480.0)]) {
    testWidgets('largeur de l\'app sur $name : $expected', (t) async {
      t.view.physicalSize = Size(w, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      late double seen;
      await t.pumpWidget(MaterialApp(
        builder: (_, child) => PhoneColumn(child: child!),
        home: Builder(builder: (c) {
          seen = MediaQuery.sizeOf(c).width;
          return const Scaffold(key: Key('page'));
        }),
      ));
      expect(t.getSize(find.byKey(const Key('page'))).width, expected);
      expect(seen, expected);
    });
  }
}
