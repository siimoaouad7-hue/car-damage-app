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
}
