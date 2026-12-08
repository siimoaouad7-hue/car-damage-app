import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/auth_user.dart';

sealed class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Connecté, e-mail confirmé, compte MaScan prêt.
class AuthSuccess extends AuthState {
  const AuthSuccess(this.user);
  final AuthUser user;
  @override
  List<Object?> get props => [user];
}

/// Compte créé mais lien de confirmation pas encore ouvert.
class AuthNeedsVerification extends AuthState {
  const AuthNeedsVerification(this.email);
  final String email;
  @override
  List<Object?> get props => [email];
}

/// Lien envoyé par e-mail (réinitialisation du mot de passe, ou confirmation).
class AuthLinkSent extends AuthState {
  const AuthLinkSent(this.email);
  final String email;
  @override
  List<Object?> get props => [email];
}

class AuthFailure extends AuthState {
  const AuthFailure(this.failure);
  final Failure failure;
  @override
  List<Object?> get props => [failure.runtimeType];
}
