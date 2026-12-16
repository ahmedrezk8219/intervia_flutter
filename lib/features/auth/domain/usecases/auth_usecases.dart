import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;
  const LoginUseCase(this.repository);
  Future<void> call(String email, String password, bool remember) =>
      repository.login(email: email, password: password, remember: remember);
}

class RegisterUseCase {
  final AuthRepository repository;
  const RegisterUseCase(this.repository);
  Future<void> call(String name, String email, String password) =>
      repository.register(fullName: name, email: email, password: password);
}

class GetCurrentUserUseCase {
  final AuthRepository repository;
  const GetCurrentUserUseCase(this.repository);
  Future<User> call() => repository.currentUser();
}

class LogoutUseCase {
  final AuthRepository repository;
  const LogoutUseCase(this.repository);
  Future<void> call() => repository.logout();
}

class RefreshTokenUseCase {
  final AuthRepository repository;
  const RefreshTokenUseCase(this.repository);
  Future<void> call() async {
    await repository.refresh();
  }
}

class CheckAuthStatusUseCase {
  final AuthRepository repository;
  const CheckAuthStatusUseCase(this.repository);
  Future<bool> call() => repository.restoreSession();
}
