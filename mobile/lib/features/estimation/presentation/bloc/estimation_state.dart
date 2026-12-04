import 'package:equatable/equatable.dart';
import '../../../../shared/models/estimation_model.dart';

abstract class EstimationState extends Equatable {
  @override
  List<Object?> get props => [];
}

class EstimationInitial extends EstimationState {}

class EstimationLoading extends EstimationState {}

class EstimationSuccess extends EstimationState {
  final EstimationResult result;
  EstimationSuccess(this.result);

  @override
  List<Object?> get props => [result.id];
}

class EstimationFailure extends EstimationState {
  final String message;
  EstimationFailure(this.message);

  @override
  List<Object?> get props => [message];
}
