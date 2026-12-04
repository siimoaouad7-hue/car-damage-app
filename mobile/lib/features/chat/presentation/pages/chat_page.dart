import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/widgets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_message.dart';
import '../cubit/chat_cubit.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_input_bar.dart';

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
    final cubit = context.read<ChatCubit>();
    return BlocListener<ChatCubit, ChatState>(
      listenWhen: (a, b) => b.failure != null && a.failure != b.failure,
      listener: (ctx, s) => showAppError(ctx, s.failure!.message(l)),
      child: AppPageScaffold(
        title: l.chatTitle,
        subtitle: l.chatSubtitle,
        actions: [
          AppIconButton(
            icon: Icons.delete_outline_rounded,
            semanticLabel: l.actionClear,
            onTap: cubit.clear,
          ),
        ],
        bottom: ChatInputBar(onSend: cubit.send),
        body: BlocBuilder<ChatCubit, ChatState>(
          builder: (context, s) {
            if (s.messages.isEmpty) {
              return AppStateMessage(icon: Icons.forum_outlined, message: l.chatEmpty);
            }
            final items = s.messages.reversed.toList();
            return ListView.builder(
              reverse: true, // le dernier message reste visible en bas
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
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
