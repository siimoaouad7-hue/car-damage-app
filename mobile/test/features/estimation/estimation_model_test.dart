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
          'price_new': 2500,
          'price_used': 800,
          'damage': {'part_label': 'front_bumper', 'confidence': 0.9, 'severity': 'severe', 'bbox': []},
        },
      ],
    });
    expect(e.totalNew, 2500);
    expect(e.lines.single.damage.severity, DamageSeverity.severe);
    expect(e.createdAt, DateTime(2026, 12, 4, 10));
  });

  test('gravité inconnue → modérée par défaut', () {
    expect(DamageSeverity.parse('???'), DamageSeverity.moderate);
  });
}
