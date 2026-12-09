import 'package:car_damage_app/core/error/failures.dart';
import 'package:car_damage_app/features/chat/domain/entities/chat_message.dart';
import 'package:car_damage_app/features/chat/domain/repositories/chat_repository.dart';
import 'package:car_damage_app/features/chat/domain/usecases/send_chat_message.dart';
import 'package:car_damage_app/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeChat implements ChatRepository {
  Failure? fail;
  List<ChatMessage>? lastHistory;
  String? lastLanguage;

  @override
  Future<ChatMessage> send({
    required String message,
    required List<ChatMessage> history,
    String? estimationId,
    String language = 'fr',
  }) async {
    lastHistory = history;
    lastLanguage = language;
    if (fail != null) throw fail!;
    return const ChatMessage(role: ChatRole.assistant, content: 'ok');
  }
}

void main() {
  test('envoi : message utilisateur puis réponse, historique sans le nouveau message', () async {
    final repo = _FakeChat();
    final cubit = ChatCubit(SendChatMessage(repo));
    await cubit.send('Bonjour');
    expect(cubit.state.messages.map((m) => m.role), [ChatRole.user, ChatRole.assistant]);
    expect(repo.lastHistory, isEmpty);
    await cubit.send('مرحبا', language: 'ar');
    expect(repo.lastLanguage, 'ar');
    expect(cubit.state.sending, isFalse);
  });

  test('erreur réseau : message conservé, Failure exposée', () async {
    final cubit = ChatCubit(SendChatMessage(_FakeChat()..fail = const NetworkFailure()));
    await cubit.send('Bonjour');
    expect(cubit.state.messages, hasLength(1));
    expect(cubit.state.failure, isA<NetworkFailure>());
  });

  test('message vide ignoré', () async {
    final cubit = ChatCubit(SendChatMessage(_FakeChat()));
    await cubit.send('   ');
    expect(cubit.state.messages, isEmpty);
  });
}
