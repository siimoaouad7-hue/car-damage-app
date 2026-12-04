import 'package:equatable/equatable.dart';
import '../../domain/validation/password_strength.dart';

/// Méthode d'inscription choisie.
enum RegisterMethod { email, phone }

/// État d'interface du formulaire d'inscription (pas l'appel serveur :
/// celui-ci reste dans l'AuthBloc unique de l'app).
class RegisterFormState extends Equatable {
  const RegisterFormState({
    this.method = RegisterMethod.email,
    this.strength = PasswordStrength.none,
    this.termsAccepted = false,
  });

  final RegisterMethod method;
  final PasswordStrength strength;
  final bool termsAccepted;

  RegisterFormState copyWith({
    RegisterMethod? method,
    PasswordStrength? strength,
    bool? termsAccepted,
  }) =>
      RegisterFormState(
        method: method ?? this.method,
        strength: strength ?? this.strength,
        termsAccepted: termsAccepted ?? this.termsAccepted,
      );

  @override
  List<Object?> get props => [method, strength, termsAccepted];
}
