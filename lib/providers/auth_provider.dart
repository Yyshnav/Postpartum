import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  // Auto-login on app start
  Future<void> tryAutoLogin() async {
    _isLoading = true;
    notifyListeners();

    final result = await _authService.getProfile();

    if (result['success'] == true) {
      _user = result['user'];
      _errorMessage = null;
    } else {
      _user = null;
      _errorMessage = null; // Don't show error for auto-login failure
    }

    _isLoading = false;
    notifyListeners();
  }

  // Signup
  Future<bool> signup({
    required String name,
    required String email,
    required String password,
    required String role,
    String? groupCode,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.signup(
      name: name,
      email: email,
      password: password,
      role: role,
      groupCode: groupCode,
    );
    debugPrint('🏁 [AuthProvider] Signup result: $result');

    _isLoading = false;

    if (result['success'] == true) {
      _user = result['user'];
      _errorMessage = null;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  // Login
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.login(
      email: email,
      password: password,
    );

    _isLoading = false;

    if (result['success'] == true) {
      _user = result['user'];
      _errorMessage = null;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _errorMessage = null;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
