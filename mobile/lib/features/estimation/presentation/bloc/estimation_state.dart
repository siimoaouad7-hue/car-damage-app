import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/estimation.dart';

sealed class EstimationState extends Equatable {
  const EstimationState();
  @override
  List<Object?> get props => [];
}

class EstimationInitial extends EstimationState {
  const EstimationInitial();
}

class EstimationLoading extends EstimationState {
  const EstimationLoading();
}

class EstimationSuccess extends EstimationState {
  const EstimationSuccess(this.estimation);
  final Estimation estimation;
  @override
  List<Object?> get props => [estimation];
}

class EstimationFailure extends EstimationState {
  const EstimationFailure(this.failure);
  final Failure failure;
  @override
  List<Object?> get props => [failure.runtimeType];
}
