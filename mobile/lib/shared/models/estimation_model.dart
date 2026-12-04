class DetectedDamage {
  final String partLabel;
  final double confidence;
  final String severity;

  const DetectedDamage({
    required this.partLabel,
    required this.confidence,
    required this.severity,
  });

  factory DetectedDamage.fromJson(Map<String, dynamic> json) => DetectedDamage(
        partLabel: json['part_label'] as String,
        confidence: (json['confidence'] as num).toDouble(),
        severity: json['severity'] as String,
      );
}

class EstimationLine {
  final String partName;
  final DetectedDamage damage;
  final double priceNew;
  final double priceUsed;

  const EstimationLine({
    required this.partName,
    required this.damage,
    required this.priceNew,
    required this.priceUsed,
  });

  factory EstimationLine.fromJson(Map<String, dynamic> json) => EstimationLine(
        partName: json['part_name'] as String,
        damage: DetectedDamage.fromJson(json['damage'] as Map<String, dynamic>),
        priceNew: (json['price_new'] as num).toDouble(),
        priceUsed: (json['price_used'] as num).toDouble(),
      );
}

class EstimationResult {
  final String id;
  final String userId;
  final String imageUrl;
  final List<EstimationLine> lines;
  final double totalNew;
  final double totalUsed;
  final String createdAt;

  const EstimationResult({
    required this.id,
    required this.userId,
    required this.imageUrl,
    required this.lines,
    required this.totalNew,
    required this.totalUsed,
    required this.createdAt,
  });

  factory EstimationResult.fromJson(Map<String, dynamic> json) => EstimationResult(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        imageUrl: json['image_url'] as String? ?? '',
        lines: (json['lines'] as List<dynamic>)
            .map((e) => EstimationLine.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalNew: (json['total_new'] as num).toDouble(),
        totalUsed: (json['total_used'] as num).toDouble(),
        createdAt: json['created_at'] as String? ?? '',
      );
}
