import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_durations.dart';
import '../../../../core/design_system/app_interior_colors.dart';
import '../../../../core/design_system/app_interior_text.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/interior/interior.dart';
import '../../domain/entities/chat_message.dart';

/// Bulle : utilisateur à la fin (bleu Majorelle), expert au début (carte
/// blanche). Le côté s'inverse tout seul en arabe ; entrée en fondu montant.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final m = AppInteriorColors.of(context);
    final mine = message.isUser;
    const r = Radius.circular(AppInteriorLayout.cardRadius);
    const tail = Radius.circular(AppSpacing.tight);
    return RiseIn(
      child: Align(
        alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * AppInteriorLayout.bubbleMaxRatio,
          ),
          margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          decoration: BoxDecoration(
            color: mine ? m.hero : m.surface,
            borderRadius: BorderRadiusDirectional.only(
              topStart: r, topEnd: r,
              bottomStart: mine ? r : tail,
              bottomEnd: mine ? tail : r,
            ),
            boxShadow: mine ? null : [BoxShadow(color: m.shadow, blurRadius: AppInteriorLayout.shadowBlur)],
          ),
          child: Text(message.content, style: AppInteriorText.body(context, color: mine ? m.onHero : m.ink)),
        ),
      ),
    );
  }
}

/// Trois points qui sautillent pendant que l'expert répond.
class ChatTypingIndicator extends StatefulWidget {
  const ChatTypingIndicator({super.key});

  @override
  State<ChatTypingIndicator> createState() => _ChatTypingIndicatorState();
}

class _ChatTypingIndicatorState extends State<ChatTypingIndicator> with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(vsync: this, duration: AppInteriorDurations.dots);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (motionEnabled(context) && !_ctrl.isAnimating) _ctrl.repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = AppInteriorColors.of(context);
    return Semantics(
      label: AppLocalizations.of(context)!.chatTyping,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.field),
          decoration: BoxDecoration(color: m.surface, borderRadius: BorderRadius.circular(AppInteriorLayout.cardRadius)),
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.xs),
                  Transform.translate(
                    offset: Offset(0, -AppSpacing.xs * _bounce((_ctrl.value - i * 0.18) % 1)),
                    child: Container(
                      width: AppInteriorLayout.dotSize,
                      height: AppInteriorLayout.dotSize,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: m.saffron),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 0 → 1 → 0 sur la première moitié du cycle, immobile ensuite.
  static double _bounce(double t) => t < 0.5 ? Curves.easeInOut.transform(1 - (t * 4 - 1).abs()) : 0;
}
