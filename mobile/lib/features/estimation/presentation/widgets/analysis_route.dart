import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../bloc/estimation_bloc.dart';
import '../bloc/estimation_state.dart';
import 'analysis_view.dart';

/// Ouvre l'analyse en plein écran (au-dessus de la barre du bas). Elle se
/// ferme seule : après « Estimation prête », ou tout de suite en cas d'échec.
void openAnalysis(BuildContext context, Uint8List preview) {
  final bloc = context.read<EstimationBloc>();
  Navigator.of(context, rootNavigator: true).push(PageRouteBuilder<void>(
    opaque: true,
    transitionDuration: msMotion(context) ? MsDurations.medium : Duration.zero,
    reverseTransitionDuration: msMotion(context) ? MsDurations.medium : Duration.zero,
    transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    pageBuilder: (_, __, ___) => BlocProvider.value(value: bloc, child: _AnalysisScreen(preview: preview)),
  ));
}

class _AnalysisScreen extends StatelessWidget {
  const _AnalysisScreen({required this.preview});
  final Uint8List preview;

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false, // pas de retour au milieu de l'analyse
        child: BlocConsumer<EstimationBloc, EstimationState>(
          listenWhen: (_, s) => s is EstimationFailure,
          listener: (ctx, _) => Navigator.of(ctx).pop(),
          builder: (ctx, state) => Scaffold(
            backgroundColor: MsColors.black,
            body: AnalysisView(
              preview: preview,
              ready: state is EstimationSuccess,
              onReadyShown: () => Navigator.of(ctx).pop(),
            ),
          ),
        ),
      );
}
