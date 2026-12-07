import 'package:equatable/equatable.dart';

/// Ce que l'utilisateur signale (codes partagés avec le serveur).
enum ReportKind {
  falseDamage('false_damage'),
  missingDamage('missing_damage'),
  wrongPart('wrong_part');

  const ReportKind(this.code);
  final String code;
}

/// Signalement « Ce n'est pas correct » sur une estimation.
/// [points] : endroits touchés sur la photo, (x, y) de 0 à 1.
class ErrorReport extends Equatable {
  const ErrorReport({
    required this.estimationId,
    required this.kinds,
    this.points = const [],
    this.comment = '',
    this.photoConsent = false,
  });

  /// Points posés au maximum pour un dégât oublié (même limite que le serveur).
  static const maxPoints = 5;
  static const maxComment = 500;

  final String estimationId;
  final Set<ReportKind> kinds;
  final List<(double, double)> points;
  final String comment;
  final bool photoConsent;

  @override
  List<Object?> get props => [estimationId, kinds, points, comment, photoConsent];
}
