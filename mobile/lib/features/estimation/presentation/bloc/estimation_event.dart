import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class EstimationEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AnalyzeImageRequested extends EstimationEvent {
  final File image;
  AnalyzeImageRequested(this.image);

  @override
  List<Object?> get props => [image.path];
}

class ResetEstimation extends EstimationEvent {}
