import 'package:flutter/material.dart';

import '../../core/auth/auth_service.dart';

class LoginController extends ChangeNotifier {
  bool loading = false;
  String? error;

  Future<bool> login(String user, String pass, String role) async {
    try {
      loading = true;
      error = null;
      notifyListeners();

      await AuthService.login(user, pass, role);

      loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      loading = false;
      error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
