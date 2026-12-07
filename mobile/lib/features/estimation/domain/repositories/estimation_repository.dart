import '../entities/error_report.dart';
import '../entities/estimation.dart';

/// Contrat des estimations. Lève des Failure en cas d'erreur.
abstract interface class EstimationRepository {
  /// Envoie une photo et retourne l'estimation calculée par le serveur.
  Future<Estimation> analyze({required List<int> imageBytes, required String filename});

  /// Estimations de l'utilisateur connecté, les plus récentes d'abord.
  Future<List<Estimation>> myEstimations();

  /// Signale une erreur sur une estimation (un seul signalement par estimation).
  Future<void> report(ErrorReport report);
}
