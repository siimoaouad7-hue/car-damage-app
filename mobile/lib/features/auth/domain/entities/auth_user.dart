import 'package:equatable/equatable.dart';

/// Utilisateur connecté, tel que l'app le connaît.
class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.fullName,
    required this.email,
    this.emailVerified = true,
  });

  final String id;
  final String fullName;
  final String email;

  /// Faux tant que le lien de confirmation reçu par e-mail n'a pas été ouvert.
  final bool emailVerified;

  @override
  List<Object?> get props => [id, fullName, email, emailVerified];
}
