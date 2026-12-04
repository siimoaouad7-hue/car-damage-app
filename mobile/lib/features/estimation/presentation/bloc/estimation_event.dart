import 'package:equatable/equatable.dart';

sealed class EstimationEvent extends Equatable {
  const EstimationEvent();
  @override
  List<Object?> get props => [];
}

class AnalyzeImageRequested extends EstimationEvent {
  const AnalyzeImageRequested({required this.bytes, required this.filename});
  final List<int> bytes;
  final String filename;
  @override
  List<Object?> get props => [filename, bytes.length];
}

class ResetEstimation extends EstimationEvent {
  const ResetEstimation();
}
