import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_interior_text.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/interior/interior.dart';
import '../../../settings/presentation/widgets/settings_sheet.dart';
import 'hero_capture_card.dart';
import 'last_estimation_card.dart';
import 'quick_actions.dart';

/// Accueil connecté : salutation bilingue, carte « photo ou galerie »,
/// tuiles rapides et rappel de la dernière expertise.
class EstimationHomeView extends StatelessWidget {
  const EstimationHomeView({super.key, required this.onCamera, required this.onGallery});

  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return InteriorScaffold(
      header: RiseIn(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.homeGreeting, style: AppInteriorText.title(context)),
            Text(l.homeGreetingSub, style: AppInteriorText.body(context).copyWith(fontSize: 15)),
          ],
        ),
      ),
      actions: [
        InteriorIconButton(
          icon: Icons.tune_rounded,
          semanticLabel: l.settingsTitle,
          onTap: () => showSettingsSheet(context),
        ),
      ],
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(AppInteriorLayout.pagePadding, AppSpacing.xs,
            AppInteriorLayout.pagePadding, AppSpacing.xxxl),
        children: [
          HeroCaptureCard(onCamera: onCamera, onGallery: onGallery),
          const SizedBox(height: AppInteriorLayout.gap),
          const QuickActions(),
          const SizedBox(height: AppInteriorLayout.gap),
          const LastEstimationCard(),
        ],
      ),
    );
  }
}
