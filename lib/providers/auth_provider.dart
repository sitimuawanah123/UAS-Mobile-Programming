import 'package:flutter/material.dart';
import '../data/database/db_helper.dart';
import '../utils/session_manager.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final ok = await DBHelper.instance.loginAdmin(username.trim(), password);
      if (ok) {
        await SessionManager.setLoggedIn(username.trim());
      }
      return ok;
    } catch (e) {
      debugPrint("Login error: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await SessionManager.logout();
    notifyListeners();
  }
}
