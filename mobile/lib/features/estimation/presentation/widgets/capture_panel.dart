import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/widgets/widgets.dart';

/// Zone de prise de photo : cadre fin façon viseur + 2 actions.
class CapturePanel extends StatelessWidget {
  const CapturePanel({
    super.key,
    required this.preview,
    required this.onCamera,
    required this.onGallery,
  });

  final Uint8List? preview;
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final c = AppColorScheme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.xxl, AppSpacing.sm, AppSpacing.xxl, AppSpacing.xxxl),
      children: [
        AppCard(
          padding: EdgeInsets.zero,
          child: SizedBox(
            height: AppLayout.previewHeight,
            child: preview != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.xxl),
                    child: Image.memory(preview!, fit: BoxFit.cover),
                  )
                : Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: AppIconSize.xl + AppSpacing.xxl,
                          height: AppIconSize.xl + AppSpacing.xxl,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: c.ring),
                          ),
                          child: Icon(Icons.photo_camera_outlined,
                              size: AppIconSize.lg, color: c.accentUi),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(l.estimationPlaceholder,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.caption(context)),
                      ],
                    ),
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        AppPrimaryButton(label: l.estimationTakePhoto, onTap: onCamera),
        const SizedBox(height: AppSpacing.buttonGap),
        AppTextButton(label: l.estimationFromGallery, onTap: onGallery),
      ],
    );
  }
}
