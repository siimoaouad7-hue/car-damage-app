import 'package:flutter/material.dart';
import 'ms/ms.dart';

/// Message centré (vide, erreur, chargement) avec icône et action.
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
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(MsSize.xxl),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (loading)
              const SizedBox.square(
                dimension: MsSize.xl,
                child: CircularProgressIndicator(strokeWidth: 2, color: MsColors.goldDark),
              )
            else if (icon != null)
              Icon(icon, size: MsSize.iconLarge, color: MsColors.textMuted),
            const SizedBox(height: MsSize.lg),
            if (message.isNotEmpty) Text(message, textAlign: TextAlign.center, style: MsText.body(context)),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: MsSize.sm),
              MsLink(label: actionLabel!, onTap: onAction),
            ],
          ]),
        ),
      );
}
