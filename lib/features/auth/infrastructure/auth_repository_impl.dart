import '../domain/auth_exceptions.dart';
import '../domain/auth_repository.dart';
import '../domain/email.dart';
import '../domain/user.dart';
import 'auth_local_data_source.dart';
import 'password_hasher.dart';

/// OJO: no hay servidor. Sirve para separar favoritos por usuario, no como
/// seguridad real.
class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource _local;
  final PasswordHasher _hasher;

  const AuthRepositoryImpl(this._local, [this._hasher = const PasswordHasher()]);

  @override
  Future<User?> restoreSession() async {
    final email = await _local.readSession();
    if (email == null || !Email.isValid(email)) return null;

    final users = await _local.readUsers();
    final account = users[email] as Map<String, dynamic>?;
    if (account == null) return null;

    return User(name: account['name'] as String, email: Email(email));
  }

  @override
  Future<User> register({
    required String name,
    required Email email,
    required String password,
  }) async {
    final users = await _local.readUsers();
    if (users.containsKey(email.value)) throw const EmailAlreadyRegistered();

    final salt = _hasher.newSalt();
    users[email.value] = {
      'name': name,
      'salt': salt,
      'hash': _hasher.hash(password, salt),
    };
    await _local.writeUsers(users);
    await _local.writeSession(email.value);
    return User(name: name, email: email);
  }

  @override
  Future<User> login({required Email email, required String password}) async {
    final users = await _local.readUsers();
    final account = users[email.value] as Map<String, dynamic>?;

    if (account == null ||
        _hasher.hash(password, account['salt'] as String) != account['hash']) {
      throw const InvalidCredentials();
    }

    await _local.writeSession(email.value);
    return User(name: account['name'] as String, email: email);
  }

  @override
  Future<void> logout() => _local.writeSession(null);
}
