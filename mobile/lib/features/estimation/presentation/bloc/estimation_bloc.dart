import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../domain/usecases/analyze_damage.dart';
import 'estimation_event.dart';
import 'estimation_state.dart';

class EstimationBloc extends Bloc<EstimationEvent, EstimationState> {
  EstimationBloc({required AnalyzeDamage analyzeDamage})
      : _analyze = analyzeDamage,
        super(const EstimationInitial()) {
    on<AnalyzeImageRequested>(_onAnalyze);
    on<ResetEstimation>((_, emit) => emit(const EstimationInitial()));
  }

  final AnalyzeDamage _analyze;

  Future<void> _onAnalyze(AnalyzeImageRequested e, Emitter<EstimationState> emit) async {
    emit(const EstimationLoading());
    try {
      emit(EstimationSuccess(await _analyze(imageBytes: e.bytes, filename: e.filename)));
    } on Failure catch (f) {
      emit(EstimationFailure(f));
    } catch (_) {
      emit(const EstimationFailure(UnknownFailure()));
    }
  }
}
