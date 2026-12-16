import 'package:dio/dio.dart';

import '../../../../core/errors/auth_exception.dart';
import '../../../../core/network/auth_flow_diagnostics.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/entities/auth_tokens.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;
  final SecureStorageService storage;
  final Future<AuthTokens> Function() refreshTokens;
  AuthRepositoryImpl(this.remote, this.storage, this.refreshTokens);

  @override
  Future<void> register(
      {required String fullName,
      required String email,
      required String password}) async {
    try {
      await remote.register(fullName, email, password);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<void> login(
      {required String email,
      required String password,
      required bool remember}) async {
    try {
      final tokens = await remote.login(email, password);
      if (tokens.accessToken.isEmpty || tokens.refreshToken.isEmpty) {
        AuthFlowDiagnostics.stage(7, 'Authentication tokens validated',
            success: false,
            detail: 'one or more required token fields are empty');
        throw const AuthException(
            'The server did not return valid session tokens.');
      }
      try {
        await storage.saveTokens(tokens, remember: remember);
        AuthFlowDiagnostics.stage(8, 'Tokens saved to secure storage',
            success: true, detail: 'token values omitted');
      } catch (error) {
        AuthFlowDiagnostics.stage(8, 'Tokens saved to secure storage',
            success: false, detail: 'errorType=${error.runtimeType}');
        rethrow;
      }
    } on DioException catch (error) {
      throw _mapError(error, loginRequest: true);
    }
  }

  @override
  Future<User> currentUser() async {
    try {
      return await remote.me();
    } on DioException catch (error) {
      throw _mapError(error, loginRequest: false);
    }
  }

  @override
  Future<void> logout() async {
    final tokens = await storage.readTokens();
    try {
      if (tokens != null) await remote.logout(tokens.refreshToken);
    } on DioException {
      /* Local credentials must be removed even if the API is unavailable. */
    } finally {
      await storage.clear();
    }
  }

  @override
  Future<bool> restoreSession() async => storage.shouldRestoreSession();

  @override
  Future<AuthTokens?> savedTokens() => storage.readTokens();

  @override
  Future<AuthTokens> refresh() => refreshTokens();

  AuthException _mapError(DioException error, {bool loginRequest = false}) {
    final status = error.response?.statusCode;
    final body = error.response?.data;
    AuthFlowDiagnostics.stage(
      6,
      'Error response wrapper parsed',
      success: body is Map,
      detail: body is Map
          ? AuthFlowDiagnostics.responseSummary(body)
          : 'no response wrapper; dioType=${error.type.name}',
    );
    if (status == 401) {
      return AuthException(loginRequest
          ? 'Email or password is incorrect.'
          : 'Your session could not be validated. Please log in again.');
    }
    if (status == 409) {
      return const AuthException('An account with this email already exists.');
    }
    if (status != null && status >= 500) {
      return const AuthException(
          'The service is unavailable right now. Please try again later.');
    }
    if (body is Map && body['message'] is String) {
      final errors = body['errors'];
      final message = errors is List && errors.isNotEmpty
          ? errors.join('\n')
          : body['message'] as String;
      return AuthException(message);
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return const AuthException(
          'Could not connect. Check your internet connection and try again.');
    }
    return const AuthException(
        'The request could not be completed. Please try again.');
  }
}
