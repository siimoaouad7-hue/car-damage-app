import 'package:car_damage_app/core/design_system/ms_theme.dart';
import 'package:car_damage_app/core/error/failures.dart';
import 'package:car_damage_app/features/estimation/domain/entities/error_report.dart';
import 'package:car_damage_app/features/estimation/domain/repositories/estimation_repository.dart';
import 'package:car_damage_app/features/estimation/domain/usecases/report_estimation_error.dart';
import 'package:car_damage_app/features/estimation/presentation/cubit/report_error_cubit.dart';
import 'package:car_damage_app/features/estimation/presentation/widgets/report_error_sheet.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements EstimationRepository {
  final sent = <ErrorReport>[];
  Failure? fail;
  @override
  Future<void> report(ErrorReport report) async {
    if (fail != null) throw fail!;
    sent.add(report);
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

void main() {
  test('points seulement pour un dégât oublié, 5 au maximum, un 2e appui retire le point', () {
    final c = ReportErrorCubit(ReportEstimationError(_Repo()));
    c.tapPhoto(0.5, 0.5);
    expect(c.state.points, isEmpty); // case « il manque un dégât » pas cochée
    c.toggleKind(ReportKind.missingDamage);
    for (var i = 0; i < 7; i++) {
      c.tapPhoto(i / 10, 0.2);
    }
    expect(c.state.points.length, ErrorReport.maxPoints);
    c.tapPhoto(0.01, 0.21); // près du premier point : le retire
    expect(c.state.points.first, (0.1, 0.2));
    c.toggleKind(ReportKind.missingDamage);
    expect(c.state.points, isEmpty);
  });

  test('envoi : accord non coché par défaut, commentaire nettoyé', () async {
    final repo = _Repo();
    final c = ReportErrorCubit(ReportEstimationError(repo));
    await c.send('e1', 'x');
    expect(repo.sent, isEmpty); // aucune case cochée
    c.toggleKind(ReportKind.wrongPart);
    await c.send('e1', '  porte  ');
    expect(c.state.status, ReportStatus.sent);
    expect(repo.sent.single,
        const ErrorReport(estimationId: 'e1', kinds: {ReportKind.wrongPart}, comment: 'porte'));
  });

  testWidgets('feuille : déjà signalée → message clair', (tester) async {
    final repo = _Repo()..fail = const ConflictFailure();
    await tester.pumpWidget(MaterialApp(
      theme: MsTheme.light,
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: BlocProvider(
          create: (_) => ReportErrorCubit(ReportEstimationError(repo)),
          child: const ReportErrorSheet(estimationId: 'e1'),
        ),
      ),
    ));
    expect(find.text("J'accepte que ma photo serve à améliorer MaScan"), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox).last).value, isFalse);
    await tester.tap(find.text('Mauvaise pièce'));
    await tester.pump();
    await tester.tap(find.text('Envoyer'));
    await tester.pump();
    expect(find.text('Vous avez déjà signalé cette estimation.'), findsOneWidget);
  });
}
