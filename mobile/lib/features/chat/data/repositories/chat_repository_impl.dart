import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_data_source.dart';

class ChatRepositoryImpl implements ChatRepository {
  const ChatRepositoryImpl(this._remote);
  final ChatRemoteDataSource _remote;

  @override
  Future<ChatMessage> send({
    required String message,
    required List<ChatMessage> history,
    String? estimationId,
    String language = 'fr',
  }) async =>
      ChatMessage(
        role: ChatRole.assistant,
        content: await _remote.send(message, history, estimationId, language),
      );
}
