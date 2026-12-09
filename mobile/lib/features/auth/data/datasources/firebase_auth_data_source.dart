import 'dart:async';
import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/auth/auth_session.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/auth_user.dart';

/// Ce que Firebase sait de l'utilisateur (l'identifiant MaScan vient du serveur).
typedef FirebaseAccount = ({String email, String displayName, bool emailVerified});

/// Comptes Firebase : e-mail / mot de passe, Google, liens par e-mail.
abstract interface class FirebaseAuthDataSource implements AuthSession {
  FirebaseAccount? get current;
  Future<FirebaseAccount> signIn(String email, String password);
  Future<FirebaseAccount> register(String email, String password, String fullName);

  /// Null si l'utilisateur ferme la fenêtre Google.
  Future<FirebaseAccount?> signInWithGoogle();
  Future<void> sendPasswordReset(String email);
  Future<void> resendVerification();

  /// Relit le compte chez Firebase : vrai si le lien de confirmation a été ouvert.
  Future<bool> reloadVerified();

  /// Connexion de moins de 5 minutes : Firebase l'exige pour supprimer le compte.
  bool get signedInRecently;

  /// Supprime le compte Firebase (l'utilisateur est alors déconnecté).
  Future<void> deleteAccount();
}

class FirebaseAuthDataSourceImpl extends ChangeNotifier implements FirebaseAuthDataSource {
  FirebaseAuthDataSourceImpl(this._auth) {
    // E-mails de confirmation et de réinitialisation dans la langue du téléphone.
    _auth.setLanguageCode(PlatformDispatcher.instance.locale.languageCode);
    _sub = _auth.userChanges().listen((_) => notifyListeners());
  }

  final FirebaseAuth _auth;
  late final StreamSubscription<User?> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }

  static FirebaseAccount _account(User u) =>
      (email: u.email ?? '', displayName: u.displayName ?? '', emailVerified: u.emailVerified);

  @override
  FirebaseAccount? get current => _auth.currentUser == null ? null : _account(_auth.currentUser!);

  @override
  bool get isSignedIn => _auth.currentUser?.emailVerified ?? false;

  @override
  Future<String?> idToken() async => _auth.currentUser?.getIdToken();

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<FirebaseAccount> signIn(String email, String password) => _guard(() async =>
      _account((await _auth.signInWithEmailAndPassword(email: email, password: password)).user!));

  @override
  Future<FirebaseAccount> register(String email, String password, String fullName) => _guard(() async {
        final user = (await _auth.createUserWithEmailAndPassword(email: email, password: password)).user!;
        await user.updateDisplayName(fullName); // gardé pour créer le compte MaScan après confirmation
        await user.sendEmailVerification();
        await user.reload();
        return _account(_auth.currentUser!);
      });

  @override
  Future<FirebaseAccount?> signInWithGoogle() async {
    try {
      final provider = GoogleAuthProvider();
      final cred = kIsWeb ? await _auth.signInWithPopup(provider) : await _auth.signInWithProvider(provider);
      return _account(cred.user!);
    } on FirebaseAuthException catch (e) {
      // Toujours journalisé : un navigateur qui bloque le stockage tiers (Brave, Safari)
      // fait passer un vrai échec pour « fenêtre fermée par l'utilisateur ».
      debugPrint('[auth] Connexion Google : ${e.code} ${e.message ?? ''}'); // visible dans la console du navigateur
      if (_cancelled.contains(e.code)) return null;
      throw mapFirebaseAuthError(e.code);
    }
  }

  static const _cancelled = {'popup-closed-by-user', 'cancelled-popup-request', 'web-context-canceled', 'canceled'};

  @override
  Future<void> sendPasswordReset(String email) => _guard(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<void> resendVerification() => _guard(() async => _auth.currentUser?.sendEmailVerification());

  @override
  Future<bool> reloadVerified() => _guard(() async {
        await _auth.currentUser?.reload();
        final verified = _auth.currentUser?.emailVerified ?? false;
        // Nouveau jeton : l'ancien dit encore « e-mail non confirmé » au serveur.
        if (verified) await _auth.currentUser!.getIdToken(true);
        notifyListeners();
        return verified;
      });

  @override
  bool get signedInRecently {
    final last = _auth.currentUser?.metadata.lastSignInTime;
    return last != null && DateTime.now().difference(last) < const Duration(minutes: 5);
  }

  @override
  Future<void> deleteAccount() => _guard(() async => _auth.currentUser?.delete());

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on FirebaseAuthException catch (e) {
      throw mapFirebaseAuthError(e.code);
    }
  }
}

/// Traduit un code d'erreur Firebase en [Failure] (fonction pure, testable).
Failure mapFirebaseAuthError(String code) => switch (code) {
      'invalid-credential' || 'wrong-password' || 'user-not-found' || 'user-disabled' ||
      'invalid-login-credentials' =>
        const InvalidCredentialsFailure(),
      'email-already-in-use' || 'account-exists-with-different-credential' => const ConflictFailure(),
      'invalid-email' => const ValidationFailure(['email_invalid']),
      'weak-password' => const ValidationFailure(['password_too_short']),
      'too-many-requests' => const TooManyAttemptsFailure(),
      'network-request-failed' => const NetworkFailure(),
      'requires-recent-login' => const RecentLoginRequiredFailure(),
      _ => const UnknownFailure(),
    };

/// Utilisateur non confirmé, tel que l'app le montre (pas encore de compte MaScan).
AuthUser unverifiedUser(FirebaseAccount a) =>
    AuthUser(id: '', fullName: a.displayName, email: a.email, emailVerified: false);
