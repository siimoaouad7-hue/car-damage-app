import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

class SendChatMessage {
  const SendChatMessage(this._repository);
  final ChatRepository _repository;

  Future<ChatMessage> call({
    required String message,
    required List<ChatMessage> history,
    String? estimationContext,
  }) =>
      _repository.send(
        message: message.trim(),
        history: history,
        estimationContext: estimationContext,
      );
}
