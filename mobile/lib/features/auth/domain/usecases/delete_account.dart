import '../repositories/auth_repository.dart';

/// Suppression définitive du compte par l'utilisateur.
class DeleteAccount {
  const DeleteAccount(this._repository);
  final AuthRepository _repository;

  Future<void> call() => _repository.deleteAccount();
}
