import 'email.dart';
import 'user.dart';

abstract class AuthRepository {
  Future<User?> restoreSession();

  /// Lanza [EmailAlreadyRegistered] si el correo ya existe.
  Future<User> register({
    required String name,
    required Email email,
    required String password,
  });

  /// Lanza [InvalidCredentials] si el correo o la contraseña no coinciden.
  Future<User> login({required Email email, required String password});

  Future<void> logout();
}
