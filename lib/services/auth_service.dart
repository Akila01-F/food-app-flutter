import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import '../models/user.dart';

class AuthService {
  static const String baseUrl = 'https://food-beverages-production.up.railway.app/api/v1';
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  String? _token;
  User? _user;

  // Getters
  String? get token => _token;
  User? get user => _user;
  bool get isAuthenticated => _token != null;

  // Headers with authentication
  Map<String, String> get headers => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  // Register new user
  Future<AuthResult> register({
    required String name,
    required String username,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: headers,
        body: json.encode({
          'name': name,
          'username': username,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 201 && data['status'] == 'success') {
        final authData = AuthData.fromJson(data['data']);
        _token = authData.token;
        _user = authData.user;
        await _saveTokenLocally(_token!);
        return AuthResult.success(data['message'], authData);
      } else {
        return AuthResult.error(data['message'], data['errors']);
      }
    } catch (e) {
      return AuthResult.error('Network error: $e');
    }
  }

  // Login with email
  Future<AuthResult> loginWithEmail(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: headers,
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        final authData = AuthData.fromJson(data['data']);
        _token = authData.token;
        _user = authData.user;
        await _saveTokenLocally(_token!);
        return AuthResult.success(data['message'], authData);
      } else {
        return AuthResult.error(data['message']);
      }
    } catch (e) {
      return AuthResult.error('Network error: $e');
    }
  }

  // Login with username
  Future<AuthResult> loginWithUsername(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login-username'),
        headers: headers,
        body: json.encode({
          'username': username,
          'password': password,
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        final authData = AuthData.fromJson(data['data']);
        _token = authData.token;
        _user = authData.user;
        await _saveTokenLocally(_token!);
        return AuthResult.success(data['message'], authData);
      } else {
        return AuthResult.error(data['message']);
      }
    } catch (e) {
      return AuthResult.error('Network error: $e');
    }
  }

  // Get user profile
  Future<AuthResult> getProfile() async {
    if (!isAuthenticated) return AuthResult.error('Not authenticated');

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/auth/profile'),
        headers: headers,
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        _user = User.fromJson(data['data']['user']);
        return AuthResult.success(data['message']);
      } else {
        return AuthResult.error(data['message']);
      }
    } catch (e) {
      return AuthResult.error('Network error: $e');
    }
  }

  // Update profile
  Future<AuthResult> updateProfile({
    String? name,
    String? username,
    String? email,
  }) async {
    if (!isAuthenticated) return AuthResult.error('Not authenticated');

    try {
      final Map<String, dynamic> body = {};
      if (name != null) body['name'] = name;
      if (username != null) body['username'] = username;
      if (email != null) body['email'] = email;

      final response = await http.put(
        Uri.parse('$baseUrl/auth/profile'),
        headers: headers,
        body: json.encode(body),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        _user = User.fromJson(data['data']['user']);
        return AuthResult.success(data['message']);
      } else {
        return AuthResult.error(data['message'], data['errors']);
      }
    } catch (e) {
      return AuthResult.error('Network error: $e');
    }
  }

  // Change password
  Future<AuthResult> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    if (!isAuthenticated) return AuthResult.error('Not authenticated');

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/change-password'),
        headers: headers,
        body: json.encode({
          'current_password': currentPassword,
          'password': newPassword,
          'password_confirmation': newPasswordConfirmation,
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        // Password changed successfully, user needs to login again
        await logout();
        return AuthResult.success(data['message']);
      } else {
        return AuthResult.error(data['message'], data['errors']);
      }
    } catch (e) {
      return AuthResult.error('Network error: $e');
    }
  }

  // Logout
  Future<AuthResult> logout() async {
    try {
      if (isAuthenticated) {
        await http.post(
          Uri.parse('$baseUrl/auth/logout'),
          headers: headers,
        );
      }
    } catch (e) {
      print('Logout API call failed: $e');
    } finally {
      // Clear local data regardless of API response
      _token = null;
      _user = null;
      await _clearTokenLocally();
    }

    return AuthResult.success('Logged out successfully');
  }

  // Logout from all devices
  Future<AuthResult> logoutAll() async {
    try {
      if (isAuthenticated) {
        await http.post(
          Uri.parse('$baseUrl/auth/logout-all'),
          headers: headers,
        );
      }
    } catch (e) {
      print('Logout all API call failed: $e');
    } finally {
      // Clear local data regardless of API response
      _token = null;
      _user = null;
      await _clearTokenLocally();
    }

    return AuthResult.success('Logged out from all devices');
  }

  // Refresh token
  Future<AuthResult> refreshToken() async {
    if (!isAuthenticated) return AuthResult.error('Not authenticated');

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/refresh-token'),
        headers: headers,
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        _token = data['data']['token'];
        await _saveTokenLocally(_token!);
        return AuthResult.success(data['message']);
      } else {
        return AuthResult.error(data['message']);
      }
    } catch (e) {
      return AuthResult.error('Network error: $e');
    }
  }

  // Initialize from stored token
  Future<void> initFromStorage() async {
    _token = await _getStoredToken();
    if (_token != null) {
      final result = await getProfile();
      if (!result.isSuccess) {
        // Token might be expired, clear it
        _token = null;
        await _clearTokenLocally();
      }
    }
  }

  // Private methods for token storage
  Future<void> _saveTokenLocally(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }

  Future<String?> _getStoredToken() async {
    return await _storage.read(key: 'auth_token');
  }

  Future<void> _clearTokenLocally() async {
    await _storage.delete(key: 'auth_token');
  }
}
