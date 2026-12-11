import '../domain/auth_exceptions.dart';
import '../domain/auth_repository.dart';
import '../domain/email.dart';
import '../domain/password_policy.dart';
import '../domain/user.dart';

class RestoreSession {
  final AuthRepository _repository;

  const RestoreSession(this._repository);

  Future<User?> call() => _repository.restoreSession();
}

class RegisterUser {
  final AuthRepository _repository;

  const RegisterUser(this._repository);

  Future<User> call({
    required String name,
    required String email,
    required String password,
  }) {
    if (name.trim().isEmpty) throw const EmptyName();
    final validEmail = Email(email);
    if (!PasswordPolicy.isValid(password)) throw const WeakPassword();

    return _repository.register(
      name: name.trim(),
      email: validEmail,
      password: password,
    );
  }
}

class LoginUser {
  final AuthRepository _repository;

  const LoginUser(this._repository);

  Future<User> call({required String email, required String password}) =>
      _repository.login(email: Email(email), password: password);
}

class LogoutUser {
  final AuthRepository _repository;

  const LogoutUser(this._repository);

  Future<void> call() => _repository.logout();
}
