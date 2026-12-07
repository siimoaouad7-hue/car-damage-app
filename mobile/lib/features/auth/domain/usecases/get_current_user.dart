import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

/// Retrouve l'utilisateur de la session enregistrée au démarrage de l'app.
class GetCurrentUser {
  const GetCurrentUser(this._repository);
  final AuthRepository _repository;

  Future<AuthUser?> call() => _repository.currentUser();
}
