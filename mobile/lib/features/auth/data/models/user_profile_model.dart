import '../../domain/entities/auth_user.dart';

/// DTO de la réponse /auth/me et /auth/profile.
class UserProfileModel {
  const UserProfileModel({required this.id, required this.fullName, required this.email});

  factory UserProfileModel.fromJson(Map<String, dynamic> json) => UserProfileModel(
        id: json['id'] as String,
        fullName: json['full_name'] as String,
        email: json['email'] as String,
      );

  final String id;
  final String fullName;
  final String email;

  AuthUser toEntity() => AuthUser(id: id, fullName: fullName, email: email);
}
