import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/api_constants.dart';
import '../core/constants/app_constants.dart';

class NetworkService {
  static NetworkService? _instance;
  late Dio _dio;
  String? _authToken;

  // Public getter for Dio instance
  Dio get dio => _dio;

  NetworkService._() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.apiBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'ngrok-skip-browser-warning': 'true',
      },
    ));

    // ✅ Load token from storage on init
    _loadTokenFromStorage();

    // Add interceptors
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // ✅ Reload token before each request (in case it was updated)
        await _loadTokenFromStorage();
        
        // Add auth token if available
        if (_authToken != null) {
          options.headers['Authorization'] = 'Bearer $_authToken';
        }
        print('REQUEST[${options.method}] => PATH: ${options.path}');
        print('🔑 Token: ${_authToken != null ? "✅ Present" : "❌ Missing"}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        print('RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}');
        return handler.next(response);
      },
      onError: (DioException error, handler) {
        print('ERROR[${error.response?.statusCode}] => PATH: ${error.requestOptions.path}');
        
        // Handle common errors
        if (error.response?.statusCode == 401) {
          // Token expired or invalid
          _handleUnauthorized();
        }
        
        return handler.next(error);
      },
    ));
  }

  static NetworkService get instance {
    _instance ??= NetworkService._();
    return _instance!;
  }

  // ✅ Load token from SharedPreferences (same as AuthService)
  Future<void> _loadTokenFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _authToken = prefs.getString(AppConstants.tokenKey); // 'jwt_token'
      if (_authToken != null) {
        print('✅ Token loaded from storage');
      }
    } catch (e) {
      print('⚠️ Failed to load token: $e');
    }
  }

  // Set auth token (called by AuthService after login)
  Future<void> setAuthToken(String token) async {
    _authToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.tokenKey, token);
    print('✅ Token saved to NetworkService');
  }

  // Get stored auth token
  Future<String?> getAuthToken() async {
    if (_authToken == null) {
      await _loadTokenFromStorage();
    }
    return _authToken;
  }

  // Get auth token synchronously (for JWT validation)
  String? getAuthTokenSync() {
    return _authToken;
  }

  // Clear auth token (called on logout)
  Future<void> clearAuthToken() async {
    _authToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    print('🗑️ Token cleared from NetworkService');
  }

  // Handle unauthorized access (token expired)
  void _handleUnauthorized() {
    print('⚠️ Token expired or invalid - clearing auth');
    clearAuthToken();
    // Emit event for UI to redirect to login
    // In a real app, you'd use a stream controller or callback
  }

  // Generic GET request
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Generic POST request
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Generic PUT request
  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Generic DELETE request
  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Error handling
  Exception _handleError(DioException error) {
    String message = 'An error occurred';
    
    if (error.response != null) {
      // Server responded with an error
      final statusCode = error.response!.statusCode;
      final data = error.response!.data;
      
      if (data is Map && data.containsKey('message')) {
        message = data['message'];
      } else {
        switch (statusCode) {
          case 400:
            message = 'Bad request';
            break;
          case 401:
            message = 'Unauthorized';
            break;
          case 403:
            message = 'Forbidden';
            break;
          case 404:
            message = 'Not found';
            break;
          case 500:
            message = 'Internal server error';
            break;
          default:
            message = 'Server error: $statusCode';
        }
      }
    } else if (error.type == DioExceptionType.connectionTimeout) {
      message = 'Connection timeout';
    } else if (error.type == DioExceptionType.receiveTimeout) {
      message = 'Receive timeout';
    } else if (error.type == DioExceptionType.connectionError) {
      message = 'No internet connection';
    }
    
    return Exception(message);
  }
}


