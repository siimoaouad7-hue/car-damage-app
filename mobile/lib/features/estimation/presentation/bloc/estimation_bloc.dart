import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../../data/datasources/estimation_remote.dart';
import 'estimation_event.dart';
import 'estimation_state.dart';

class EstimationBloc extends Bloc<EstimationEvent, EstimationState> {
  final EstimationRemoteDatasource _datasource;

  EstimationBloc({required EstimationRemoteDatasource datasource})
      : _datasource = datasource,
        super(EstimationInitial()) {
    on<AnalyzeImageRequested>(_onAnalyze);
    on<ResetEstimation>((_, emit) => emit(EstimationInitial()));
  }

  Future<void> _onAnalyze(AnalyzeImageRequested event, Emitter<EstimationState> emit) async {
    emit(EstimationLoading());
    try {
      final result = await _datasource.analyzeImage(event.image);
      emit(EstimationSuccess(result));
    } on DioException catch (e) {
      final detail = (e.response?.data is Map)
          ? (e.response!.data as Map)['detail']?.toString()
          : null;
      emit(EstimationFailure(detail ?? e.message ?? 'Erreur d\'analyse'));
    } catch (e) {
      emit(EstimationFailure('Erreur inattendue: $e'));
    }
  }
}
