import '../entities/auth_user.dart';

/// Contrat d'authentification. Les écrans et use cases ne connaissent que
/// cette interface (implémentation Firebase + serveur dans data/).
///
/// Les erreurs sont levées sous forme de Failure (core/error/failures.dart).
abstract interface class AuthRepository {
  /// Si l'e-mail n'est pas encore confirmé, l'utilisateur rendu a
  /// [AuthUser.emailVerified] à faux.
  Future<AuthUser> login({required String email, required String password});

  /// Crée le compte et envoie le lien de confirmation (utilisateur non confirmé).
  Future<AuthUser> register({
    required String email,
    required String password,
    required String fullName,
  });

  /// Null si l'utilisateur ferme la fenêtre Google.
  Future<AuthUser?> signInWithGoogle();

  Future<void> sendPasswordReset(String email);

  Future<void> resendVerificationEmail();

  /// Utilisateur confirmé si le lien a été ouvert, sinon null.
  Future<AuthUser?> checkEmailVerified();

  Future<void> logout();

  /// Utilisateur de la session en cours (null si déconnecté).
  Future<AuthUser?> currentUser();

  /// Efface le compte et ses données, côté serveur puis Firebase.
  Future<void> deleteAccount();
}
