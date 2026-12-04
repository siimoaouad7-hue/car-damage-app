import '../entities/estimation.dart';
import '../repositories/estimation_repository.dart';

class GetMyEstimations {
  const GetMyEstimations(this._repository);
  final EstimationRepository _repository;

  Future<List<Estimation>> call() => _repository.myEstimations();
}
