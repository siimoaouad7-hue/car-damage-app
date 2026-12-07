import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_durations.dart';
import '../../../../core/design_system/widgets/interior/interior.dart';
import '../../../../core/design_system/widgets/widgets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/media/photo_picker.dart';
import '../../../../core/router/app_router.dart';
import '../../../history/presentation/cubit/history_cubit.dart';
import '../../../home/presentation/widgets/home_dashboard.dart';
import '../bloc/estimation_bloc.dart';
import '../bloc/estimation_event.dart';
import '../bloc/estimation_state.dart';
import '../widgets/analysis_view.dart';
import '../widgets/estimation_failure_text.dart';
import '../widgets/estimation_result_view.dart';

/// Parcours principal : accueil (photo ou galerie) → analyse animée →
/// résultat (neuf / occasion, en MAD). Fondu entre les étapes.
class EstimationPage extends StatelessWidget {
  const EstimationPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => getIt<EstimationBloc>(),
        child: _EstimationView(picker: getIt<PhotoPicker>()),
      );
}

class _EstimationView extends StatefulWidget {
  const _EstimationView({required this.picker});
  final PhotoPicker picker;

  @override
  State<_EstimationView> createState() => _EstimationViewState();
}

class _EstimationViewState extends State<_EstimationView> {
  Uint8List? _preview;
  bool _resultShown = false; // « Estimation prête » a été vue

  Future<void> _pick(PhotoSource source) async {
    final photo = await widget.picker.pick(source);
    if (photo != null && mounted) _analyze(photo);
  }

  void _analyze(PickedPhoto photo) {
    setState(() {
      _preview = Uint8List.fromList(photo.bytes);
      _resultShown = false;
    });
    context
        .read<EstimationBloc>()
        .add(AnalyzeImageRequested(bytes: photo.bytes, filename: photo.filename));
  }

  /// Scanner (écran 6) : il rend la photo prise, analysée ici.
  Future<void> _scan() async {
    final photo = await context.push<PickedPhoto>(AppRoutes.scan);
    if (photo != null && mounted) _analyze(photo);
  }

  void _reset() {
    setState(() => _preview = null);
    context.read<EstimationBloc>().add(const ResetEstimation());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return BlocConsumer<EstimationBloc, EstimationState>(
      // Nouvelle estimation enregistrée : l'historique (et la carte
      // « dernière expertise ») se mettent à jour.
      listenWhen: (_, s) => s is EstimationSuccess,
      listener: (ctx, _) => ctx.read<HistoryCubit>().load(),
      builder: (context, state) => AnimatedSwitcher(
        duration: motionEnabled(context) ? AppInteriorDurations.fade : Duration.zero,
        child: KeyedSubtree(
          // Même clé pendant l'analyse et « Estimation prête » : pas de fondu entre les deux.
          key: ValueKey(state is EstimationLoading || (state is EstimationSuccess && !_resultShown)
              ? EstimationLoading
              : state.runtimeType),
          child: switch (state) {
            EstimationLoading() => AnalysisView(preview: _preview),
            EstimationSuccess() when !_resultShown => AnalysisView(
                preview: _preview,
                ready: true,
                onReadyShown: () => setState(() => _resultShown = true),
              ),
            EstimationSuccess(:final estimation) => EstimationResultView(
                estimation: estimation,
                preview: _preview,
                onRestart: _reset,
              ),
            EstimationFailure(:final failure) => InteriorScaffold(
                title: l.resultTitle,
                leading: InteriorIconButton.back(onTap: _reset, semanticLabel: l.actionBack),
                body: AppStateMessage(
                  icon: Icons.error_outline_rounded,
                  message: estimationFailureMessage(failure, l),
                  actionLabel: l.actionRetry,
                  onAction: _reset,
                ),
              ),
            EstimationInitial() => HomeDashboard(
                onCamera: _scan,
                onGallery: () => _pick(PhotoSource.gallery),
              ),
          },
        ),
      ),
    );
  }
}
