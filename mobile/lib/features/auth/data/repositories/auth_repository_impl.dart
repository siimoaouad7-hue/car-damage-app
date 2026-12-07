import '../../../../core/error/failures.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_session_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required TokenStorage tokenStorage,
  })  : _remote = remote,
        _tokens = tokenStorage;

  final AuthRemoteDataSource _remote;
  final TokenStorage _tokens;

  @override
  Future<AuthUser> login({required String email, required String password}) async {
    try {
      return await _persist(await _remote.login(email, password));
    } on SessionExpiredFailure {
      // Un 401 à la connexion signifie « identifiants incorrects ».
      throw const InvalidCredentialsFailure();
    }
  }

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
    required String fullName,
  }) async =>
      _persist(await _remote.register(email, password, fullName));

  @override
  Future<void> logout() => _tokens.clear();

  @override
  Future<AuthUser?> currentUser() async {
    final u = await _tokens.readUser();
    // L'e-mail n'est pas gardé sur le téléphone : seul le nom sert à l'accueil.
    return u == null ? null : AuthUser(id: u.id, fullName: u.fullName, email: '');
  }

  Future<AuthUser> _persist(AuthSessionModel session) async {
    await _tokens.saveSession(
      token: session.accessToken,
      userId: session.userId,
      fullName: session.fullName,
    );
    return session.toEntity();
  }
}
