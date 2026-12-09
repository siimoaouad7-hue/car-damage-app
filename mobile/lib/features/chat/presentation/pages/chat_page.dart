import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/app_snackbar.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_message.dart';
import '../cubit/chat_cubit.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/chat_suggestions.dart';
import '../widgets/estimation_reminder.dart';

/// Écran 11 — Assistant : rappel de l'estimation, conversation, suggestions
/// et champ de saisie.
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
    final language = Localizations.localeOf(context).languageCode;
    void send(String text) => cubit.send(text, language: language);
    return BlocListener<ChatCubit, ChatState>(
      listenWhen: (a, b) => b.failure != null && a.failure != b.failure,
      listener: (ctx, s) => showAppError(ctx, s.failure!.message(l)),
      child: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
                MsSize.screenPadding, MsSize.screenPadding, MsSize.sm, MsSize.md),
            child: Row(children: [
              Container(
                width: MsSize.avatar,
                height: MsSize.avatar,
                padding: const EdgeInsets.all(MsSize.xs),
                decoration: BoxDecoration(color: MsColors.black, borderRadius: BorderRadius.circular(MsSize.md)),
                child: const GoldCorners(
                  length: MsSize.cornerLengthSm,
                  child: Icon(Icons.support_agent_rounded, color: MsColors.gold, size: MsSize.icon),
                ),
              ),
              const SizedBox(width: MsSize.md),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.chatTitle, style: MsText.title(context)),
                  Text(l.chatSubtitle, style: MsText.caption(context)),
                ]),
              ),
              IconButton(
                tooltip: l.actionClear,
                onPressed: cubit.clear,
                icon: const Icon(Icons.delete_outline_rounded, color: MsColors.black),
              ),
            ]),
          ),
          const EstimationReminder(),
          Expanded(
            child: BlocBuilder<ChatCubit, ChatState>(
              builder: (context, s) {
                if (s.messages.isEmpty) return ChatSuggestions(onPick: send);
                final items = s.messages.reversed.toList();
                return ListView.builder(
                  reverse: true, // le dernier message reste visible en bas
                  padding: const EdgeInsets.symmetric(horizontal: MsSize.screenPadding, vertical: MsSize.sm),
                  itemCount: items.length + (s.sending ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (s.sending && i == 0) return const ChatTypingIndicator();
                    return ChatBubble(message: items[i - (s.sending ? 1 : 0)]);
                  },
                );
              },
            ),
          ),
          ChatInputBar(onSend: send),
        ]),
      ),
    );
  }
}
