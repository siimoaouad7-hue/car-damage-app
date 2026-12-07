/// Règles d'un message envoyé à l'assistant (identiques côté serveur).
abstract final class ChatMessageRules {
  /// Assez pour une question détaillée, assez court pour garder des
  /// réponses rapides et un coût d'appel maîtrisé.
  static const maxLength = 1000;

  static final _spaces = RegExp(r'[ \t]+');

  /// Bords nettoyés et espaces répétés réduits ; null si rien à envoyer.
  static String? normalize(String input) {
    final v = input.trim().replaceAll(_spaces, ' ');
    if (v.isEmpty) return null;
    return v.length > maxLength ? v.substring(0, maxLength) : v;
  }
}
