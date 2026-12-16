import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/auth_flow_diagnostics.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../../core/errors/auth_exception.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/auth_usecases.dart';

enum AuthStatus { loading, intro, unauthenticated, authenticated }

class AuthController extends ChangeNotifier {
  final SecureStorageService storage;
  final ApiClient _client;
  late final AuthRepositoryImpl _repository;
  late final LoginUseCase _login;
  late final RegisterUseCase _register;
  late final GetCurrentUserUseCase _currentUser;
  late final LogoutUseCase _logout;
  AuthStatus status = AuthStatus.loading;
  User? user;
  bool busy = false;

  AuthController(this.storage, {ApiClient? apiClient})
      : _client = apiClient ?? ApiClient(storage) {
    final remote = AuthRemoteDataSource(_client);
    _repository = AuthRepositoryImpl(remote, storage, _client.refreshSession);
    _login = LoginUseCase(_repository);
    _register = RegisterUseCase(_repository);
    _currentUser = GetCurrentUserUseCase(_repository);
    _logout = LogoutUseCase(_repository);
    _client.onSessionExpired = () {
      user = null;
      status = AuthStatus.unauthenticated;
      notifyListeners();
    };
  }

  Future<void> initialize() async {
    try {
      if (!await _repository.restoreSession()) {
        await storage.clear();
        status = AuthStatus.intro;
      } else {
        final tokens = await _repository.savedTokens();
        if (tokens == null ||
            (tokens.refreshTokenExpiresAt != null &&
                !tokens.refreshTokenExpiresAt!.isAfter(DateTime.now()))) {
          await storage.clear();
          status = AuthStatus.intro;
        } else {
          user =
              await _currentUser(); // A 401 transparently refreshes and retries once.
          status = AuthStatus.authenticated;
        }
      }
    } catch (_) {
      user = null;
      status = await _repository.savedTokens() == null
          ? AuthStatus.intro
          : AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<void> login(String email, String password, bool remember) async {
    if (busy) {
      throw const AuthException(
          'Please wait for the current request to finish.');
    }
    busy = true;
    notifyListeners();
    try {
      await storage.clear();
      try {
        AuthFlowDiagnostics.stage(3, 'Login use case invoked',
            success: true, detail: 'emailTrimmed=true passwordModified=false');
        await _login(email.trim(), password, remember);
        AuthFlowDiagnostics.stage(3, 'Login use case completed',
            success: true, detail: 'credentials accepted and tokens returned');
      } catch (_) {
        AuthFlowDiagnostics.stage(3, 'Login use case completed',
            success: false,
            detail: 'login request or token persistence failed');
        await storage.clear();
        rethrow;
      }
      try {
        user = await _currentUser();
        status = AuthStatus.authenticated;
        AuthFlowDiagnostics.stage(11, 'Authentication state updated',
            success: true, detail: 'status=authenticated');
      } catch (error) {
        user = null;
        status = AuthStatus.unauthenticated;
        final detail =
            error is AuthException ? error.message : 'Please try again.';
        AuthFlowDiagnostics.stage(11, 'Authentication state updated',
            success: false,
            detail: 'status=unauthenticated; profile unavailable');
        throw AuthException(
            'Sign-in was accepted, but your profile could not be loaded. $detail');
      }
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> register(String name, String email, String password) async {
    if (busy) {
      throw const AuthException(
          'Please wait for the current request to finish.');
    }
    busy = true;
    notifyListeners();
    try {
      await _register(name.trim(), email.trim(), password);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _logout();
    user = null;
    status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
