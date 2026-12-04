import '../../domain/entities/auth_user.dart';

/// DTO de la réponse /auth/login et /auth/register.
class AuthSessionModel {
  const AuthSessionModel({
    required this.accessToken,
    required this.userId,
    required this.fullName,
    required this.email,
  });

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) => AuthSessionModel(
        accessToken: json['access_token'] as String,
        userId: json['user_id'] as String,
        fullName: json['full_name'] as String,
        email: json['email'] as String,
      );

  final String accessToken;
  final String userId;
  final String fullName;
  final String email;

  AuthUser toEntity() => AuthUser(id: userId, fullName: fullName, email: email);
}
