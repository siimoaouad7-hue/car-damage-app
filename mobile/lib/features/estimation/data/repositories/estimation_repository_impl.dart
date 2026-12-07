import '../../domain/entities/error_report.dart';
import '../../domain/entities/estimation.dart';
import '../../domain/repositories/estimation_repository.dart';
import '../datasources/estimation_remote_data_source.dart';

class EstimationRepositoryImpl implements EstimationRepository {
  const EstimationRepositoryImpl(this._remote);
  final EstimationRemoteDataSource _remote;

  @override
  Future<Estimation> analyze({required List<int> imageBytes, required String filename}) =>
      _remote.analyze(imageBytes, filename);

  @override
  Future<List<Estimation>> myEstimations() => _remote.myEstimations();

  @override
  Future<void> report(ErrorReport report) => _remote.report(report);
}
