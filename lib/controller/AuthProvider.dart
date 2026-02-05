// AuthProvider.dart - versión simplificada
import 'package:flutter/foundation.dart';
import 'package:tahoe/controller/AuthController.dart';

class AuthProvider with ChangeNotifier {
  bool _isAuthenticated = false;
  bool _isLoading = true;

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    try {
      _isLoading = true;
      notifyListeners();

      final isLoggedIn = await AuthController.isUserLoggedIn();
      _isAuthenticated = isLoggedIn;

    } catch (e) {
      print('Error checking auth status: $e');
      _isAuthenticated = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(String username, String password) async {
    try {
      _isLoading = true;
      notifyListeners();

      final authController = AuthController();
      final result = await authController.loginSecure(username, password);

      _isAuthenticated = result == AuthResult.success;

    } catch (e) {
      print('Error en login provider: $e');
      _isAuthenticated = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await AuthController.logout();
    _isAuthenticated = false;
    notifyListeners();
  }
}