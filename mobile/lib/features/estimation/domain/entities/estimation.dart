import 'package:equatable/equatable.dart';

/// Gravité d'un dégât détecté.
enum DamageSeverity {
  light,
  moderate,
  severe;

  static DamageSeverity parse(String value) => DamageSeverity.values.firstWhere(
        (s) => s.name == value,
        orElse: () => DamageSeverity.moderate,
      );
}

class DetectedDamage extends Equatable {
  const DetectedDamage({
    required this.partLabel,
    required this.confidence,
    required this.severity,
  });

  final String partLabel;
  final double confidence; // 0 → 1
  final DamageSeverity severity;

  @override
  List<Object?> get props => [partLabel, confidence, severity];
}

class EstimationLine extends Equatable {
  const EstimationLine({
    required this.partName,
    required this.damage,
    required this.priceNew,
    required this.priceUsed,
  });

  final String partName;
  final DetectedDamage damage;
  final double priceNew;   // MAD
  final double priceUsed;  // MAD

  @override
  List<Object?> get props => [partName, damage, priceNew, priceUsed];
}

class Estimation extends Equatable {
  const Estimation({
    required this.id,
    required this.imageUrl,
    required this.lines,
    required this.totalNew,
    required this.totalUsed,
    required this.createdAt,
  });

  final String id;
  final String imageUrl;
  final List<EstimationLine> lines;
  final double totalNew;   // MAD
  final double totalUsed;  // MAD
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id];
}
