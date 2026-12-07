import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_interior_colors.dart';
import '../../../../core/design_system/app_interior_text.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/interior/interior.dart';
import '../../domain/validation/chat_message_rules.dart';

/// Barre de saisie en pilule blanche + bouton d'envoi rond safran.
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
    final text = ChatMessageRules.normalize(_ctrl.text);
    if (text == null) return; // message vide ou fait d'espaces : rien à envoyer
    widget.onSend(text);
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final m = AppInteriorColors.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
          AppInteriorLayout.pagePadding, AppSpacing.sm, AppInteriorLayout.pagePadding, AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: m.surface,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                boxShadow: [BoxShadow(color: m.shadow, blurRadius: AppInteriorLayout.shadowBlur)],
              ),
              child: TextField(
                controller: _ctrl,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(ChatMessageRules.maxLength),
                ],
                onSubmitted: (_) => _submit(),
                style: AppInteriorText.body(context),
                decoration: InputDecoration(
                  hintText: l.chatHint,
                  hintStyle: AppInteriorText.caption(context).copyWith(fontSize: 15),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl, vertical: AppSpacing.md),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Pressable(
            onTap: _submit,
            semanticLabel: l.chatSend,
            child: Container(
              width: AppInteriorLayout.iconButton,
              height: AppInteriorLayout.iconButton,
              decoration: BoxDecoration(shape: BoxShape.circle, color: m.saffron),
              // send_rounded a matchTextDirection : il se retourne seul en arabe.
              child: Icon(Icons.send_rounded, color: m.onSaffron, size: AppIconSize.md),
            ),
          ),
        ],
      ),
    );
  }
}
