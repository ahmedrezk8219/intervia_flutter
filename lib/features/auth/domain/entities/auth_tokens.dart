class AuthTokens {
  final String accessToken;
  final String refreshToken;
  final DateTime? accessTokenExpiresAt;
  final DateTime? refreshTokenExpiresAt;
  const AuthTokens(
      {required this.accessToken,
      required this.refreshToken,
      this.accessTokenExpiresAt,
      this.refreshTokenExpiresAt});
}
