import '../entities/error_report.dart';
import '../repositories/estimation_repository.dart';

class ReportEstimationError {
  const ReportEstimationError(this._repository);
  final EstimationRepository _repository;

  Future<void> call(ErrorReport report) => _repository.report(report);
}
