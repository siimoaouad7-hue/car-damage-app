import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../home/presentation/cubit/home_tab_cubit.dart';
import '../../domain/entities/estimation.dart';
import 'damage_photo.dart';
import 'estimation_summary.dart';
import 'report_error_sheet.dart';

/// Écran 8 — Estimation : photo annotée sur fond noir, puis une feuille
/// claire avec le résumé et les boutons « Une question » / « Garagistes ».
class EstimationResultView extends StatelessWidget {
  const EstimationResultView({
    super.key,
    required this.estimation,
    required this.preview,
    required this.onRestart,
  });

  final Estimation estimation;
  final Uint8List? preview;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final tabs = context.read<HomeTabCubit>();
    final top = MediaQuery.paddingOf(context).top;
    return ListView(padding: EdgeInsets.zero, children: [
      Container(
        color: MsColors.black,
        padding: EdgeInsets.fromLTRB(0, top, 0, MsSize.xl),
        child: Stack(children: [
          if (preview != null)
            DamagePhoto(bytes: preview!, lines: estimation.lines)
          else
            const SizedBox(height: MsSize.avatar + MsSize.xl),
          PositionedDirectional(
            top: MsSize.md,
            start: MsSize.md,
            child: MsBackButton(onDark: true, tooltip: l.actionBack, onTap: onRestart),
          ),
        ]),
      ),
      // La feuille claire remonte un peu sur la photo.
      Transform.translate(
        offset: const Offset(0, -MsSize.xl),
        child: Container(
          padding: const EdgeInsets.all(MsSize.screenPadding),
          decoration: const BoxDecoration(
            color: MsColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(MsSize.radiusLg)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l.resultTitle, style: MsText.title(context)),
            const SizedBox(height: MsSize.lg),
            EstimationSummary(estimation: estimation),
            const SizedBox(height: MsSize.xl),
            Row(children: [
              Expanded(
                child: MsButton(
                  label: l.resultQuestion,
                  icon: Icons.forum_outlined,
                  onTap: () => tabs.select(HomeTab.assistant),
                ),
              ),
              const SizedBox(width: MsSize.md),
              Expanded(
                child: MsButton(
                  label: l.navGarages,
                  icon: Icons.build_outlined,
                  tone: MsButtonTone.white,
                  onTap: () => tabs.select(HomeTab.garages),
                ),
              ),
            ]),
            const SizedBox(height: MsSize.sm),
            Center(child: MsLink(label: l.resultNewPhoto, onTap: onRestart)),
            Center(
              child: MsLink(
                label: l.reportOpen,
                color: MsColors.textSecondary,
                onTap: () => showReportErrorSheet(context, estimation.id, preview),
              ),
            ),
          ]),
        ),
      ),
    ]);
  }
}
