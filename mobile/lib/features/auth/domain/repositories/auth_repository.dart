import '../entities/auth_user.dart';

/// Contrat d'authentification. Les écrans et use cases ne connaissent que
/// cette interface : passer de l'API maison à Firebase (Phase 2) ne
/// demandera qu'une nouvelle implémentation, enregistrée dans core/di.
///
/// Les erreurs sont levées sous forme de Failure (core/error/failures.dart).
abstract interface class AuthRepository {
  Future<AuthUser> login({required String email, required String password});

  Future<AuthUser> register({
    required String email,
    required String password,
    required String fullName,
  });

  Future<void> logout();

  /// Utilisateur de la session enregistrée (null si déconnecté).
  Future<AuthUser?> currentUser();
}
