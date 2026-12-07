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

class LogoutRequested extends AuthEvent {}

/// Démarrage de l'app : reprend la session enregistrée, s'il y en a une.
class AuthStarted extends AuthEvent {}
