import 'package:hive_flutter/hive_flutter.dart';
import '../models/user.dart';

class AuthStorage {
  static final Box _usersBox = Hive.box('usersBox');
  static final Box _sessionBox = Hive.box('sessionBox');

  static Future<bool> registerUser(AppUser user) async {
    final existingUser = _usersBox.get(user.email);
    if (existingUser != null) {
      return false;
    }

    await _usersBox.put(user.email, user.toJson());
    return true;
  }

  static bool loginUser(String email, String password) {
    final storedUser = _usersBox.get(email);

    if (storedUser == null) {
      return false;
    }

    final user = AppUser.fromJson(storedUser);
    return user.email == email && user.password == password;
  }

  static Future<void> saveSession({
    required String email,
    required bool rememberMe,
    String loginType = 'email',
  }) async {
    await _sessionBox.put('rememberMe', rememberMe);
    await _sessionBox.put('lastEmail', email);
    await _sessionBox.put('loginType', loginType);

    if (rememberMe) {
      await _sessionBox.put('isLoggedIn', true);
      await _sessionBox.put('email', email);
    } else {
      await _sessionBox.put('isLoggedIn', false);
      await _sessionBox.delete('email');
    }
  }

  static Future<void> saveGoogleSession({
    required String email,
  }) async {
    await _sessionBox.put('rememberMe', true);
    await _sessionBox.put('lastEmail', email);
    await _sessionBox.put('isLoggedIn', true);
    await _sessionBox.put('email', email);
    await _sessionBox.put('loginType', 'google');
  }

  static bool isLoggedIn() {
    final rememberMe = _sessionBox.get('rememberMe', defaultValue: false);
    final isLoggedIn = _sessionBox.get('isLoggedIn', defaultValue: false);

    return rememberMe && isLoggedIn;
  }

  static String? getLoggedInEmail() {
    return _sessionBox.get('email');
  }

  static String? getLastEmail() {
    return _sessionBox.get('lastEmail');
  }

  static bool getRememberMe() {
    return _sessionBox.get('rememberMe', defaultValue: false);
  }

  static String? getLoginType() {
    return _sessionBox.get('loginType');
  }

  static Future<void> logout() async {
    await _sessionBox.put('isLoggedIn', false);
    await _sessionBox.delete('email');
    await _sessionBox.put('rememberMe', false);
    await _sessionBox.delete('loginType');
  }
}