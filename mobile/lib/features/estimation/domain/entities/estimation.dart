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
    this.bbox = const [],
  });

  final String partLabel;
  final double confidence; // 0 → 1
  final DamageSeverity severity;

  /// Zone abîmée [x1, y1, x2, y2] en pixels de la photo envoyée (vide si inconnue).
  final List<double> bbox;

  @override
  List<Object?> get props => [partLabel, confidence, severity, bbox];
}

class EstimationLine extends Equatable {
  const EstimationLine({
    required this.partName,
    required this.damage,
    required this.priceNew,
    required this.priceUsed,
    this.partNames = const {},
  });

  /// Nom de référence (français), renvoyé par le serveur.
  final String partName;

  /// Nom par code de langue (« fr », « ar », « en ») ; peut être incomplet.
  final Map<String, String> partNames;
  final DetectedDamage damage;
  final double priceNew;   // MAD
  final double priceUsed;  // MAD

  /// Nom dans la langue demandée, sinon en français (langue de secours).
  String nameFor(String languageCode) =>
      partNames[languageCode] ?? partNames['fr'] ?? partName;

  @override
  List<Object?> get props => [partName, partNames, damage, priceNew, priceUsed];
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
