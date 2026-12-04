import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

class RegisterUser {
  const RegisterUser(this._repository);
  final AuthRepository _repository;

  Future<AuthUser> call({
    required String email,
    required String password,
    required String fullName,
  }) =>
      _repository.register(
        email: email.trim(),
        password: password,
        fullName: fullName.trim(),
      );
}
