import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/usecases/delete_account.dart';
import '../../domain/usecases/email_verification.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/login_user.dart';
import '../../domain/usecases/logout_user.dart';
import '../../domain/usecases/register_user.dart';
import '../../domain/usecases/send_password_reset.dart';
import '../../domain/usecases/sign_in_with_google.dart';
import 'auth_event.dart';
import 'auth_state.dart';

/// Bloc d'authentification unique de l'app (fourni dans main.dart).
/// Il ne dépend que des use cases : ni Dio, ni stockage, ni Firebase.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required LoginUser loginUser,
    required RegisterUser registerUser,
    required LogoutUser logoutUser,
    required GetCurrentUser getCurrentUser,
    required SignInWithGoogle signInWithGoogle,
    required SendPasswordReset sendPasswordReset,
    required EmailVerification emailVerification,
    required DeleteAccount deleteAccount,
  }) : super(const AuthInitial()) {
    on<LoginRequested>((e, emit) => _run(emit, () => loginUser(email: e.email, password: e.password)));
    on<RegisterRequested>((e, emit) =>
        _run(emit, () => registerUser(email: e.email, password: e.password, fullName: e.fullName)));
    on<GoogleSignInRequested>((_, emit) => _run(emit, signInWithGoogle.call));
    on<PasswordResetRequested>((e, emit) => _run(emit, () async {
          await sendPasswordReset(e.email);
          return AuthLinkSent(e.email.trim());
        }));
    on<VerificationEmailResent>((_, emit) => _run(emit, () async {
          await emailVerification.resend();
          return const AuthLinkSent('');
        }, showLoading: false));
    on<EmailVerificationChecked>((_, emit) async {
      try {
        final user = await emailVerification.check();
        if (user != null) emit(AuthSuccess(user));
      } catch (e, st) {
        // Plus d'échec silencieux : journal pour le diagnostic, message pour l'utilisateur.
        // La même erreur répétée à chaque tour n'est affichée qu'une fois (état identique).
        debugPrint("[auth] Vérification de l'e-mail échouée : $e\n$st"); // console du navigateur
        emit(AuthFailure(e is Failure ? e : const UnknownFailure()));
      }
    });
    on<AuthStarted>((_, emit) async {
      final user = await getCurrentUser();
      if (user != null) emit(_stateFor(user));
    });
    on<LogoutRequested>((_, emit) async {
      await logoutUser();
      emit(const AuthInitial());
    });
    on<AccountDeletionRequested>((_, emit) => _run(emit, () async {
          await deleteAccount();
          return const AuthInitial();
        }));
  }

  static AuthState _stateFor(AuthUser user) =>
      user.emailVerified ? AuthSuccess(user) : AuthNeedsVerification(user.email);

  /// [action] rend un utilisateur, un état, ou null (rien à faire, ex. fenêtre Google fermée).
  Future<void> _run(Emitter<AuthState> emit, Future<Object?> Function() action, {bool showLoading = true}) async {
    if (showLoading) emit(const AuthLoading());
    try {
      final result = await action();
      emit(switch (result) {
        AuthUser user => _stateFor(user),
        AuthState state => state,
        _ => const AuthInitial(),
      });
    } on Failure catch (f) {
      emit(AuthFailure(f));
    } catch (_) {
      emit(const AuthFailure(UnknownFailure()));
    }
  }
}
