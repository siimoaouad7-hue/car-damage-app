import '../../domain/entities/estimation.dart';

/// Conversion JSON (API) → entités du domain.
abstract final class EstimationModel {
  static Estimation fromJson(Map<String, dynamic> json) => Estimation(
        id: json['id'] as String,
        imageUrl: json['image_url'] as String? ?? '',
        lines: (json['lines'] as List<dynamic>)
            .map((e) => _line(e as Map<String, dynamic>))
            .toList(),
        totalNew: (json['total_new'] as num).toDouble(),
        totalUsed: (json['total_used'] as num).toDouble(),
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      );

  static EstimationLine _line(Map<String, dynamic> json) {
    final d = json['damage'] as Map<String, dynamic>;
    return EstimationLine(
      partName: json['part_name'] as String,
      partNames: (json['part_names'] as Map<String, dynamic>? ?? const {})
          .map((lang, name) => MapEntry(lang, name as String)),
      damage: DetectedDamage(
        partLabel: d['part_label'] as String,
        confidence: (d['confidence'] as num).toDouble(),
        severity: DamageSeverity.parse(d['severity'] as String),
        box: (d['bbox_norm'] as List<dynamic>? ?? const []).map((v) => (v as num).toDouble()).toList(),
      ),
      priceNew: (json['price_new'] as num).toDouble(),
      priceUsed: (json['price_used'] as num).toDouble(),
    );
  }
}
