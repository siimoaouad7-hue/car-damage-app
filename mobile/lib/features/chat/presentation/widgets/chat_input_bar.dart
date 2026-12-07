import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/app_snackbar.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../domain/validation/chat_message_rules.dart';

/// Champ de saisie en pilule blanche, micro (bientôt) et envoi rond noir.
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(MsSize.screenPadding, MsSize.sm, MsSize.screenPadding, MsSize.md),
      child: Row(children: [
        Expanded(
          child: TextField(
            controller: _ctrl,
            minLines: 1,
            maxLines: 4,
            textInputAction: TextInputAction.send,
            inputFormatters: [LengthLimitingTextInputFormatter(ChatMessageRules.maxLength)],
            onSubmitted: (_) => _submit(),
            style: MsText.body(context, color: MsColors.black),
            decoration: InputDecoration(
              hintText: l.chatHint,
              hintStyle: MsText.body(context, color: MsColors.textMuted),
              filled: true,
              fillColor: MsColors.card,
              contentPadding: const EdgeInsets.symmetric(horizontal: MsSize.xl, vertical: MsSize.md),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(MsSize.pill),
                borderSide: const BorderSide(color: MsColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(MsSize.pill),
                borderSide: const BorderSide(color: MsColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(MsSize.pill),
                borderSide: const BorderSide(color: MsColors.goldDark),
              ),
              // Micro : pas encore disponible, on le dit au lieu de ne rien faire.
              suffixIcon: IconButton(
                tooltip: l.chatMic,
                onPressed: () => showAppInfo(context, l.chatMicSoon),
                icon: const Icon(Icons.mic_none_rounded, color: MsColors.textMuted, size: MsSize.icon),
              ),
            ),
          ),
        ),
        const SizedBox(width: MsSize.sm),
        IconButton(
          tooltip: l.chatSend,
          onPressed: _submit,
          style: IconButton.styleFrom(
            backgroundColor: MsColors.black,
            fixedSize: const Size.square(MsSize.buttonHeight - MsSize.sm),
          ),
          // send_rounded a matchTextDirection : il se retourne seul en arabe.
          icon: const Icon(Icons.send_rounded, color: MsColors.gold, size: MsSize.icon),
        ),
      ]),
    );
  }
}
