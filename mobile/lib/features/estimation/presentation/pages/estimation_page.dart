import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/widgets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/media/photo_picker.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../bloc/estimation_bloc.dart';
import '../bloc/estimation_event.dart';
import '../bloc/estimation_state.dart';
import '../widgets/capture_panel.dart';
import '../widgets/estimation_result_view.dart';

/// Écran principal : photo → analyse → estimation (neuf / occasion, en MAD).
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

  Future<void> _pick(PhotoSource source) async {
    final photo = await widget.picker.pick(source);
    if (photo == null || !mounted) return;
    setState(() => _preview = Uint8List.fromList(photo.bytes));
    context
        .read<EstimationBloc>()
        .add(AnalyzeImageRequested(bytes: photo.bytes, filename: photo.filename));
  }

  void _reset() {
    setState(() => _preview = null);
    context.read<EstimationBloc>().add(const ResetEstimation());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AppPageScaffold(
      eyebrow: l.estimationEyebrow,
      title: l.estimationTitle,
      subtitle: l.estimationSubtitle,
      actions: [
        AppIconButton(
          icon: Icons.logout_rounded,
          semanticLabel: l.actionLogout,
          onTap: () => context.read<AuthBloc>().add(LogoutRequested()),
        ),
      ],
      body: BlocBuilder<EstimationBloc, EstimationState>(
        builder: (context, state) => switch (state) {
          EstimationLoading() => AppStateMessage.loading(message: l.estimationAnalyzing),
          EstimationSuccess(:final estimation) => EstimationResultView(
              estimation: estimation,
              preview: _preview,
              onRestart: _reset,
            ),
          EstimationFailure(:final failure) => AppStateMessage(
              icon: Icons.error_outline_rounded,
              message: failure.message(l),
              actionLabel: l.actionRetry,
              onAction: _reset,
            ),
          EstimationInitial() => CapturePanel(
              preview: _preview,
              onCamera: () => _pick(PhotoSource.camera),
              onGallery: () => _pick(PhotoSource.gallery),
            ),
        },
      ),
    );
  }
}
