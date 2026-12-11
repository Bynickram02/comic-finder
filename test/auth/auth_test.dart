import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mi_primera_app/features/auth/application/auth_use_cases.dart';
import 'package:mi_primera_app/features/auth/domain/auth_exceptions.dart';
import 'package:mi_primera_app/features/auth/domain/auth_repository.dart';
import 'package:mi_primera_app/features/auth/domain/email.dart';
import 'package:mi_primera_app/features/auth/domain/user.dart';
import 'package:mi_primera_app/features/auth/infrastructure/auth_local_data_source.dart';
import 'package:mi_primera_app/features/auth/infrastructure/auth_repository_impl.dart';
import 'package:mi_primera_app/features/auth/presentation/auth_controller.dart';

class _FakeAuthRepository implements AuthRepository {
  bool registerCalled = false;

  @override
  Future<User> register({
    required String name,
    required Email email,
    required String password,
  }) async {
    registerCalled = true;
    return User(name: name, email: email);
  }

  @override
  Future<User> login({required Email email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<void> logout() async {}

  @override
  Future<User?> restoreSession() async => null;
}

AuthController _buildController() {
  final repo = AuthRepositoryImpl(AuthLocalDataSource());
  return AuthController(
    restoreSession: RestoreSession(repo),
    registerUser: RegisterUser(repo),
    loginUser: LoginUser(repo),
    logoutUser: LogoutUser(repo),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Dominio', () {
    test('Email normaliza y valida', () {
      expect(Email('  Ana@Correo.COM ').value, 'ana@correo.com');
      expect(Email.isValid('sin-arroba'), isFalse);
      expect(() => Email('sin-arroba'), throwsA(isA<InvalidEmail>()));
    });
  });

  group('Casos de uso', () {
    test('RegisterUser rechaza datos inválidos sin llegar al repositorio', () async {
      final repo = _FakeAuthRepository();
      final register = RegisterUser(repo);

      expect(
        () => register(name: ' ', email: 'a@b.co', password: 'secreto1'),
        throwsA(isA<EmptyName>()),
      );
      expect(
        () => register(name: 'Ana', email: 'mal', password: 'secreto1'),
        throwsA(isA<InvalidEmail>()),
      );
      expect(
        () => register(name: 'Ana', email: 'a@b.co', password: '123'),
        throwsA(isA<WeakPassword>()),
      );
      expect(repo.registerCalled, isFalse);

      await register(name: 'Ana', email: 'a@b.co', password: 'secreto1');
      expect(repo.registerCalled, isTrue);
    });
  });

  group('Repositorio y controlador', () {
    test('registra, cierra sesión y vuelve a entrar', () async {
      final auth = _buildController();

      expect(await auth.register('Ana', 'Ana@Correo.com', 'secreto1'), isNull);
      expect(auth.isLoggedIn, isTrue);
      expect(auth.name, 'Ana');

      await auth.logout();
      expect(auth.isLoggedIn, isFalse);

      expect(await auth.login('ana@correo.com', 'mala'), 'Correo o contraseña incorrectos');
      expect(auth.isLoggedIn, isFalse);
      expect(await auth.login('ana@correo.com', 'secreto1'), isNull);
      expect(auth.isLoggedIn, isTrue);
    });

    test('no permite correos repetidos y recuerda la sesión', () async {
      final a = _buildController();
      await a.register('Ana', 'ana@correo.com', 'secreto1');
      expect(
        await a.register('Otra', 'ana@correo.com', 'x123456'),
        'Ya existe una cuenta con ese correo',
      );

      final b = _buildController();
      await b.restore();
      expect(b.user?.email.value, 'ana@correo.com');
    });

    test('la contraseña no se guarda en texto plano', () async {
      await _buildController().register('Ana', 'ana@correo.com', 'secreto1');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('usuarios'), isNot(contains('secreto1')));
    });
  });
}
