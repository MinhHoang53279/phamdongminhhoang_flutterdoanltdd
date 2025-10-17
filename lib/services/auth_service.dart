import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../models/user_model.dart';
import 'api_service.dart';
import 'network_service.dart';

class AuthResult {
  final bool isSuccess;
  final String? error;

  AuthResult.success() : isSuccess = true, error = null;
  AuthResult.error(this.error) : isSuccess = false;
}

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final ApiService _apiService = ApiService();
  User? _currentUser;
  String? _token;

  User? get currentUser => _currentUser;
  String? get token => _token;
  bool get isAuthenticated => _token != null && _currentUser != null;

  Future<void> initialize() async {
    await _loadStoredAuth();
  }

  Future<void> _loadStoredAuth() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(AppConstants.tokenKey);
    
    if (_token != null) {
      // ✅ Set token in BOTH services on app start
      _apiService.setToken(_token!);
      await NetworkService.instance.setAuthToken(_token!);
      
      final userJson = prefs.getString(AppConstants.userKey);
      if (userJson != null) {
        try {
          _currentUser = User.fromJson(json.decode(userJson));
          print('✅ User loaded from storage: ${_currentUser!.username}');
        } catch (e) {
          print('⚠️ Invalid user data, clearing...');
          // Invalid user data, clear everything
        }
      }
    }
  }

  Future<AuthResult> register({
    required String username,
    required String email,
    String? displayName,
    required String password,
  }) async {
    try {
      print('📝 Registering user via API: ${AppConstants.baseUrl}/api/auth/register');
      final response = await _apiService.register(
        username: username,
        email: email,
        displayName: displayName,
        password: password,
      );

      if (response['success'] == true) {
        final userData = response['data'];
        _currentUser = User.fromJson(userData['user']);
        _token = userData['token'];
        
        await _saveUserData();
        notifyListeners();
        print('✅ Registration successful - User saved to database');
        return AuthResult.success();
      }
      return AuthResult.error('Registration failed: ${response['message'] ?? 'Unknown error'}');
    } catch (e) {
      print('❌ Registration failed: $e');
      return AuthResult.error('Failed to connect to server. Please check your connection and try again.');
    }
  }

  Future<AuthResult> login({
    required String usernameOrEmail,
    required String password,
  }) async {
    try {
      print('🔐 Logging in via API: ${AppConstants.baseUrl}/api/auth/login');
      final response = await _apiService.login(
        usernameOrEmail: usernameOrEmail,
        password: password,
      );

      await _handleAuthResponse(response);
      print('✅ Login successful - User data loaded from database');
      return AuthResult.success();
    } catch (e) {
      print('❌ Login failed: $e');
      return AuthResult.error('Invalid credentials or server error. Please try again.');
    }
  }

  Future<void> _handleAuthResponse(Map<String, dynamic> response) async {
    _token = response['token'];
    _currentUser = User.fromJson(response['user']);

    // Store in SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.tokenKey, _token!);
    await prefs.setString(AppConstants.userKey, json.encode(_currentUser!.toJson()));

    // ✅ Set token in BOTH API service and Network service
    _apiService.setToken(_token!);
    await NetworkService.instance.setAuthToken(_token!);
    
    print('🔑 Token set in both ApiService and NetworkService');
  }

  Future<void> logout() async {
    await _clearAuth();
  }

  Future<void> _saveUserData() async {
    final prefs = await SharedPreferences.getInstance();
    if (_token != null) {
      await prefs.setString(AppConstants.tokenKey, _token!);
    }
    if (_currentUser != null) {
      await prefs.setString(AppConstants.userKey, json.encode(_currentUser!.toJson()));
    }
    if (_token != null) {
      // ✅ Set token in BOTH services
      _apiService.setToken(_token!);
      await NetworkService.instance.setAuthToken(_token!);
    }
  }

  Future<void> _clearAuth() async {
    _token = null;
    _currentUser = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.userKey);
    
    // ✅ Clear token from NetworkService too
    await NetworkService.instance.clearAuthToken();
    
    print('🗑️ Token cleared from all services');
  }

  Future<AuthResult> refreshProfile() async {
    if (!isAuthenticated) {
      return AuthResult.error('Not authenticated');
    }

    try {
      _currentUser = await _apiService.getProfile();
      
      // Update stored user data
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.userKey, json.encode(_currentUser!.toJson()));
      
      return AuthResult.success();
    } catch (e) {
      return AuthResult.error(e.toString());
    }
  }

  bool isTokenExpired() {
    if (_token == null) return true;
    
    try {
      final parts = _token!.split('.');
      if (parts.length != 3) return true;
      
      final payload = json.decode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1])))
      );
      
      final exp = payload['exp'];
      if (exp == null) return true;
      
      final expiryDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      return DateTime.now().isAfter(expiryDate);
    } catch (e) {
      return true;
    }
  }
}
