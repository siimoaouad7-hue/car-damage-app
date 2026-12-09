import '../../../../core/error/failures.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../datasources/firebase_auth_data_source.dart';

/// Firebase prouve qui est l'utilisateur ; le serveur MaScan tient son compte.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({required FirebaseAuthDataSource firebase, required AuthRemoteDataSource remote})
      : _firebase = firebase,
        _remote = remote;

  final FirebaseAuthDataSource _firebase;
  final AuthRemoteDataSource _remote;

  @override
  Future<AuthUser> login({required String email, required String password}) async {
    final account = await _firebase.signIn(email, password);
    if (!account.emailVerified) return unverifiedUser(account);
    return _profile(account.displayName);
  }

  @override
  Future<AuthUser> register({required String email, required String password, required String fullName}) async =>
      unverifiedUser(await _firebase.register(email, password, fullName));

  @override
  Future<AuthUser?> signInWithGoogle() async {
    final account = await _firebase.signInWithGoogle();
    return account == null ? null : _profile(account.displayName); // Google : e-mail déjà confirmé
  }

  @override
  Future<void> sendPasswordReset(String email) => _firebase.sendPasswordReset(email);

  @override
  Future<void> resendVerificationEmail() => _firebase.resendVerification();

  @override
  Future<AuthUser?> checkEmailVerified() async {
    if (!await _firebase.reloadVerified()) return null;
    return _profile(_firebase.current?.displayName ?? '');
  }

  @override
  Future<void> logout() => _firebase.signOut();

  @override
  Future<void> deleteAccount() async {
    // Vérifié AVANT d'effacer les données : sinon le serveur serait vidé
    // et le compte Firebase resterait.
    if (!_firebase.signedInRecently) throw const RecentLoginRequiredFailure();
    try {
      await _remote.deleteMe();
    } on NotFoundFailure {
      // Déjà effacé côté serveur (essai précédent interrompu) : on continue.
    }
    await _firebase.deleteAccount();
  }

  @override
  Future<AuthUser?> currentUser() async {
    final account = _firebase.current;
    if (account == null) return null;
    if (!account.emailVerified) return unverifiedUser(account);
    // Hors ligne au démarrage : on garde le nom connu par Firebase.
    return AuthUser(id: '', fullName: account.displayName, email: account.email);
  }

  /// Compte MaScan : le retrouve, ou le crée à la première connexion confirmée.
  Future<AuthUser> _profile(String fullName) async {
    try {
      return (await _remote.me()).toEntity();
    } on NotFoundFailure {
      try {
        return (await _remote.createProfile(fullName)).toEntity();
      } on ConflictFailure {
        // Double appui : l'autre requête vient de créer le compte.
        return (await _remote.me()).toEntity();
      }
    }
  }
}
