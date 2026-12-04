import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../../estimation/domain/entities/estimation.dart';
import '../../../estimation/domain/usecases/get_my_estimations.dart';

sealed class HistoryState extends Equatable {
  const HistoryState();
  @override
  List<Object?> get props => [];
}

class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

class HistoryLoaded extends HistoryState {
  const HistoryLoaded(this.items);
  final List<Estimation> items;
  @override
  List<Object?> get props => [items];
}

class HistoryError extends HistoryState {
  const HistoryError(this.failure);
  final Failure failure;
  @override
  List<Object?> get props => [failure.runtimeType];
}

/// Historique des estimations. Réutilise le use case du domain « estimation »
/// (une seule source de vérité pour lire les estimations).
class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(this._getMyEstimations) : super(const HistoryLoading());

  final GetMyEstimations _getMyEstimations;

  Future<void> load() async {
    emit(const HistoryLoading());
    try {
      emit(HistoryLoaded(await _getMyEstimations()));
    } on Failure catch (f) {
      emit(HistoryError(f));
    } catch (_) {
      emit(const HistoryError(UnknownFailure()));
    }
  }
}
