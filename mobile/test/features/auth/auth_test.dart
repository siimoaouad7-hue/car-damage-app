import 'package:car_damage_app/core/error/failures.dart';
import 'package:car_damage_app/core/storage/token_storage.dart';
import 'package:car_damage_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:car_damage_app/features/auth/data/models/auth_session_model.dart';
import 'package:car_damage_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:car_damage_app/features/auth/domain/usecases/get_current_user.dart';
import 'package:car_damage_app/features/auth/domain/usecases/login_user.dart';
import 'package:car_damage_app/features/auth/domain/usecases/logout_user.dart';
import 'package:car_damage_app/features/auth/domain/usecases/register_user.dart';
import 'package:car_damage_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:car_damage_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:car_damage_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryTokens implements TokenStorage {
  String? token;
  @override
  Future<void> saveSession({required String token, required String userId, required String fullName}) async =>
      this.token = token;
  @override
  Future<String?> readToken() async => token;
  @override
  Future<({String id, String fullName})?> readUser() async => token == null ? null : (id: 'u1', fullName: 'Test');
  @override
  Future<void> clear() async => token = null;
}

class _FakeRemote implements AuthRemoteDataSource {
  Failure? fail;
  String? lastEmail;
  static const _session = AuthSessionModel(
      accessToken: 'tok', userId: 'u1', fullName: 'Test', email: 'a@b.ma');

  @override
  Future<AuthSessionModel> login(String email, String password) async {
    lastEmail = email;
    if (fail != null) throw fail!;
    return _session;
  }

  @override
  Future<AuthSessionModel> register(String email, String password, String fullName) async {
    if (fail != null) throw fail!;
    return _session;
  }
}

void main() {
  late _FakeRemote remote;
  late _MemoryTokens tokens;
  late AuthBloc bloc;

  setUp(() {
    remote = _FakeRemote();
    tokens = _MemoryTokens();
    final repo = AuthRepositoryImpl(remote: remote, tokenStorage: tokens);
    bloc = AuthBloc(
      loginUser: LoginUser(repo),
      registerUser: RegisterUser(repo),
      logoutUser: LogoutUser(repo),
      getCurrentUser: GetCurrentUser(repo),
    );
  });

  tearDown(() => bloc.close());

  test('connexion réussie : jeton enregistré, email nettoyé, AuthSuccess', () async {
    bloc.add(LoginRequested(email: '  a@b.ma ', password: 'secret1'));
    await expectLater(bloc.stream, emitsInOrder([isA<AuthLoading>(), isA<AuthSuccess>()]));
    expect(tokens.token, 'tok');
    expect(remote.lastEmail, 'a@b.ma');
  });

  test('401 à la connexion → identifiants incorrects', () async {
    remote.fail = const SessionExpiredFailure();
    bloc.add(LoginRequested(email: 'a@b.ma', password: 'x'));
    await expectLater(
      bloc.stream,
      emitsInOrder([
        isA<AuthLoading>(),
        isA<AuthFailure>().having((s) => s.failure, 'failure', isA<InvalidCredentialsFailure>()),
      ]),
    );
  });

  test('email déjà utilisé à l\'inscription → ConflictFailure', () async {
    remote.fail = const ConflictFailure();
    bloc.add(RegisterRequested(email: 'a@b.ma', password: 'secret1', fullName: 'T'));
    await expectLater(
      bloc.stream,
      emitsInOrder([
        isA<AuthLoading>(),
        isA<AuthFailure>().having((s) => s.failure, 'failure', isA<ConflictFailure>()),
      ]),
    );
  });

  test('déconnexion : jeton effacé', () async {
    tokens.token = 'tok';
    bloc.add(LogoutRequested());
    await expectLater(bloc.stream, emits(isA<AuthInitial>()));
    expect(tokens.token, isNull);
  });

  test('démarrage avec une session enregistrée : AuthSuccess avec le nom', () async {
    tokens.token = 'tok';
    bloc.add(AuthStarted());
    await expectLater(
        bloc.stream, emits(isA<AuthSuccess>().having((s) => s.user.fullName, 'nom', 'Test')));
  });
}
