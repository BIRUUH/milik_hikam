class AuthSession {
  const AuthSession({
    required this.token,
    this.expiresAt,
    this.userName,
    this.email,
  });

  final String token;
  final String? expiresAt;
  final String? userName;
  final String? email;

  bool get hasValidToken => token.trim().isNotEmpty;
}
