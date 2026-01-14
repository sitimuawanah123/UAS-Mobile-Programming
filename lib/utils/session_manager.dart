import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const _kLoggedIn = 'is_logged_in';
  static const _kUsername = 'username';

  static Future<void> setLoggedIn(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kLoggedIn, true);
    await prefs.setString(_kUsername, username);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kLoggedIn) ?? false;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kLoggedIn);
    await prefs.remove(_kUsername);
  }
}
