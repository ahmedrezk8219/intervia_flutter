import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/auth_flow_diagnostics.dart';
import '../models/auth_tokens_model.dart';
import '../models/user_model.dart';

class AuthRemoteDataSource {
  final ApiClient client;
  AuthRemoteDataSource(this.client);

  Future<void> register(String fullName, String email, String password) async {
    final response = await client.dio.post<dynamic>(ApiConstants.register,
        data: {'fullName': fullName, 'email': email, 'password': password},
        options: Options(extra: {'skipAuth': true}));
    client.unwrap(response.data);
  }

  Future<AuthTokensModel> login(String email, String password) async {
    final response = await client.dio.post<dynamic>(ApiConstants.login,
        data: {'email': email, 'password': password},
        options: Options(extra: {'skipAuth': true}));
    try {
      final tokens = AuthTokensModel.fromJson(
          Map<String, dynamic>.from(client.unwrap(response.data) as Map));
      AuthFlowDiagnostics.stage(7, 'Authentication tokens extracted',
          success:
              tokens.accessToken.isNotEmpty && tokens.refreshToken.isNotEmpty,
          detail: 'accessTokenPresent=${tokens.accessToken.isNotEmpty} '
              'refreshTokenPresent=${tokens.refreshToken.isNotEmpty} '
              'accessExpiryPresent=${tokens.accessTokenExpiresAt != null} '
              'refreshExpiryPresent=${tokens.refreshTokenExpiresAt != null}');
      return tokens;
    } catch (error) {
      AuthFlowDiagnostics.stage(7, 'Authentication tokens extracted',
          success: false, detail: 'errorType=${error.runtimeType}');
      rethrow;
    }
  }

  Future<UserModel> me() async {
    final response = await client.dio.get<dynamic>(ApiConstants.me);
    try {
      final user = UserModel.fromJson(
          Map<String, dynamic>.from(client.unwrap(response.data) as Map));
      AuthFlowDiagnostics.stage(10, 'Current-user response parsed',
          success: user.userId.isNotEmpty,
          detail: 'userIdPresent=${user.userId.isNotEmpty} '
              'fullNamePresent=${user.fullName.isNotEmpty} '
              'emailPresent=${user.email.isNotEmpty}');
      return user;
    } catch (error) {
      AuthFlowDiagnostics.stage(10, 'Current-user response parsed',
          success: false, detail: 'errorType=${error.runtimeType}');
      rethrow;
    }
  }

  Future<void> logout(String refreshToken) async {
    await client.dio.post<dynamic>(ApiConstants.logout,
        data: {'refreshToken': refreshToken});
  }
}
