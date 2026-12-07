import 'package:flutter/material.dart';
import 'ms/ms.dart';

/// Affiche un message d'erreur flottant (rouge « dégât » réservé aux erreurs).
void showAppError(BuildContext context, String message) =>
    _show(context, message, MsColors.damage, MsColors.white);

/// Affiche une information neutre (noir de la charte).
void showAppInfo(BuildContext context, String message) =>
    _show(context, message, MsColors.black, MsColors.white);

void _show(BuildContext context, String message, Color bg, Color fg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message, style: MsText.label(context, color: fg)),
      backgroundColor: bg,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(MsSize.radiusSm)),
    ));
}
