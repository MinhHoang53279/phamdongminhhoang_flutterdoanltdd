import 'package:flutter/material.dart';
import 'dart:convert';
import '../models/user_model.dart';
import '../services/network_service.dart';
import '../core/constants/api_constants.dart';

class AuthProvider extends ChangeNotifier {
  final NetworkService _networkService = NetworkService.instance;
  
  User? _currentUser;
  bool _isLoading = false;
  String? _error;
  bool _isAuthenticated = false;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated {
    if (!_isAuthenticated) return false;
    
    // Check token expiration (but don't auto-logout to avoid infinite loop)
    if (_isTokenExpired()) {
      return false;
    }
    
    return _isAuthenticated;
  }

  // Check if we have a token (without expiration check)
  bool get hasToken => _networkService.getAuthToken() != null;

  // Initialize auth state
  Future<void> initAuth() async {
    final token = await _networkService.getAuthToken();
    if (token != null) {
      // Validate token before using it
      if (!_isTokenExpired()) {
        await fetchProfile();
      } else {
        // Token expired, clear it silently (no notifyListeners to avoid loop)
        await _clearAuthSilently();
      }
    }
  }

  // Login
  Future<bool> login(String usernameOrEmail, String password) async {
    try {
      _setLoading(true);
      _clearError();

      final response = await _networkService.post(
        ApiConstants.login,
        data: {
          'usernameOrEmail': usernameOrEmail,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        
        // Save token
        final token = data['token'];
        await _networkService.setAuthToken(token);
        
        // Parse user
        _currentUser = User.fromJson(data['user']);
        _isAuthenticated = true;
        
        notifyListeners();
        return true;
      }
      
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Register
  Future<bool> register({
    required String username,
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      final response = await _networkService.post(
        ApiConstants.register,
        data: {
          'username': username,
          'email': email,
          'password': password,
          if (displayName != null) 'displayName': displayName,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        
        // Save token
        final token = data['token'];
        await _networkService.setAuthToken(token);
        
        // Parse user
        _currentUser = User.fromJson(data['user']);
        _isAuthenticated = true;
        
        notifyListeners();
        return true;
      }
      
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Validate token by making a test API call
  Future<bool> validateToken() async {
    try {
      final response = await _networkService.get(ApiConstants.profile);
      return response.statusCode == 200;
    } catch (e) {
      // Token invalid - clear auth state
      await logout();
      return false;
    }
  }

  // Fetch profile
  Future<void> fetchProfile() async {
    try {
      _setLoading(true);
      _clearError();

      final response = await _networkService.get(ApiConstants.profile);

      if (response.statusCode == 200) {
        _currentUser = User.fromJson(response.data);
        _isAuthenticated = true;
        notifyListeners();
      }
    } catch (e) {
      _setError(e.toString());
      _isAuthenticated = false;
      // If 401, token is expired/invalid
      if (e.toString().contains('401')) {
        await logout();
      }
    } finally {
      _setLoading(false);
    }
  }

  // Update profile
  Future<bool> updateProfile({
    String? displayName,
    String? email,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      final response = await _networkService.put(
        ApiConstants.profile,
        data: {
          if (displayName != null) 'displayName': displayName,
          if (email != null) 'email': email,
        },
      );

      if (response.statusCode == 200) {
        await fetchProfile();
        return true;
      }
      
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Change password
  Future<bool> changePassword(String currentPassword, String newPassword) async {
    try {
      _setLoading(true);
      _clearError();

      final response = await _networkService.post(
        ApiConstants.changePassword,
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Logout
  Future<void> logout() async {
    await _networkService.clearAuthToken();
    _currentUser = null;
    _isAuthenticated = false;
    notifyListeners();
  }

  // Clear auth silently (no notifyListeners to prevent infinite loops)
  Future<void> _clearAuthSilently() async {
    await _networkService.clearAuthToken();
    _currentUser = null;
    _isAuthenticated = false;
    // No notifyListeners() here to prevent redirect loops
  }

  // Helper methods
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  // Check if JWT token is expired
  bool _isTokenExpired() {
    try {
      final token = _networkService.getAuthTokenSync();
      if (token == null) return true;
      
      // Decode JWT and check exp
      final parts = token.split('.');
      if (parts.length != 3) return true;
      
      final payload = json.decode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1])))
      );
      
      final exp = payload['exp'] as int?;
      if (exp == null) return true;
      
      final expiryDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      return DateTime.now().isAfter(expiryDate);
    } catch (e) {
      return true;
    }
  }
}
