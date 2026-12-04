class AuthToken {
  final String accessToken;
  final String tokenType;
  final String userId;
  final String fullName;
  final String email;

  const AuthToken({
    required this.accessToken,
    required this.tokenType,
    required this.userId,
    required this.fullName,
    required this.email,
  });

  factory AuthToken.fromJson(Map<String, dynamic> json) => AuthToken(
        accessToken: json['access_token'] as String,
        tokenType: json['token_type'] as String? ?? 'bearer',
        userId: json['user_id'] as String,
        fullName: json['full_name'] as String,
        email: json['email'] as String,
      );
}
