import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';

/// Affiche un message d'erreur flottant (rouge réservé aux erreurs).
void showAppError(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(
        message,
        style: AppTextStyles.caption(context).copyWith(color: AppColorScheme.errorBg),
      ),
      backgroundColor: AppColorScheme.errorText,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
    ));
}

/// Affiche une information neutre (palette de l'app, pas de rouge).
void showAppInfo(BuildContext context, String message) {
  final c = AppColorScheme.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message, style: AppTextStyles.caption(context).copyWith(color: c.btnFg)),
      backgroundColor: c.btnBg,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
    ));
}
