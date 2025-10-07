import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  String? _error;

  // Getters
  bool get isAuthenticated => _authService.isAuthenticated;
  User? get user => _authService.user;
  String? get token => _authService.token;
  bool get isLoading => _isLoading;
  String? get error => _error;

  AuthProvider() {
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    _setLoading(true);
    try {
      await _authService.initFromStorage();
    } catch (e) {
      _error = 'Failed to initialize authentication: $e';
    } finally {
      _setLoading(false);
    }
  }

  // Register new user
  Future<bool> register({
    required String name,
    required String username,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final result = await _authService.register(
        name: name,
        username: username,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

      if (result.isSuccess) {
        notifyListeners();
        return true;
      } else {
        _setError(result.message);
        return false;
      }
    } catch (e) {
      _setError('Registration failed: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Login with email
  Future<bool> loginWithEmail(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final result = await _authService.loginWithEmail(email, password);

      if (result.isSuccess) {
        notifyListeners();
        return true;
      } else {
        _setError(result.message);
        return false;
      }
    } catch (e) {
      _setError('Login failed: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Login with username
  Future<bool> loginWithUsername(String username, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final result = await _authService.loginWithUsername(username, password);

      if (result.isSuccess) {
        notifyListeners();
        return true;
      } else {
        _setError(result.message);
        return false;
      }
    } catch (e) {
      _setError('Login failed: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update profile
  Future<bool> updateProfile({
    String? name,
    String? username,
    String? email,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final result = await _authService.updateProfile(
        name: name,
        username: username,
        email: email,
      );

      if (result.isSuccess) {
        notifyListeners();
        return true;
      } else {
        _setError(result.message);
        return false;
      }
    } catch (e) {
      _setError('Profile update failed: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Change password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final result = await _authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        newPasswordConfirmation: newPasswordConfirmation,
      );

      if (result.isSuccess) {
        // User is logged out after password change
        notifyListeners();
        return true;
      } else {
        _setError(result.message);
        return false;
      }
    } catch (e) {
      _setError('Password change failed: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Logout
  Future<void> logout() async {
    _setLoading(true);
    _clearError();

    try {
      await _authService.logout();
    } catch (e) {
      _setError('Logout failed: $e');
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  // Logout from all devices
  Future<void> logoutAll() async {
    _setLoading(true);
    _clearError();

    try {
      await _authService.logoutAll();
    } catch (e) {
      _setError('Logout failed: $e');
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  // Refresh token
  Future<bool> refreshToken() async {
    _setLoading(true);
    _clearError();

    try {
      final result = await _authService.refreshToken();

      if (result.isSuccess) {
        notifyListeners();
        return true;
      } else {
        _setError(result.message);
        return false;
      }
    } catch (e) {
      _setError('Token refresh failed: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }
}
