import 'dart:io';
import 'package:dio/dio.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../shared/models/estimation_model.dart';

class EstimationRemoteDatasource {
  final ApiService _api;

  EstimationRemoteDatasource(this._api);

  Future<EstimationResult> analyzeImage(File imageFile) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        imageFile.path,
        filename: 'damage.jpg',
      ),
    });
    final response = await _api.uploadFile(ApiConstants.estimationAnalyze, formData);
    return EstimationResult.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<EstimationResult>> getMyEstimations() async {
    final response = await _api.get('/estimations/user/me');
    return (response.data as List<dynamic>)
        .map((e) => EstimationResult.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
