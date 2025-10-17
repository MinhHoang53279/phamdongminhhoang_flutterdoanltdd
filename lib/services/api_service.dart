import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/constants/app_constants.dart';
import '../models/user_model.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio _dio;
  String? _token;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> initialize() async {
    print('🌐 API Service initializing with baseUrl: ${AppConstants.baseUrl}');
    
    // Load token from storage
    await _loadToken();
    
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'ngrok-skip-browser-warning': 'true', // ✅ Bypass ngrok warning
      },
    ));

    // Add interceptors
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Always reload token before each request
        await _loadToken();
        if (_token != null) {
          options.headers['Authorization'] = 'Bearer $_token';
          print('🔑 Token added to request: ${_token?.substring(0, 20)}...');
        } else {
          print('⚠️ No token available for request');
        }
        handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          print('❌ 401 Unauthorized - Token expired or invalid');
          _clearToken();
        }
        handler.next(error);
      },
    ));
  }
  
  Future<void> _loadToken() async {
    _token = await _storage.read(key: 'auth_token');
    if (_token != null) {
      print('✅ Token loaded from secure storage');
    }
  }

  void setToken(String token) {
    _token = token;
  }

  Future<void> _clearToken() async {
    _token = null;
    await _storage.delete(key: 'auth_token');
  }

  // Authentication APIs
  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.authEndpoint}/register',
        data: {
          'username': username,
          'email': email,
          'password': password,
          'displayName': displayName,
        },
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> login({
    required String usernameOrEmail,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.authEndpoint}/login',
        data: {
          'usernameOrEmail': usernameOrEmail,
          'password': password,
        },
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<User> getProfile() async {
    try {
      final response = await _dio.get('${AppConstants.authEndpoint}/profile');
      return User.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Sudoku APIs
  Future<Map<String, dynamic>> createSudokuGame(int difficulty) async {
    try {
      final response = await _dio.post(
        '${AppConstants.gamesEndpoint}/sudoku/create',
        data: {'difficulty': difficulty},
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getSudokuGame(String gameId) async {
    try {
      final response = await _dio.get('${AppConstants.gamesEndpoint}/sudoku/$gameId');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> makeSudokuMove({
    required String gameId,
    required int row,
    required int col,
    required int value,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.gamesEndpoint}/sudoku/move',
        data: {
          'gameId': gameId,
          'row': row,
          'col': col,
          'value': value,
        },
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getSudokuHint(String gameId) async {
    try {
      final response = await _dio.post(
        '${AppConstants.gamesEndpoint}/sudoku/hint',
        data: {'gameId': gameId},
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // 2048 APIs
  Future<Map<String, dynamic>> create2048Game({
    required int difficulty,
    int gridSize = 4,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.gamesEndpoint}/2048/create',
        data: {
          'difficulty': difficulty,
          'gridSize': gridSize,
        },
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> make2048Move({
    required String gameId,
    required int direction,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.gamesEndpoint}/2048/move',
        data: {
          'gameId': gameId,
          'direction': direction,
        },
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> undo2048Move(String gameId) async {
    try {
      final response = await _dio.post(
        '${AppConstants.gamesEndpoint}/2048/undo',
        data: {'gameId': gameId},
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Rubik APIs
  Future<Map<String, dynamic>> createRubikGame(int difficulty) async {
    try {
      final response = await _dio.post(
        '${AppConstants.gamesEndpoint}/rubik/create',
        data: {'difficulty': difficulty},
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> makeRubikMove({
    required String gameId,
    required int moveType,
    required bool isClockwise,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.gamesEndpoint}/rubik/move',
        data: {
          'gameId': gameId,
          'moveType': moveType,
          'isClockwise': isClockwise,
        },
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Leaderboard APIs
  Future<List<Map<String, dynamic>>> getLeaderboard({
    required int gameType,
    required int difficulty,
    int limit = 10,
  }) async {
    try {
      final response = await _dio.get(
        '${AppConstants.gamesEndpoint}/leaderboard',
        queryParameters: {
          'gameType': gameType,
          'difficulty': difficulty,
          'limit': limit,
        },
      );
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Submit Score (Legacy - for leaderboard)
  Future<Map<String, dynamic>> submitScore({
    required int gameSessionId,
    required int completionTimeSeconds,
    required int errorCount,
    String? gameReplayJson,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.gamesEndpoint}/submit-score',
        data: {
          'gameSessionId': gameSessionId,
          'completionTimeSeconds': completionTimeSeconds,
          'errorCount': errorCount,
          'gameReplayJson': gameReplayJson,
        },
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ✅ NEW: Submit Game Result (Offline-first sync)
  Future<Map<String, dynamic>> submitGameResult({
    required String gameType,
    required bool isWin,
    required int score,
    required int timeSeconds,
    int moves = 0,
    int errors = 0,
    int hintsUsed = 0,
    String difficulty = 'medium',
    required DateTime timestamp,
  }) async {
    try {
      final response = await _dio.post(
        '/api/games/submit-result',
        data: {
          'gameType': gameType,
          'isWin': isWin,
          'score': score,
          'timeSeconds': timeSeconds,
          'moves': moves,
          'errors': errors,
          'hintsUsed': hintsUsed,
          'difficulty': difficulty,
          'timestamp': timestamp.toIso8601String(),
        },
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(dynamic error) {
    if (error is DioException) {
      if (error.response != null) {
        final data = error.response!.data;
        if (data is Map && data.containsKey('message')) {
          return data['message'];
        }
        return 'Server error: ${error.response!.statusCode}';
      }
      return 'Network error: ${error.message}';
    }
    return 'Unknown error occurred';
  }
}
