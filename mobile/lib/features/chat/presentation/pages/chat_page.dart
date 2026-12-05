import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_interior_colors.dart';
import '../../../../core/design_system/app_interior_text.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/interior/interior.dart';
import '../../../../core/design_system/widgets/widgets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_message.dart';
import '../cubit/chat_cubit.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/chat_suggestions.dart';

class ChatPage extends StatelessWidget {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => getIt<ChatCubit>(),
        child: const _ChatView(),
      );
}

class _ChatView extends StatelessWidget {
  const _ChatView();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final m = AppInteriorColors.of(context);
    final cubit = context.read<ChatCubit>();
    return BlocListener<ChatCubit, ChatState>(
      listenWhen: (a, b) => b.failure != null && a.failure != b.failure,
      listener: (ctx, s) => showAppError(ctx, s.failure!.message(l)),
      child: InteriorScaffold(
        header: Row(
          children: [
            InteriorBadge(
              tint: m.saffron,
              child: Icon(Icons.support_agent_rounded, color: m.onSaffron, size: AppIconSize.md),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.chatTitle, style: AppInteriorText.headline(context)),
                  Text(l.chatSubtitle, style: AppInteriorText.caption(context)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          InteriorIconButton(icon: Icons.delete_outline_rounded, semanticLabel: l.actionClear, onTap: cubit.clear),
        ],
        bottom: ChatInputBar(onSend: cubit.send),
        body: BlocBuilder<ChatCubit, ChatState>(
          builder: (context, s) {
            if (s.messages.isEmpty) return ChatSuggestions(onPick: cubit.send);
            final items = s.messages.reversed.toList();
            return ListView.builder(
              reverse: true, // le dernier message reste visible en bas
              padding: const EdgeInsets.symmetric(
                  horizontal: AppInteriorLayout.pagePadding, vertical: AppSpacing.sm),
              itemCount: items.length + (s.sending ? 1 : 0),
              itemBuilder: (_, i) {
                if (s.sending && i == 0) return const ChatTypingIndicator();
                return ChatBubble(message: items[i - (s.sending ? 1 : 0)]);
              },
            );
          },
        ),
      ),
    );
  }
}
