import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:intervia/core/storage/secure_storage_service.dart';
import 'package:intervia/core/errors/auth_exception.dart';
import 'package:intervia/core/network/api_client.dart';
import 'package:intervia/core/network/auth_flow_diagnostics.dart';
import 'package:intervia/features/auth/data/models/auth_tokens_model.dart';
import 'package:intervia/features/auth/data/models/user_model.dart';
import 'package:intervia/features/auth/presentation/controllers/auth_controller.dart';
import 'package:intervia/features/auth/presentation/screens/auth_screens.dart';
import 'package:intervia/main.dart';
import 'package:intervia/features/auth/domain/entities/auth_tokens.dart';
import 'package:intervia/core/constants/api_constants.dart';

class _MemorySecureStorage implements SecureKeyValueStorage {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> deleteAll() async {
    values.clear();
  }
}

class _RefreshAdapter implements HttpClientAdapter {
  int refreshCalls = 0;
  int unauthorizedProfileCalls = 0;
  final _twoProfileFailures = Completer<void>();

  ResponseBody _json(Map<String, dynamic> body, int status) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: const {
          'content-type': ['application/json']
        },
      );

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    if (options.path == ApiConstants.refresh) {
      refreshCalls++;
      await _twoProfileFailures.future;
      return _json({
        'success': true,
        'message': 'Success',
        'errors': null,
        'data': {
          'accessToken': 'new-access',
          'refreshToken': 'new-refresh',
          'accessTokenExpiresAt':
              DateTime.now().add(const Duration(minutes: 30)).toIso8601String(),
          'refreshTokenExpiresAt':
              DateTime.now().add(const Duration(days: 7)).toIso8601String(),
        }
      }, 200);
    }
    if (options.path == ApiConstants.me) {
      if (options.headers['Authorization'] == 'Bearer old-access') {
        unauthorizedProfileCalls++;
        if (unauthorizedProfileCalls == 2) _twoProfileFailures.complete();
        return _json({
          'success': false,
          'message': 'Unauthorized',
          'data': null,
          'errors': null
        }, 401);
      }
      return _json({
        'success': true,
        'message': 'Success',
        'errors': null,
        'data': {
          'userId': 'u-1',
          'fullName': 'Test User',
          'email': 'test@example.com',
        }
      }, 200);
    }
    throw StateError('Unexpected test request: ${options.path}');
  }

  @override
  void close({bool force = false}) {}
}

class _LoginAcceptedProfileFailureAdapter implements HttpClientAdapter {
  String? authorizationOnLogin;

  ResponseBody _json(Map<String, dynamic> body, int status) =>
      ResponseBody.fromString(jsonEncode(body), status, headers: const {
        'content-type': ['application/json'],
      });

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    if (options.path == ApiConstants.login) {
      authorizationOnLogin = options.headers['Authorization'] as String?;
      return _json({
        'success': true,
        'message': 'Success',
        'errors': null,
        'data': {
          'accessToken': 'accepted-access',
          'refreshToken': 'accepted-refresh',
          'accessTokenExpiresAt':
              DateTime.now().add(const Duration(minutes: 30)).toIso8601String(),
          'refreshTokenExpiresAt':
              DateTime.now().add(const Duration(days: 7)).toIso8601String(),
        },
      }, 200);
    }
    if (options.path == ApiConstants.me) {
      return _json({
        'success': false,
        'message': 'Service unavailable',
        'data': null,
        'errors': null,
      }, 500);
    }
    throw StateError('Unexpected test request: ${options.path}');
  }

  @override
  void close({bool force = false}) {}
}

class _LoginSuccessAdapter implements HttpClientAdapter {
  ResponseBody _json(Map<String, dynamic> body) => ResponseBody.fromString(
        jsonEncode(body),
        200,
        headers: const {
          'content-type': ['application/json']
        },
      );

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    if (options.path == ApiConstants.login) {
      return _json({
        'success': true,
        'message': 'Success',
        'errors': null,
        'data': {
          'accessToken': 'root-test-access',
          'refreshToken': 'root-test-refresh',
          'accessTokenExpiresAt':
              DateTime.now().add(const Duration(minutes: 30)).toIso8601String(),
          'refreshTokenExpiresAt':
              DateTime.now().add(const Duration(days: 7)).toIso8601String(),
        },
      });
    }
    if (options.path == ApiConstants.me) {
      return _json({
        'success': true,
        'message': 'Success',
        'errors': null,
        'data': {
          'userId': 'root-test-user',
          'fullName': 'Root Test User',
          'email': 'root@example.com',
        },
      });
    }
    throw StateError('Unexpected test request: ${options.path}');
  }

  @override
  void close({bool force = false}) {}
}

Widget _withAuth(Widget child) => ChangeNotifierProvider(
      create: (_) => AuthController(SecureStorageService()),
      child: MaterialApp(home: child),
    );

