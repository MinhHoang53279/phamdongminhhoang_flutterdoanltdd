import 'package:flutter/foundation.dart';
import 'network_service.dart';
import '../core/constants/api_constants.dart';

/// 🎮 Game Progress Service - Handle game save/load/resume across all games
class GameProgressService {
  static final GameProgressService _instance = GameProgressService._internal();
  factory GameProgressService() => _instance;
  GameProgressService._internal();
  
  final NetworkService _networkService = NetworkService.instance;
  
  // ✅ Get all active games for current user
  /// Backend API: GET /api/games/progress
  /// Returns: List of active games with their IDs and types
  Future<List<Map<String, dynamic>>> getActiveGames() async {
    try {
      final response = await _networkService.get(ApiConstants.gameProgress);
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        } else if (data is Map && data.containsKey('games')) {
          return List<Map<String, dynamic>>.from(data['games']);
        }
      }
      
      return [];
    } catch (e) {
      debugPrint('❌ Failed to get active games: $e');
      return [];
    }
  }
  
  // ✅ Get active game by type
  /// Returns the most recent active game of a specific type
  Future<Map<String, dynamic>?> getActiveGameByType(GameType gameType) async {
    try {
      final activeGames = await getActiveGames();
      
      // Find the game of the requested type
      final game = activeGames.where((g) {
        final type = g['gameType'] ?? g['type'];
        if (type is int) {
          return type == gameType.value;
        } else if (type is String) {
          return type.toLowerCase() == gameType.name.toLowerCase();
        }
        return false;
      }).firstOrNull;
      
      return game;
    } catch (e) {
      debugPrint('❌ Failed to get active game by type: $e');
      return null;
    }
  }
  
  // ✅ Load game progress by ID
  /// Backend API: GET /api/games/{gameId}/progress
  Future<Map<String, dynamic>?> loadGameProgress(int gameId) async {
    try {
      final response = await _networkService.get(ApiConstants.gameProgressById(gameId));
      
      if (response.statusCode == 200) {
        debugPrint('✅ Game progress loaded for game $gameId');
        return response.data is Map ? Map<String, dynamic>.from(response.data) : null;
      }
      
      return null;
    } catch (e) {
      debugPrint('❌ Failed to load game progress: $e');
      return null;
    }
  }
  
  // ✅ Save game state
  /// Backend API: PUT /api/games/{gameId}/save
  Future<bool> saveGameState(int gameId, Map<String, dynamic> gameState) async {
    try {
      final response = await _networkService.put(
        ApiConstants.gameSave(gameId),
        data: gameState,
      );
      
      if (response.statusCode == 200) {
        debugPrint('✅ Game state saved for game $gameId');
        return true;
      }
      
      return false;
    } catch (e) {
      debugPrint('❌ Failed to save game state: $e');
      return false;
    }
  }
  
  // ✅ Resume game
  /// Backend API: POST /api/games/{gameId}/resume
  Future<Map<String, dynamic>?> resumeGame(int gameId) async {
    try {
      final response = await _networkService.post(ApiConstants.gameResume(gameId));
      
      if (response.statusCode == 200) {
        debugPrint('✅ Game resumed: $gameId');
        return response.data is Map ? Map<String, dynamic>.from(response.data) : null;
      }
      
      return null;
    } catch (e) {
      debugPrint('❌ Failed to resume game: $e');
      return null;
    }
  }
  
  // ✅ Quit/abandon game
  /// Backend API: POST /api/games/{gameId}/quit
  Future<bool> quitGame(int gameId, {Map<String, dynamic>? finalState}) async {
    try {
      final response = await _networkService.post(
        ApiConstants.gameQuit(gameId),
        data: finalState,
      );
      
      if (response.statusCode == 200) {
        debugPrint('✅ Game quit: $gameId');
        return true;
      }
      
      return false;
    } catch (e) {
      debugPrint('❌ Failed to quit game: $e');
      return false;
    }
  }
  
  // ✅ Create new game (generic)
  /// Creates a new game record in the backend
  /// Returns the gameId
  Future<int?> createNewGame(GameType gameType, Map<String, dynamic> config) async {
    try {
      String endpoint;
      switch (gameType) {
        case GameType.game2048:
          endpoint = ApiConstants.game2048Create;
          break;
        case GameType.sudoku:
          endpoint = ApiConstants.sudokuCreate;
          break;
        case GameType.rubik:
          endpoint = ApiConstants.rubikCreate;
          break;
        case GameType.battleship:
          endpoint = ApiConstants.battleshipStart;
          break;
      }
      
      final response = await _networkService.post(endpoint, data: config);
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        final gameId = data['gameId'] ?? data['id'] ?? data['game']?['id'];
        debugPrint('✅ New game created: $gameId (type: ${gameType.displayName})');
        return gameId as int?;
      }
      
      return null;
    } catch (e) {
      debugPrint('❌ Failed to create new game: $e');
      return null;
    }
  }
}


