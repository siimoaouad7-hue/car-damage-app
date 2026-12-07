import 'dart:ui';
import 'package:car_damage_app/features/estimation/presentation/widgets/damage_photo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('zone abîmée placée sur la photo réduite et centrée', () {
    // Photo 1000 × 500 dans un cadre 400 × 300 : échelle 0,4, bandes de 50 en haut et en bas.
    final r = fitBbox(const Size(1000, 500), const Size(400, 300), [100, 100, 600, 400]);
    expect(r, const Rect.fromLTRB(40, 90, 240, 210));
  });
}
