import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/chat_message.dart';

abstract interface class ChatRemoteDataSource {
  Future<String> send(String message, List<ChatMessage> history, String? context);
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  const ChatRemoteDataSourceImpl(this._api);
  final ApiClient _api;

  @override
  Future<String> send(String message, List<ChatMessage> history, String? context) async {
    final data = await _api.post(ApiConstants.chat, data: {
      'message': message,
      'history': [
        for (final m in history) {'role': m.role.name, 'content': m.content},
      ],
      if (context != null) 'estimation_context': context,
    });
    return (data as Map<String, dynamic>)['reply'] as String;
  }
}
