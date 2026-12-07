import 'dart:async';
import 'dart:typed_data';
import 'package:car_damage_app/core/design_system/ms_theme.dart';
import 'package:car_damage_app/core/error/failures.dart';
import 'package:car_damage_app/features/estimation/domain/entities/error_report.dart';
import 'package:car_damage_app/features/estimation/domain/entities/estimation.dart';
import 'package:car_damage_app/features/estimation/domain/repositories/estimation_repository.dart';
import 'package:car_damage_app/features/estimation/domain/usecases/analyze_damage.dart';
import 'package:car_damage_app/features/estimation/presentation/bloc/estimation_bloc.dart';
import 'package:car_damage_app/features/estimation/presentation/bloc/estimation_event.dart';
import 'package:car_damage_app/features/estimation/presentation/widgets/analysis_route.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

/// Image PNG valide de 1 × 1 pixel.
final _png = Uint8List.fromList(const [137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 1, 0, 0, 0, 1, 8, 6, 0, 0, 0, 31, 21, 196, 137, 0, 0, 0, 13, 73, 68, 65, 84, 120, 156, 99, 96, 96, 96, 96, 0, 0, 0, 5, 0, 1, 165, 246, 69, 64, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130]);

class _Repo implements EstimationRepository {
  final answer = Completer<Estimation>();
  @override
  Future<Estimation> analyze({required List<int> imageBytes, required String filename}) => answer.future;
  @override
  Future<List<Estimation>> myEstimations() async => const [];
  @override
  Future<void> report(ErrorReport report) async {}
}

Future<_Repo> _open(WidgetTester t) async {
  final repo = _Repo();
  final bloc = EstimationBloc(analyzeDamage: AnalyzeDamage(repo));
  addTearDown(bloc.close);
  await t.pumpWidget(BlocProvider.value(
    value: bloc,
    child: MaterialApp(
      theme: MsTheme.light,
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (ctx) => TextButton(
          onPressed: () {
            bloc.add(const AnalyzeImageRequested(bytes: [], filename: 'p.jpg'));
            openAnalysis(ctx, _png);
          },
          child: const Text('analyser'),
        ),
      ),
    ),
  ));
  await t.tap(find.text('analyser'));
  await t.pump();
  await t.pump(const Duration(seconds: 1));
  expect(find.text('Analyse en cours'), findsOneWidget);
  return repo;
}

void main() {
  testWidgets('plein écran : se ferme seul après « Estimation prête »', (t) async {
    final repo = await _open(t);
    repo.answer.complete(const Estimation(id: 'e', imageUrl: '', lines: [], totalNew: 0, totalUsed: 0, createdAt: null));
    await t.pump();
    await t.pump();
    expect(find.text('Analyse en cours'), findsOneWidget); // « Estimation prête » reste visible un instant
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Analyse en cours'), findsNothing);
  });

  testWidgets('plein écran : se ferme tout de suite en cas d\'échec', (t) async {
    final repo = await _open(t);
    repo.answer.completeError(const NetworkFailure());
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Analyse en cours'), findsNothing);
  });
}
