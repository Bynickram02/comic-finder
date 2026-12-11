sealed class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

class EmptyName extends AuthException {
  const EmptyName() : super('Escribe tu nombre');
}

class InvalidEmail extends AuthException {
  const InvalidEmail() : super('Escribe un correo válido');
}

class WeakPassword extends AuthException {
  const WeakPassword() : super('Usa al menos 6 caracteres');
}

class EmailAlreadyRegistered extends AuthException {
  const EmailAlreadyRegistered() : super('Ya existe una cuenta con ese correo');
}

class InvalidCredentials extends AuthException {
  const InvalidCredentials() : super('Correo o contraseña incorrectos');
}
