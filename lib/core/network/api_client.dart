import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../errors/auth_exception.dart';
import 'auth_flow_diagnostics.dart';
import '../storage/secure_storage_service.dart';
import '../../features/auth/domain/entities/auth_tokens.dart';
import '../../features/auth/data/models/auth_tokens_model.dart';

class ApiClient {
  final Dio dio;
  final SecureStorageService storage;
  Future<String?>? _refreshing;
  void Function()? onSessionExpired;

  ApiClient(this.storage, {HttpClientAdapter? adapter})
      : dio = Dio(BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 20),
          headers: const {
            'Content-Type': 'application/json',
            'Accept': 'application/json'
          },
        )) {
    if (adapter != null) {
      dio.httpClientAdapter = adapter;
    }
    dio.interceptors.add(InterceptorsWrapper(
        onRequest: _onRequest, onResponse: _onResponse, onError: _onError));
  }

  Future<void> _onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    if (options.extra['skipAuth'] != true) {
      final tokens = await storage.readTokens();
      if (tokens != null) {
        options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
      }
    } else {
      options.headers.remove('Authorization');
    }
    final isLogin = options.path == ApiConstants.login;
    final isMe = options.path == ApiConstants.me;
    final isRefresh = options.path == ApiConstants.refresh;
    if (isLogin || isMe || isRefresh) {
      AuthFlowDiagnostics.stage(
        isMe ? 9 : 4,
        isRefresh ? 'Token refresh request sent' : 'HTTP request sent',
        success: true,
        detail: 'method=${options.method} baseUrl=${options.baseUrl} '
            'endpoint=${options.path} contentType=${options.contentType} '
            'authHeaderAttached=${options.headers.containsKey('Authorization')} '
            'bodyFields=${options.data is Map ? (options.data as Map).keys.join(',') : 'not-a-map'}',
      );
    }
    handler.next(options);
  }

  void _onResponse(
      Response<dynamic> response, ResponseInterceptorHandler handler) {
    final request = response.requestOptions;
    if (request.path == ApiConstants.login ||
        request.path == ApiConstants.me ||
        request.path == ApiConstants.refresh) {
      AuthFlowDiagnostics.stage(
        5,
        request.path == ApiConstants.refresh
            ? 'Token refresh response received'
            : 'HTTP response received',
        success: response.statusCode != null && response.statusCode! < 400,
        detail: 'method=${request.method} endpoint=${request.path} '
            'status=${response.statusCode} '
            'body=${AuthFlowDiagnostics.responseSummary(response.data)}',
      );
    }
    handler.next(response);
  }

  Future<void> _onError(
      DioException error, ErrorInterceptorHandler handler) async {
    final request = error.requestOptions;
    if (request.path == ApiConstants.login ||
        request.path == ApiConstants.me ||
        request.path == ApiConstants.refresh) {
      AuthFlowDiagnostics.stage(
        5,
        request.path == ApiConstants.refresh
            ? 'Token refresh request failed'
            : 'HTTP request failed',
        success: false,
        detail: 'method=${request.method} endpoint=${request.path} '
            'status=${error.response?.statusCode ?? 'none'} '
            'dioType=${error.type.name} '
            'body=${AuthFlowDiagnostics.responseSummary(error.response?.data)}',
      );
    }
    if (error.response?.statusCode != 401 ||
        request.extra['skipAuth'] == true ||
        request.extra['retried'] == true ||
        request.path == ApiConstants.refresh) {
      if (request.path == ApiConstants.login &&
          error.response?.statusCode == 401) {
        AuthFlowDiagnostics.stage(5, 'Login 401 excluded from refresh',
            success: true, detail: 'public login request does not use tokens');
      }
      handler.next(error);
      return;
    }
    try {
      final token = await (_refreshing ??= _refreshAccessToken());
      _refreshing = null;
      final headers = Map<String, dynamic>.from(request.headers)
        ..['Authorization'] = 'Bearer $token';
      final response = await dio.fetch<dynamic>(request.copyWith(
          headers: headers, extra: {...request.extra, 'retried': true}));
      handler.resolve(response);
    } catch (_) {
      _refreshing = null;
      await storage.clear();
      onSessionExpired?.call();
      handler.next(error);
    }
  }

  Future<String> _refreshAccessToken() async {
    return (await refreshSession()).accessToken;
  }

  Future<AuthTokens> refreshSession() async {
    final tokens = await storage.readTokens();
    if (tokens == null ||
        (tokens.refreshTokenExpiresAt != null &&
            !tokens.refreshTokenExpiresAt!.isAfter(DateTime.now()))) {
      throw const AuthException(
          'Your session has expired. Please log in again.');
    }
    final response = await dio.post<dynamic>(ApiConstants.refresh,
        data: {'refreshToken': tokens.refreshToken},
        options: Options(extra: {'skipAuth': true}));
    final parsed = _unwrap(response.data);
    final updated =
        AuthTokensModel.fromJson(Map<String, dynamic>.from(parsed as Map));
    if (updated.accessToken.isEmpty || updated.refreshToken.isEmpty) {
      throw const AuthException('Session refresh failed.');
    }
    await storage.saveTokens(updated,
        remember: await storage.shouldRestoreSession());
    return updated;
  }

  dynamic unwrap(dynamic body) => _unwrap(body);
  dynamic _unwrap(dynamic body) {
    if (body is! Map) {
      AuthFlowDiagnostics.stage(6, 'API response wrapper parsed',
          success: false, detail: 'unexpected body type=${body.runtimeType}');
      throw const AuthException('The server returned an unexpected response.');
    }
    final response = Map<String, dynamic>.from(body);
    if (response['success'] != true) {
      final errors = response['errors'];
      final message = errors is List && errors.isNotEmpty
          ? errors.join('\n')
          : response['message'];
      AuthFlowDiagnostics.stage(6, 'API response wrapper parsed',
          success: false, detail: AuthFlowDiagnostics.responseSummary(body));
      throw AuthException(_safeMessage(message?.toString()));
    }
    AuthFlowDiagnostics.stage(6, 'API response wrapper parsed',
        success: true, detail: AuthFlowDiagnostics.responseSummary(body));
    return response['data'];
  }

  String _safeMessage(String? message) {
    if (message == null || message.isEmpty) {
      return 'The request could not be completed. Please try again.';
    }
    return message;
  }
}
