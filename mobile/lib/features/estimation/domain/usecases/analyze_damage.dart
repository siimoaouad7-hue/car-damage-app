import '../entities/estimation.dart';
import '../repositories/estimation_repository.dart';

class AnalyzeDamage {
  const AnalyzeDamage(this._repository);
  final EstimationRepository _repository;

  Future<Estimation> call({required List<int> imageBytes, required String filename}) =>
      _repository.analyze(imageBytes: imageBytes, filename: filename);
}
