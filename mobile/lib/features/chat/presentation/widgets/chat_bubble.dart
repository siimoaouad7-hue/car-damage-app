import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../domain/entities/chat_message.dart';

/// Bulle de message : utilisateur à la fin (bordeaux), assistant au début
/// (panneau à bord fin). Le côté s'inverse tout seul en arabe.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final mine = message.isUser;
    return Align(
      alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * AppLayout.chatBubbleMaxRatio,
        ),
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.field, vertical: AppSpacing.md - AppSpacing.xxs),
        decoration: BoxDecoration(
          color: mine ? c.btnBg : c.panel,
          border: mine ? null : Border.all(color: c.line),
          borderRadius: BorderRadius.circular(AppRadius.xxl),
        ),
        child: Text(
          message.content,
          style: AppTextStyles.body(context).copyWith(color: mine ? c.btnFg : c.fg),
        ),
      ),
    );
  }
}

/// Trois points discrets pendant que l'assistant répond.
class ChatTypingIndicator extends StatelessWidget {
  const ChatTypingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: SizedBox(
          width: AppIconSize.xl,
          child: LinearProgressIndicator(
            minHeight: AppLayout.accentLineHeight,
            color: c.accentUi,
            backgroundColor: c.line,
          ),
        ),
      ),
    );
  }
}
