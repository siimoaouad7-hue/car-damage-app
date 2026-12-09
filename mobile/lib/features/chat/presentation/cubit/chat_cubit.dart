import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/usecases/send_chat_message.dart';

class ChatState extends Equatable {
  const ChatState({this.messages = const [], this.sending = false, this.failure});

  final List<ChatMessage> messages;
  final bool sending;
  final Failure? failure;

  ChatState copyWith({List<ChatMessage>? messages, bool? sending, Failure? failure}) =>
      ChatState(
        messages: messages ?? this.messages,
        sending: sending ?? this.sending,
        failure: failure,
      );

  @override
  List<Object?> get props => [messages, sending, failure?.runtimeType];
}

class ChatCubit extends Cubit<ChatState> {
  ChatCubit(this._send) : super(const ChatState());

  final SendChatMessage _send;

  /// [language] : code de la langue de l'app (fr, ar, en), pour la réponse.
  Future<void> send(String text, {String language = 'fr'}) async {
    if (text.trim().isEmpty || state.sending) return;
    final history = state.messages;
    final mine = ChatMessage(role: ChatRole.user, content: text.trim());
    emit(state.copyWith(messages: [...history, mine], sending: true));
    try {
      final reply = await _send(message: text, history: history, language: language);
      emit(state.copyWith(messages: [...state.messages, reply], sending: false));
    } on Failure catch (f) {
      emit(state.copyWith(sending: false, failure: f));
    } catch (_) {
      emit(state.copyWith(sending: false, failure: const UnknownFailure()));
    }
  }

  void clear() => emit(const ChatState());
}
