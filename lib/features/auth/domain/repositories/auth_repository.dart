import '../entities/auth_tokens.dart';
import '../entities/user.dart';

abstract interface class AuthRepository {
  Future<void> register(
      {required String fullName,
      required String email,
      required String password});
  Future<void> login(
      {required String email,
      required String password,
      required bool remember});
  Future<User> currentUser();
  Future<void> logout();
  Future<bool> restoreSession();
  Future<AuthTokens?> savedTokens();
  Future<AuthTokens> refresh();
}
