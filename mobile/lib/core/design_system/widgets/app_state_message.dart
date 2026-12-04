import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';
import 'app_button.dart';

/// Message centré (vide, erreur, chargement) avec icône fine et action.
class AppStateMessage extends StatelessWidget {
  const AppStateMessage({
    super.key,
    required this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.loading = false,
  });

  const AppStateMessage.loading({super.key, this.message = ''})
      : icon = null,
        actionLabel = null,
        onAction = null,
        loading = true;

  final String message;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loading)
              SizedBox.square(
                dimension: AppIconSize.lg,
                child: CircularProgressIndicator(strokeWidth: 1.5, color: c.accentUi),
              )
            else if (icon != null)
              Icon(icon, size: AppIconSize.xl, color: c.soft),
            const SizedBox(height: AppSpacing.lg),
            if (message.isNotEmpty) Text(message, textAlign: TextAlign.center, style: AppTextStyles.body(context)),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.lg),
              AppTextButton(label: actionLabel!, onTap: onAction!),
            ],
          ],
        ),
      ),
    );
  }
}