void main() {
  test('parses the contract token and user payloads', () {
    final tokens = AuthTokensModel.fromJson({
      'accessToken': 'access',
      'refreshToken': 'refresh',
      'accessTokenExpiresAt': '2026-12-15T17:30:00Z',
      'refreshTokenExpiresAt': '2026-12-22T17:00:00Z',
    });
    final user = UserModel.fromJson({
      'userId': 'u-1',
      'fullName': 'Alex Example',
      'email': 'alex@example.com'
    });
    expect(tokens.accessToken, 'access');
    expect(tokens.refreshTokenExpiresAt, isNotNull);
    expect(user.userId, 'u-1');
    expect(user.email, 'alex@example.com');
  });

  test('unwraps the API response contract and maps API failures', () {
    final client = ApiClient(SecureStorageService());
    expect(
        client.unwrap({
          'success': true,
          'message': 'Success',
          'data': {'value': 3},
          'errors': null,
        }),
        {'value': 3});
    expect(
      () => client.unwrap({
        'success': false,
        'message': 'Validation failed',
        'data': null,
        'errors': ['Email is invalid'],
      }),
      throwsA(isA<AuthException>()),
    );
  });

  test('diagnostic response summaries redact user and token values', () {
    final summary = AuthFlowDiagnostics.responseSummary({
      'success': false,
      'message': 'Login failed for person@example.com',
      'errors': ['refreshToken=very-sensitive-token-value'],
      'data': {'accessToken': 'never-log-this-token'},
    });
    expect(summary, contains('[redacted-email]'));
    expect(summary, contains('accessToken'));
    expect(summary, isNot(contains('person@example.com')));
    expect(summary, isNot(contains('very-sensitive-token-value')));
    expect(summary, isNot(contains('never-log-this-token')));
  });

  test('secure storage remembers only when selected and clears credentials',
      () async {
    final storage = SecureStorageService(_MemorySecureStorage());
    final tokens = AuthTokens(
      accessToken: 'a',
      refreshToken: 'r',
      accessTokenExpiresAt: DateTime.now().add(const Duration(minutes: 30)),
      refreshTokenExpiresAt: DateTime.now().add(const Duration(days: 7)),
    );
    await storage.saveTokens(tokens, remember: false);
    expect(await storage.shouldRestoreSession(), isFalse);
    expect((await storage.readTokens())?.refreshToken, 'r');
    await storage.saveTokens(tokens, remember: true);
    expect(await storage.shouldRestoreSession(), isTrue);
    await storage.clear();
    expect(await storage.readTokens(), isNull);
  });

  test('simultaneous 401 responses share one refresh request', () async {
    final storage = SecureStorageService(_MemorySecureStorage());
    await storage.saveTokens(
        AuthTokens(
          accessToken: 'old-access',
          refreshToken: 'old-refresh',
          accessTokenExpiresAt:
              DateTime.now().subtract(const Duration(minutes: 1)),
          refreshTokenExpiresAt: DateTime.now().add(const Duration(days: 1)),
        ),
        remember: true);
    final adapter = _RefreshAdapter();
    final client = ApiClient(storage, adapter: adapter);
    final results = await Future.wait([
      client.dio.get<dynamic>(ApiConstants.me),
      client.dio.get<dynamic>(ApiConstants.me),
    ]);
    expect(results, hasLength(2));
    expect(adapter.refreshCalls, 1);
    expect((await storage.readTokens())?.accessToken, 'new-access');
  });

  test('keeps accepted tokens when loading /me fails after login', () async {
    final storage = SecureStorageService(_MemorySecureStorage());
    final adapter = _LoginAcceptedProfileFailureAdapter();
    final client = ApiClient(storage, adapter: adapter);
    client.dio.options.headers['Authorization'] = 'Bearer stale-test-token';
    final controller = AuthController(storage, apiClient: client);

    await expectLater(
      controller.login('person@example.com', 'Password123', false),
      throwsA(isA<AuthException>()),
    );
    expect(adapter.authorizationOnLogin, isNull);
    expect((await storage.readTokens())?.accessToken, 'accepted-access');
    expect(controller.status, AuthStatus.unauthenticated);
    expect(controller.busy, isFalse);
    controller.dispose();
  });

  testWidgets('login form validates empty email and password', (tester) async {
    await tester.pumpWidget(_withAuth(const LoginScreen()));
    await tester.ensureVisible(find.text('Log in'));
    await tester.tap(find.text('Log in').last);
    await tester.pumpAndSettle();
    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('successful login changes the auth root to the Home shell',
      (tester) async {
    final storage = SecureStorageService(_MemorySecureStorage());
    final controller = AuthController(
      storage,
      apiClient: ApiClient(storage, adapter: _LoginSuccessAdapter()),
    )..status = AuthStatus.intro;
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: controller,
      child: const InterViaApp(),
    ));
    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pumpAndSettle();
    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'root@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'Password123');
    await tester.ensureVisible(find.text('Log in').last);
    await tester.tap(find.text('Log in').last);
    await tester.pumpAndSettle();
    expect(controller.status, AuthStatus.authenticated);
    expect(find.text('Good morning, Root Test User.'), findsOneWidget);
    expect(find.text('Log In'), findsNothing);
    controller.dispose();
  });

  testWidgets('registration form requires a full name and password',
      (tester) async {
    await tester.pumpWidget(_withAuth(const SignUpScreen()));
    await tester.ensureVisible(find.text('Sign up').last);
    await tester.tap(find.text('Sign up').last);
    await tester.pumpAndSettle();
    expect(find.text('Enter your full name.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('registration rejects passwords outside the contract policy',
      (tester) async {
    await tester.pumpWidget(_withAuth(const SignUpScreen()));
    await tester.enterText(find.byType(TextField).at(0), 'Alex Example');
    await tester.enterText(find.byType(TextField).at(1), 'alex@example.com');
    await tester.ensureVisible(find.byType(TextField).at(2));
    await tester.enterText(find.byType(TextField).at(2), 'short');
    await tester.enterText(find.byType(TextField).at(3), 'short');
    await tester.ensureVisible(find.text('Sign up').last);
    await tester.tap(find.text('Sign up').last);
    await tester.pumpAndSettle();
    expect(
        find.text('Use 8+ characters with uppercase, lowercase, and a number.'),
        findsOneWidget);
  });

  testWidgets('check inbox page fits a short screen without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(390, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: CheckInboxScreen()));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Password reset is coming soon. No email has been sent.'),
        findsOneWidget);
  });
}
