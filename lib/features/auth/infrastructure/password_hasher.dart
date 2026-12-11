import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Nunca guardamos la contraseña: solo su "huella" (hash) mezclada con un
/// texto aleatorio (salt) para que dos contraseñas iguales no den la misma huella.
class PasswordHasher {
  const PasswordHasher();

  String newSalt() {
    final random = Random.secure();
    return base64Url.encode(List<int>.generate(16, (_) => random.nextInt(256)));
  }

  String hash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();
}
