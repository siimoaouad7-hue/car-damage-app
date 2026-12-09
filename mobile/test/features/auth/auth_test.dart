import 'package:car_damage_app/core/error/failures.dart';
import 'package:car_damage_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:car_damage_app/features/auth/data/datasources/firebase_auth_data_source.dart';
import 'package:car_damage_app/features/auth/data/models/user_profile_model.dart';
import 'package:car_damage_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:car_damage_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:car_damage_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:car_damage_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/auth_bloc_for.dart';

/// Firebase en mémoire : un compte, confirmé ou non.
class _FakeFirebase extends ChangeNotifier implements FirebaseAuthDataSource {
  FirebaseAccount? account;
  bool verifiedOnReload = false;
  Failure? fail;
  String? lastEmail, resetSentTo;
  int verificationsSent = 0;
  bool signedInRecently = true;
  bool deleted = false;

  @override
  FirebaseAccount? get current => account;
  @override
  bool get isSignedIn => account?.emailVerified ?? false;
  @override
  Future<String?> idToken() async => account == null ? null : 'tok';
  @override
  Future<void> signOut() async => account = null;

  @override
  Future<FirebaseAccount> signIn(String email, String password) async {
    lastEmail = email;
    if (fail != null) throw fail!;
    return account = (email: email, displayName: 'Test', emailVerified: true);
  }

  @override
  Future<FirebaseAccount> register(String email, String password, String fullName) async {
    if (fail != null) throw fail!;
    verificationsSent++;
    return account = (email: email, displayName: fullName, emailVerified: false);
  }

  @override
  Future<FirebaseAccount?> signInWithGoogle() async => account;
  @override
  Future<void> sendPasswordReset(String email) async => resetSentTo = email;
  @override
  Future<void> resendVerification() async => verificationsSent++;
  @override
  Future<void> deleteAccount() async {
    deleted = true;
    account = null;
  }

  @override
  Future<bool> reloadVerified() async {
    if (fail != null) throw fail!;
    if (verifiedOnReload) account = (email: account!.email, displayName: account!.displayName, emailVerified: true);
    return verifiedOnReload;
  }
}

/// Serveur MaScan : compte existant ou à créer.
class _FakeServer implements AuthRemoteDataSource {
  UserProfileModel? profile;
  String? createdWithName;
  bool deletedOnServer = false;
  bool conflictOnCreate = false;

  @override
  Future<UserProfileModel> me() async => profile ?? (throw const NotFoundFailure());

  @override
  Future<UserProfileModel> createProfile(String fullName, {String accountType = 'client'}) async {
    createdWithName = fullName;
    if (conflictOnCreate) {
      // L'autre appui a créé le compte juste avant.
      profile = UserProfileModel(id: 'u1', fullName: fullName, email: 'a@b.ma');
      throw const ConflictFailure();
    }
    return profile = UserProfileModel(id: 'u1', fullName: fullName, email: 'a@b.ma');
  }

  @override
  Future<void> deleteMe() async {
    if (profile == null) throw const NotFoundFailure();
    deletedOnServer = true;
    profile = null;
  }
}

