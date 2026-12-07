import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../domain/entities/chat_message.dart';

/// Bulle : client à la fin (noire), assistant au début (blanche). Le côté
/// s'inverse tout seul en arabe.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message});
  final ChatMessage message;

  /// Largeur maximale d'une bulle, en part de l'écran.
  static const _maxWidth = 0.78;

  @override
  Widget build(BuildContext context) {
    final mine = message.isUser;
    const r = Radius.circular(MsSize.radiusSm);
    const tail = Radius.circular(MsSize.xs);
    return Align(
      alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * _maxWidth),
        margin: const EdgeInsets.symmetric(vertical: MsSize.xs),
        padding: const EdgeInsets.symmetric(horizontal: MsSize.lg, vertical: MsSize.md),
        decoration: BoxDecoration(
          color: mine ? MsColors.black : MsColors.card,
          border: mine ? null : Border.all(color: MsColors.border),
          borderRadius: BorderRadiusDirectional.only(
            topStart: r,
            topEnd: r,
            bottomStart: mine ? r : tail,
            bottomEnd: mine ? tail : r,
          ),
        ),
        child: Text(message.content, style: MsText.body(context, color: mine ? MsColors.white : MsColors.black)),
      ),
    );
  }
}

/// Trois points or qui pulsent pendant que l'assistant répond.
class ChatTypingIndicator extends StatelessWidget {
  const ChatTypingIndicator({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
        label: AppLocalizations.of(context)!.chatTyping,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: MsSize.xs),
            padding: const EdgeInsets.all(MsSize.lg),
            decoration: BoxDecoration(
              color: MsColors.card,
              border: Border.all(color: MsColors.border),
              borderRadius: BorderRadius.circular(MsSize.radiusSm),
            ),
            child: MsPulse(
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: MsSize.xs),
                  Container(
                    width: MsSize.dot,
                    height: MsSize.dot,
                    decoration: const BoxDecoration(color: MsColors.gold, shape: BoxShape.circle),
                  ),
                ],
              ]),
            ),
          ),
        ),
      );
}
