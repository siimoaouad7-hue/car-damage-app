import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/media/pending_photo.dart';
import '../../../../core/media/photo_picker.dart';
import '../../../../core/router/app_router.dart';
import '../../../history/presentation/cubit/history_cubit.dart';
import '../../../home/presentation/widgets/home_dashboard.dart';
import '../bloc/estimation_bloc.dart';
import '../bloc/estimation_event.dart';
import '../bloc/estimation_state.dart';
import '../widgets/analysis_route.dart';
import '../widgets/estimation_failure_text.dart';
import '../widgets/estimation_result_view.dart';

/// Parcours principal : accueil (photo ou galerie) → analyse animée →
/// résultat (neuf / occasion, en MAD). Fondu entre les étapes.
class EstimationPage extends StatelessWidget {
  const EstimationPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => getIt<EstimationBloc>(),
        child: _EstimationView(picker: getIt<PhotoPicker>(), pending: getIt<PendingPhoto>()),
      );
}

class _EstimationView extends StatefulWidget {
  const _EstimationView({required this.picker, required this.pending});
  final PhotoPicker picker;
  final PendingPhoto pending;

  @override
  State<_EstimationView> createState() => _EstimationViewState();
}

class _EstimationViewState extends State<_EstimationView> {
  Uint8List? _preview;

  @override
  void initState() {
    super.initState();
    // Photo prise sans compte : analysée dès l'arrivée après l'inscription.
    final photo = widget.pending.take();
    if (photo != null) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _analyze(photo) : null);
  }

  Future<void> _pick(PhotoSource source) async {
    final photo = await widget.picker.pick(source);
    if (photo != null && mounted) _analyze(photo);
  }

  void _analyze(PickedPhoto photo) {
    final preview = Uint8List.fromList(photo.bytes);
    setState(() => _preview = preview);
    context
        .read<EstimationBloc>()
        .add(AnalyzeImageRequested(bytes: photo.bytes, filename: photo.filename));
    openAnalysis(context, preview);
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
        duration: msMotion(context) ? MsDurations.medium : Duration.zero,
        child: KeyedSubtree(
          key: ValueKey(state.runtimeType),
          child: switch (state) {
            // L'analyse s'affiche en plein écran par-dessus (openAnalysis).
            EstimationLoading() => const ColoredBox(color: MsColors.black),
            EstimationSuccess(:final estimation) => EstimationResultView(
                estimation: estimation,
                preview: _preview,
                onRestart: _reset,
              ),
            EstimationFailure(:final failure) => SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(MsSize.screenPadding),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: MsBackButton(tooltip: l.actionBack, onTap: _reset),
                    ),
                    const Spacer(),
                    const Icon(Icons.error_outline_rounded, color: MsColors.damage, size: MsSize.iconLarge),
                    const SizedBox(height: MsSize.lg),
                    Text(estimationFailureMessage(failure, l),
                        textAlign: TextAlign.center, style: MsText.body(context)),
                    const SizedBox(height: MsSize.xl),
                    MsButton(label: l.actionRetry, onTap: _reset),
                    const Spacer(),
                  ]),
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
