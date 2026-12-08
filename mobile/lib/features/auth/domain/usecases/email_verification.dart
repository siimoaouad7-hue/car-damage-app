import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

/// Lien de confirmation de l'e-mail : le renvoyer, ou vérifier s'il a été ouvert.
class EmailVerification {
  const EmailVerification(this._repository);
  final AuthRepository _repository;

  Future<void> resend() => _repository.resendVerificationEmail();

  Future<AuthUser?> check() => _repository.checkEmailVerified();
}
