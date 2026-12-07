import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_interior_colors.dart';
import '../../../../core/design_system/app_interior_text.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/interior/interior.dart';
import '../../../home/presentation/cubit/home_tab_cubit.dart';
import '../../domain/entities/estimation.dart';
import 'estimation_summary.dart';

/// Résultat : retour, photo, total animé (neuf / occasion), pièces,
/// puis « Demander conseil à l'expert » (ouvre le chat).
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
    final m = AppInteriorColors.of(context);
    return InteriorScaffold(
      title: l.resultTitle,
      leading: InteriorIconButton.back(onTap: onRestart, semanticLabel: l.actionBack),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(AppInteriorLayout.pagePadding, AppSpacing.xs,
            AppInteriorLayout.pagePadding, AppSpacing.xxxl),
        children: [
          if (preview != null) ...[
            RiseIn(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppInteriorLayout.cardRadius),
                child: SizedBox(
                  height: AppLayout.previewHeight - AppSpacing.h40,
                  child: Image.memory(preview!, fit: BoxFit.cover),
                ),
              ),
            ),
            const SizedBox(height: AppInteriorLayout.gap),
          ],
          EstimationSummary(estimation: estimation),
          const SizedBox(height: AppInteriorLayout.gap * 1.5),
          Pressable(
            onTap: () => context.read<HomeTabCubit>().select(HomeTab.assistant),
            semanticLabel: l.resultAskExpert,
            child: Container(
              height: AppInteriorLayout.ctaHeight,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: m.saffron, borderRadius: BorderRadius.circular(AppRadius.pill)),
              child: ExcludeSemantics(
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.forum_outlined, color: m.onSaffron, size: AppIconSize.md),
                  const SizedBox(width: AppSpacing.sm),
                  Text(l.resultAskExpert, style: AppInteriorText.button(context).copyWith(color: m.onSaffron)),
                ]),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Pressable(
            onTap: onRestart,
            semanticLabel: l.resultNewPhoto,
            child: SizedBox(
              height: AppSpacing.textButtonHeight,
              child: Center(
                child: ExcludeSemantics(
                  child: Text(l.resultNewPhoto, style: AppInteriorText.button(context).copyWith(color: m.hero)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
