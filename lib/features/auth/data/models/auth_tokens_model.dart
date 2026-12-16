import '../../domain/entities/auth_tokens.dart';

class AuthTokensModel extends AuthTokens {
  const AuthTokensModel(
      {required super.accessToken,
      required super.refreshToken,
      super.accessTokenExpiresAt,
      super.refreshTokenExpiresAt});
  factory AuthTokensModel.fromJson(Map<String, dynamic> json) =>
      AuthTokensModel(
        accessToken: (json['accessToken'] ?? '').toString(),
        refreshToken: (json['refreshToken'] ?? '').toString(),
        accessTokenExpiresAt:
            DateTime.tryParse((json['accessTokenExpiresAt'] ?? '').toString()),
        refreshTokenExpiresAt:
            DateTime.tryParse((json['refreshTokenExpiresAt'] ?? '').toString()),
      );
}
