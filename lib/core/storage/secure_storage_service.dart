import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/auth/domain/entities/auth_tokens.dart';

abstract interface class SecureKeyValueStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> deleteAll();
}

class FlutterSecureStorageAdapter implements SecureKeyValueStorage {
  final FlutterSecureStorage storage;
  const FlutterSecureStorageAdapter(
      [this.storage = const FlutterSecureStorage()]);

  @override
  Future<String?> read(String key) => storage.read(key: key);
  @override
  Future<void> write(String key, String value) =>
      storage.write(key: key, value: value);
  @override
  Future<void> deleteAll() => storage.deleteAll();
}

class SecureStorageService {
  static const _access = 'access_token';
  static const _refresh = 'refresh_token';
  static const _accessExpiry = 'access_expires_at';
  static const _refreshExpiry = 'refresh_expires_at';
  static const _remember = 'remember_session';
  final SecureKeyValueStorage _storage;
  SecureStorageService([SecureKeyValueStorage? storage])
      : _storage = storage ?? const FlutterSecureStorageAdapter();

  Future<AuthTokens?> readTokens() async {
    final access = await _storage.read(_access);
    final refresh = await _storage.read(_refresh);
    if (access == null || refresh == null) return null;
    return AuthTokens(
      accessToken: access,
      refreshToken: refresh,
      accessTokenExpiresAt:
          DateTime.tryParse((await _storage.read(_accessExpiry)) ?? ''),
      refreshTokenExpiresAt:
          DateTime.tryParse((await _storage.read(_refreshExpiry)) ?? ''),
    );
  }

  Future<void> saveTokens(AuthTokens tokens, {required bool remember}) async {
    await _storage.write(_access, tokens.accessToken);
    await _storage.write(_refresh, tokens.refreshToken);
    if (tokens.accessTokenExpiresAt != null) {
      await _storage.write(
          _accessExpiry, tokens.accessTokenExpiresAt!.toIso8601String());
    }
    if (tokens.refreshTokenExpiresAt != null) {
      await _storage.write(
          _refreshExpiry, tokens.refreshTokenExpiresAt!.toIso8601String());
    }
    await _storage.write(_remember, remember ? 'true' : 'false');
  }

  Future<bool> shouldRestoreSession() async =>
      await _storage.read(_remember) == 'true';

  Future<void> clear() => _storage.deleteAll();
}
