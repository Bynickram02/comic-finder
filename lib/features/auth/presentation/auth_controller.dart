import 'package:flutter/foundation.dart';

import '../application/auth_use_cases.dart';
import '../domain/auth_exceptions.dart';
import '../domain/user.dart';

class AuthController extends ChangeNotifier {
  final RestoreSession _restoreSession;
  final RegisterUser _registerUser;
  final LoginUser _loginUser;
  final LogoutUser _logoutUser;

  AuthController({
    required this._restoreSession,
    required this._registerUser,
    required this._loginUser,
    required this._logoutUser,
  });

  User? _user;

  User? get user => _user;
  bool get isLoggedIn => _user != null;
  String get name => _user?.name ?? '';

  Future<void> restore() async {
    _user = await _restoreSession();
    notifyListeners();
  }

  /// Devuelve un mensaje de error para mostrar, o null si salió bien.
  Future<String?> register(String name, String email, String password) async {
    try {
      _user = await _registerUser(name: name, email: email, password: password);
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      return e.message;
    }
  }

  /// Devuelve un mensaje de error para mostrar, o null si salió bien.
  Future<String?> login(String email, String password) async {
    try {
      _user = await _loginUser(email: email, password: password);
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      return e.message;
    }
  }

  Future<void> logout() async {
    await _logoutUser();
    _user = null;
    notifyListeners();
  }
}
