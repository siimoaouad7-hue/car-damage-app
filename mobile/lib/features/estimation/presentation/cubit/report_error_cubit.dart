import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/error_report.dart';
import '../../domain/usecases/report_estimation_error.dart';

enum ReportStatus { editing, sending, sent, failed }

class ReportErrorState extends Equatable {
  const ReportErrorState({
    this.kinds = const {},
    this.points = const [],
    this.consent = false,
    this.status = ReportStatus.editing,
    this.failure,
  });

  final Set<ReportKind> kinds;
  final List<(double, double)> points;
  final bool consent; // non coché par défaut
  final ReportStatus status;
  final Failure? failure;

  bool get canSend => kinds.isNotEmpty && status != ReportStatus.sending;

  ReportErrorState copyWith({
    Set<ReportKind>? kinds,
    List<(double, double)>? points,
    bool? consent,
    ReportStatus status = ReportStatus.editing,
    Failure? failure,
  }) =>
      ReportErrorState(
        kinds: kinds ?? this.kinds,
        points: points ?? this.points,
        consent: consent ?? this.consent,
        status: status,
        failure: failure,
      );

  @override
  List<Object?> get props => [kinds, points, consent, status, failure.runtimeType];
}

/// Formulaire « Ce n'est pas correct » : cases, points sur la photo, accord.
class ReportErrorCubit extends Cubit<ReportErrorState> {
  ReportErrorCubit(this._report) : super(const ReportErrorState());

  final ReportEstimationError _report;

  /// Un appui à moins de 5 % d'un point existant le retire.
  static const _touchRadius = 0.05;

  void toggleKind(ReportKind kind) {
    final kinds = {...state.kinds};
    if (!kinds.remove(kind)) kinds.add(kind);
    // Les points ne servent qu'à montrer un dégât oublié.
    final points = kinds.contains(ReportKind.missingDamage) ? state.points : <(double, double)>[];
    emit(state.copyWith(kinds: kinds, points: points));
  }

  void tapPhoto(double x, double y) {
    if (!state.kinds.contains(ReportKind.missingDamage)) return;
    final points = [...state.points];
    final near = points.indexWhere(
        (p) => (p.$1 - x).abs() < _touchRadius && (p.$2 - y).abs() < _touchRadius);
    if (near >= 0) {
      points.removeAt(near);
    } else if (points.length < ErrorReport.maxPoints) {
      points.add((x, y));
    }
    emit(state.copyWith(points: points));
  }

  void setConsent(bool value) => emit(state.copyWith(consent: value));

  Future<void> send(String estimationId, String comment) async {
    if (!state.canSend) return;
    emit(state.copyWith(status: ReportStatus.sending));
    try {
      await _report(ErrorReport(
        estimationId: estimationId,
        kinds: state.kinds,
        points: state.points,
        comment: comment.trim(),
        photoConsent: state.consent,
      ));
      emit(state.copyWith(status: ReportStatus.sent));
    } on Failure catch (f) {
      emit(state.copyWith(status: ReportStatus.failed, failure: f));
    } catch (_) {
      emit(state.copyWith(status: ReportStatus.failed, failure: const UnknownFailure()));
    }
  }
}
