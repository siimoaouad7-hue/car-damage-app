import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';

/// Barre de saisie en pilule + bouton d'envoi rond.
class ChatInputBar extends StatefulWidget {
  const ChatInputBar({super.key, required this.onSend});
  final ValueChanged<String> onSend;

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    widget.onSend(text);
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final c = AppColorScheme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: c.panel,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: c.line),
              ),
              child: TextField(
                controller: _ctrl,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _submit(),
                style: AppTextStyles.formInput(context),
                decoration: InputDecoration(
                  hintText: l.chatHint,
                  hintStyle: AppTextStyles.caption(context),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl, vertical: AppSpacing.md),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Semantics(
            button: true,
            label: l.chatSend,
            child: GestureDetector(
              onTap: _submit,
              child: Container(
                width: AppSpacing.buttonHeight - AppSpacing.sm,
                height: AppSpacing.buttonHeight - AppSpacing.sm,
                decoration: BoxDecoration(shape: BoxShape.circle, color: c.btnBg),
                // L'icône d'envoi pointe vers la fin de ligne (retournée en arabe).
                child: Directionality.of(context) == TextDirection.rtl
                    ? Transform.flip(flipX: true, child: Icon(Icons.send_rounded, color: c.btnFg, size: AppIconSize.md))
                    : Icon(Icons.send_rounded, color: c.btnFg, size: AppIconSize.md),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
