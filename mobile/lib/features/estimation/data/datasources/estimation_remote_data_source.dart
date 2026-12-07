import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/error_report.dart';
import '../../domain/entities/estimation.dart';
import '../models/estimation_model.dart';

abstract interface class EstimationRemoteDataSource {
  Future<Estimation> analyze(List<int> bytes, String filename);
  Future<List<Estimation>> myEstimations();
  Future<void> report(ErrorReport report);
}

class EstimationRemoteDataSourceImpl implements EstimationRemoteDataSource {
  const EstimationRemoteDataSourceImpl(this._api);
  final ApiClient _api;

  @override
  Future<Estimation> analyze(List<int> bytes, String filename) async {
    final data = await _api.upload(
      ApiConstants.estimationAnalyze,
      bytes: bytes,
      filename: filename,
    );
    return EstimationModel.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<List<Estimation>> myEstimations() async {
    final data = await _api.get(ApiConstants.myEstimations) as List<dynamic>;
    return data.map((e) => EstimationModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> report(ErrorReport report) => _api.post(
        ApiConstants.estimationReports(report.estimationId),
        data: {
          'kinds': [for (final k in report.kinds) k.code],
          'points': [for (final (x, y) in report.points) [x, y]],
          'comment': report.comment,
          'photo_consent': report.photoConsent,
        },
      );
}
