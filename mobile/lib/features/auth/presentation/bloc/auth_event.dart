import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;

  LoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class RegisterRequested extends AuthEvent {
  final String email;
  final String password;
  final String fullName;

  RegisterRequested({required this.email, required this.password, required this.fullName});

  @override
  List<Object?> get props => [email, password, fullName];
}

class GoogleSignInRequested extends AuthEvent {}

/// « Mot de passe oublié ? » : envoie le lien de réinitialisation à [email].
class PasswordResetRequested extends AuthEvent {
  final String email;

  PasswordResetRequested(this.email);

  @override
  List<Object?> get props => [email];
}

class VerificationEmailResent extends AuthEvent {}

/// Le lien de confirmation a-t-il été ouvert ? (vérifié régulièrement par l'écran)
class EmailVerificationChecked extends AuthEvent {}

class LogoutRequested extends AuthEvent {}

/// L'utilisateur a confirmé la suppression définitive de son compte.
class AccountDeletionRequested extends AuthEvent {}

/// Démarrage de l'app : reprend la session en cours, s'il y en a une.
class AuthStarted extends AuthEvent {}
