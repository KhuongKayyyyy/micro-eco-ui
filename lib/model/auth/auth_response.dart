/// Response of `auth/login` and `auth/register`.
class AuthResponse {
  const AuthResponse({
    required this.userId,
    required this.email,
    required this.fullName,
    required this.role,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.raw,
  });

  final String userId;
  final String email;
  final String fullName;
  final String role;
  final String accessToken;
  final String refreshToken;
  final int expiresIn;

  /// Original payload, passed to `AuthSession.saveAuth`.
  final Map<String, dynamic> raw;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      userId: json['userId']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      role: json['role']?.toString() ?? 'USER',
      accessToken: json['accessToken']?.toString() ?? '',
      refreshToken: json['refreshToken']?.toString() ?? '',
      expiresIn: (json['expiresIn'] as num?)?.toInt() ?? 0,
      raw: json,
    );
  }
}
