import 'package:car_damage_app/features/estimation/data/models/estimation_model.dart';
import 'package:car_damage_app/features/estimation/domain/entities/estimation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('le JSON de l\'API devient une entité Estimation', () {
    final e = EstimationModel.fromJson({
      'id': 'e1',
      'user_id': 'u1',
      'image_url': 'https://x/y.jpg',
      'total_new': 2500,
      'total_used': 800.0,
      'created_at': '2026-12-04T10:00:00',
      'lines': [
        {
          'part_name': 'Pare-choc avant',
          'part_names': {'fr': 'Pare-choc avant', 'ar': 'البامبر الأمامي', 'en': 'Front bumper'},
          'price_new': 2500,
          'price_used': 800,
          'damage': {'part_label': 'front_bumper', 'confidence': 0.9, 'severity': 'severe', 'bbox': []},
        },
      ],
    });
    expect(e.totalNew, 2500);
    expect(e.lines.single.damage.severity, DamageSeverity.severe);
    expect(e.createdAt, DateTime(2026, 12, 4, 10));
    expect(e.lines.single.nameFor('ar'), 'البامبر الأمامي');
    expect(e.lines.single.nameFor('en'), 'Front bumper');
  });

  test('nom de la pièce dans la langue active, repli sur le français', () {
    const damage = DetectedDamage(partLabel: 'hood', confidence: 0.5, severity: DamageSeverity.light);
    const line = EstimationLine(
      partName: 'Capot',
      partNames: {'fr': 'Capot', 'ar': 'الكاباو'},
      damage: damage, priceNew: 1, priceUsed: 1,
    );
    expect(line.nameFor('ar'), 'الكاباو');
    expect(line.nameFor('en'), 'Capot'); // pas de nom anglais → français
    // Ancienne réponse du serveur, sans part_names
    const old = EstimationLine(partName: 'Capot', damage: damage, priceNew: 1, priceUsed: 1);
    expect(old.nameFor('ar'), 'Capot');
  });

  test('gravité inconnue → modérée par défaut', () {
    expect(DamageSeverity.parse('???'), DamageSeverity.moderate);
  });

  test('la zone abîmée (bbox_norm, de 0 à 1) est lue, vide si absente', () {
    Map<String, dynamic> json(Object? bbox) => {
          'id': 'e', 'total_new': 1, 'total_used': 1,
          'lines': [
            {
              'part_name': 'Capot', 'price_new': 1, 'price_used': 1,
              'damage': {'part_label': 'hood', 'confidence': 0.5, 'severity': 'light', 'bbox_norm': bbox},
            },
          ],
        };
    expect(EstimationModel.fromJson(json([0.1, 0.25, 0.5, 1])).lines.single.damage.box, [0.1, 0.25, 0.5, 1]);
    expect(EstimationModel.fromJson(json(null)).lines.single.damage.box, isEmpty);
  });
}