void main() {
  late _FakeFirebase firebase;
  late _FakeServer server;
  late AuthBloc bloc;

  setUp(() {
    firebase = _FakeFirebase();
    server = _FakeServer();
    bloc = authBlocFor(AuthRepositoryImpl(firebase: firebase, remote: server));
  });

  tearDown(() => bloc.close());

  test('connexion : e-mail nettoyé, compte MaScan créé à la première connexion', () async {
    bloc.add(LoginRequested(email: '  a@b.ma ', password: 'secret1'));
    await expectLater(bloc.stream, emitsInOrder([isA<AuthLoading>(), isA<AuthSuccess>()]));
    expect(firebase.lastEmail, 'a@b.ma');
    expect(server.createdWithName, 'Test');
  });

  test('identifiants incorrects → InvalidCredentialsFailure', () async {
    firebase.fail = const InvalidCredentialsFailure();
    bloc.add(LoginRequested(email: 'a@b.ma', password: 'x'));
    await expectLater(
      bloc.stream,
      emitsInOrder([
        isA<AuthLoading>(),
        isA<AuthFailure>().having((s) => s.failure, 'failure', isA<InvalidCredentialsFailure>()),
      ]),
    );
  });

  test('inscription : lien envoyé, puis accueil dès que l\'e-mail est confirmé', () async {
    bloc.add(RegisterRequested(email: 'a@b.ma', password: 'secret12', fullName: 'Ali'));
    await expectLater(bloc.stream,
        emitsInOrder([isA<AuthLoading>(), const AuthNeedsVerification('a@b.ma')]));
    expect(firebase.verificationsSent, 1);
    expect(server.profile, isNull); // pas de compte MaScan avant confirmation

    bloc.add(EmailVerificationChecked()); // pas encore confirmé : rien ne change
    firebase.verifiedOnReload = true;
    bloc.add(EmailVerificationChecked());
    await expectLater(
        bloc.stream, emits(isA<AuthSuccess>().having((s) => s.user.fullName, 'nom', 'Ali')));
  });

  test('vérification de l\'e-mail en échec : message affiché, plus de silence', () async {
    firebase.account = (email: 'a@b.ma', displayName: 'Ali', emailVerified: false);
    firebase.fail = const NetworkFailure();
    bloc.add(EmailVerificationChecked());
    await expectLater(
        bloc.stream, emits(isA<AuthFailure>().having((s) => s.failure, 'failure', isA<NetworkFailure>())));
  });

  test('e-mail déjà utilisé à l\'inscription → ConflictFailure', () async {
    firebase.fail = const ConflictFailure();
    bloc.add(RegisterRequested(email: 'a@b.ma', password: 'secret12', fullName: 'T'));
    await expectLater(
      bloc.stream,
      emitsInOrder([
        isA<AuthLoading>(),
        isA<AuthFailure>().having((s) => s.failure, 'failure', isA<ConflictFailure>()),
      ]),
    );
  });

  test('mot de passe oublié : lien envoyé à l\'adresse nettoyée', () async {
    bloc.add(PasswordResetRequested(' a@b.ma '));
    await expectLater(bloc.stream, emitsInOrder([isA<AuthLoading>(), const AuthLinkSent('a@b.ma')]));
    expect(firebase.resetSentTo, 'a@b.ma');
  });

  test('Google : fenêtre fermée → rien ; compte existant → AuthSuccess', () async {
    bloc.add(GoogleSignInRequested());
    await expectLater(bloc.stream, emitsInOrder([isA<AuthLoading>(), isA<AuthInitial>()]));
    firebase.account = (email: 'a@b.ma', displayName: 'Ali', emailVerified: true);
    server.profile = const UserProfileModel(id: 'u1', fullName: 'Ali Ben', email: 'a@b.ma');
    bloc.add(GoogleSignInRequested());
    await expectLater(bloc.stream, emitsInOrder([
      isA<AuthLoading>(),
      isA<AuthSuccess>().having((s) => s.user.fullName, 'nom du serveur', 'Ali Ben'),
    ]));
  });

  test('déconnexion : session fermée', () async {
    firebase.account = (email: 'a@b.ma', displayName: 'Test', emailVerified: true);
    bloc.add(LogoutRequested());
    await expectLater(bloc.stream, emits(isA<AuthInitial>()));
    expect(firebase.isSignedIn, isFalse);
  });

  test('démarrage : session confirmée → AuthSuccess ; non confirmée → vérification', () async {
    firebase.account = (email: 'a@b.ma', displayName: 'Test', emailVerified: true);
    bloc.add(AuthStarted());
    await expectLater(
        bloc.stream, emits(isA<AuthSuccess>().having((s) => s.user.fullName, 'nom', 'Test')));
    firebase.account = (email: 'a@b.ma', displayName: 'Test', emailVerified: false);
    bloc.add(AuthStarted());
    await expectLater(bloc.stream, emits(const AuthNeedsVerification('a@b.ma')));
  });

  test('double appui : compte déjà créé par l\'autre requête → connecté quand même', () async {
    server.conflictOnCreate = true;
    bloc.add(LoginRequested(email: 'a@b.ma', password: 'secret1'));
    await expectLater(bloc.stream, emitsInOrder([isA<AuthLoading>(), isA<AuthSuccess>()]));
  });

  test('suppression du compte : serveur puis Firebase', () async {
    firebase.account = (email: 'a@b.ma', displayName: 'Ali', emailVerified: true);
    server.profile = const UserProfileModel(id: 'u1', fullName: 'Ali', email: 'a@b.ma');
    bloc.add(AccountDeletionRequested());
    await expectLater(bloc.stream, emitsInOrder([isA<AuthLoading>(), isA<AuthInitial>()]));
    expect(server.deletedOnServer, isTrue);
    expect(firebase.deleted, isTrue);
  });

  test('suppression : connexion trop ancienne → rien n\'est effacé', () async {
    firebase.account = (email: 'a@b.ma', displayName: 'Ali', emailVerified: true);
    firebase.signedInRecently = false;
    server.profile = const UserProfileModel(id: 'u1', fullName: 'Ali', email: 'a@b.ma');
    bloc.add(AccountDeletionRequested());
    await expectLater(bloc.stream, emitsInOrder([
      isA<AuthLoading>(),
      isA<AuthFailure>().having((s) => s.failure, 'failure', isA<RecentLoginRequiredFailure>()),
    ]));
    expect(server.profile, isNotNull);
    expect(firebase.deleted, isFalse);
  });

  test('suppression reprise après coupure : déjà effacé côté serveur → Firebase quand même', () async {
    firebase.account = (email: 'a@b.ma', displayName: 'Ali', emailVerified: true);
    bloc.add(AccountDeletionRequested());
    await expectLater(bloc.stream, emitsInOrder([isA<AuthLoading>(), isA<AuthInitial>()]));
    expect(firebase.deleted, isTrue);
  });

  test('codes d\'erreur Firebase → Failure typées', () {
    expect(mapFirebaseAuthError('invalid-credential'), isA<InvalidCredentialsFailure>());
    expect(mapFirebaseAuthError('email-already-in-use'), isA<ConflictFailure>());
    expect(mapFirebaseAuthError('too-many-requests'), isA<TooManyAttemptsFailure>());
    expect(mapFirebaseAuthError('network-request-failed'), isA<NetworkFailure>());
    expect(mapFirebaseAuthError('weak-password'), isA<ValidationFailure>());
    expect(mapFirebaseAuthError('requires-recent-login'), isA<RecentLoginRequiredFailure>());
  });
}
