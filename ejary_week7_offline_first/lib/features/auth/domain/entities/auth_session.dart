class AuthSession {
  final String accessToken;
  final String? refreshToken;
  final String email;

  const AuthSession({
    required this.accessToken,
    this.refreshToken,
    required this.email,
  });
}
