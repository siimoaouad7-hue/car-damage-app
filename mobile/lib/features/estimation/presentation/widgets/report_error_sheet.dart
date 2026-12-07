import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/error/failures.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../../domain/entities/error_report.dart';
import '../cubit/report_error_cubit.dart';
import 'report_photo.dart';

/// Ouvre la feuille « Ce n'est pas correct » ; un merci s'affiche après l'envoi.
Future<void> showReportErrorSheet(BuildContext context, String estimationId, Uint8List? photo) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: MsColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(MsSize.radiusLg)),
    ),
    builder: (_) => BlocProvider(
      create: (_) => getIt<ReportErrorCubit>(),
      child: ReportErrorSheet(estimationId: estimationId, photo: photo),
    ),
  );
  if (sent == true && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.reportThanks)));
  }
}

class ReportErrorSheet extends StatefulWidget {
  const ReportErrorSheet({super.key, required this.estimationId, this.photo});

  final String estimationId;
  final Uint8List? photo;

  @override
  State<ReportErrorSheet> createState() => _ReportErrorSheetState();
}

class _ReportErrorSheetState extends State<ReportErrorSheet> {
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<ReportErrorCubit>();
    final labels = {
      ReportKind.falseDamage: l.reportFalseDamage,
      ReportKind.missingDamage: l.reportMissingDamage,
      ReportKind.wrongPart: l.reportWrongPart,
    };
    return BlocConsumer<ReportErrorCubit, ReportErrorState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, s) {
        if (s.status == ReportStatus.sent) Navigator.of(context).pop(true);
      },
      builder: (context, s) {
        final missing = s.kinds.contains(ReportKind.missingDamage);
        return SingleChildScrollView(
          padding: EdgeInsetsDirectional.fromSTEB(MsSize.screenPadding, MsSize.xl,
              MsSize.screenPadding, MsSize.xl + MediaQuery.viewInsetsOf(context).bottom),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l.reportTitle, style: MsText.title(context)),
            const SizedBox(height: MsSize.md),
            for (final kind in ReportKind.values)
              _CheckRow(
                label: labels[kind]!,
                value: s.kinds.contains(kind),
                onChanged: (_) => cubit.toggleKind(kind),
              ),
            if (missing && widget.photo != null) ...[
              const SizedBox(height: MsSize.sm),
              Text(l.reportTapHint, style: MsText.caption(context)),
              const SizedBox(height: MsSize.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(MsSize.radiusSm),
                child: ReportPhoto(bytes: widget.photo!, points: s.points, onTap: cubit.tapPhoto),
              ),
            ],
            const SizedBox(height: MsSize.lg),
            AuthTextField(
              controller: _comment,
              label: l.reportComment,
              icon: Icons.notes_outlined,
              validator: (_) => null,
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: [LengthLimitingTextInputFormatter(ErrorReport.maxComment)],
            ),
            const SizedBox(height: MsSize.sm),
            _CheckRow(label: l.reportConsent, value: s.consent, onChanged: cubit.setConsent),
            if (s.status == ReportStatus.failed && s.failure != null) ...[
              const SizedBox(height: MsSize.sm),
              Text(
                s.failure is ConflictFailure ? l.reportAlreadySent : s.failure!.message(l),
                style: MsText.label(context, color: MsColors.damage),
              ),
            ],
            const SizedBox(height: MsSize.lg),
            MsButton(
              label: l.reportSend,
              ready: s.kinds.isNotEmpty,
              loading: s.status == ReportStatus.sending,
              onTap: s.kinds.isEmpty ? null : () => cubit.send(widget.estimationId, _comment.text),
            ),
          ]),
        );
      },
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.label, required this.value, required this.onChanged});

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: InkWell(
          onTap: () => onChanged(!value),
          borderRadius: BorderRadius.circular(MsSize.sm),
          child: Row(children: [
            Checkbox(
              value: value,
              onChanged: (v) => onChanged(v ?? false),
              activeColor: MsColors.black,
              checkColor: MsColors.gold,
              side: const BorderSide(color: MsColors.textMuted),
            ),
            Expanded(child: Text(label, style: MsText.body(context, color: MsColors.black))),
          ]),
        ),
      );
}
