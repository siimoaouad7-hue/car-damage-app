/// Stockage de la session (jeton + identité minimale).
///
/// Interface : les repositories et le routeur en dépendent, jamais de
/// flutter_secure_storage directement (inversion des dépendances).
abstract interface class TokenStorage {
  Future<void> saveSession({
    required String token,
    required String userId,
    required String fullName,
  });

  Future<String?> readToken();

  /// Identité enregistrée avec le jeton (null si pas de session).
  Future<({String id, String fullName})?> readUser();

  Future<void> clear();
}
