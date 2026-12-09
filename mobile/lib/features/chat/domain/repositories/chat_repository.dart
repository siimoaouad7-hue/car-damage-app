import '../entities/chat_message.dart';

/// Contrat de l'assistant. Lève des Failure en cas d'erreur.
abstract interface class ChatRepository {
  /// Envoie [message] avec l'[history] de la conversation ; retourne la réponse.
  Future<ChatMessage> send({
    required String message,
    required List<ChatMessage> history,
    String? estimationId,
    String language = 'fr',
  });
}
