import '../core/constants/app_constants.dart';
import '../core/constants/api_constants.dart';
import 'network_service.dart';

class GameService {
  static GameService? _instance;
  final NetworkService _networkService = NetworkService.instance;
  bool _isOnlineMode = false;

  GameService._();

  static GameService get instance {
    _instance ??= GameService._();
    return _instance!;
  }

  // Check if we can connect to API
  Future<bool> checkConnection() async {
    try {
      final response = await _networkService.get('/api/health').timeout(
        const Duration(seconds: 3),
      );
      _isOnlineMode = response.statusCode == 200;
      return _isOnlineMode;
    } catch (e) {
      _isOnlineMode = false;
      return false;
    }
  }

  bool get isOnlineMode => _isOnlineMode;

  // SUDOKU SERVICE
  Future<Map<String, dynamic>> createSudokuGame({
    GameDifficulty difficulty = GameDifficulty.medium,
  }) async {
    try {
      print('🧩 Creating Sudoku game via API: ${AppConstants.baseUrl}/api/games/sudoku/create');
      final response = await _networkService.post(
        '${AppConstants.gamesEndpoint}/sudoku/create',
        data: {'difficulty': difficulty.value},
      );
      print('✅ Sudoku game created and saved to database');
      return response.data;
    } catch (e) {
      print('❌ Failed to create Sudoku game: $e');
      throw Exception('Failed to create game. Please check your connection.');
    }
  }


  // BATTLESHIP SERVICE
  Future<Map<String, dynamic>> createBattleshipGame() async {
    try {
      print('⚓ Creating Battleship game via API: ${AppConstants.baseUrl}/api/games/battleship/create');
      final response = await _networkService.post(
        '${AppConstants.gamesEndpoint}/battleship/create',
      );
      print('✅ Battleship game created and saved to database');
      return response.data;
    } catch (e) {
      print('❌ Failed to create Battleship game: $e');
      throw Exception('Failed to create game. Please check your connection.');
    }
  }

  // RUBIK CUBE SERVICE
  Future<Map<String, dynamic>> createRubikGame() async {
    try {
      print('🎲 Creating Rubik Cube game via API: ${AppConstants.baseUrl}/api/games/rubik/create');
      final response = await _networkService.post(
        '${AppConstants.gamesEndpoint}/rubik/create',
      );
      print('✅ Rubik Cube game created and saved to database');
      return response.data;
    } catch (e) {
      print('❌ Failed to create Rubik Cube game: $e');
      throw Exception('Failed to create game. Please check your connection.');
    }
  }

  // 2048 GAME SERVICE
  Future<Map<String, dynamic>> create2048Game() async {
    try {
      print('🎯 Creating 2048 game via API: ${AppConstants.baseUrl}/api/games/2048/create');
      final response = await _networkService.post(
        '${AppConstants.gamesEndpoint}/2048/create',
      );
      print('✅ 2048 game created and saved to database');
      return response.data;
    } catch (e) {
      print('❌ Failed to create 2048 game: $e');
      throw Exception('Failed to create game. Please check your connection.');
    }
  }

  // SUBMIT SCORE TO DATABASE
  Future<bool> submitScore({
    required String gameType,
    required int score,
    required String gameId,
  }) async {
    try {
      print('🏆 Submitting score to database: $gameType - $score');
      await _networkService.post(
        '${AppConstants.gamesEndpoint}/score/submit',
        data: {
          'gameType': gameType,
          'score': score,
          'gameId': gameId,
        },
      );
      print('✅ Score saved to database successfully');
      return true;
    } catch (e) {
      print('❌ Failed to submit score: $e');
      throw Exception('Failed to save score. Please check your connection.');
    }
  }

  // GET LEADERBOARD
  Future<List<Map<String, dynamic>>> getLeaderboard(String gameType) async {
    try {
      print('📊 Fetching leaderboard from API: ${AppConstants.baseUrl}/api/leaderboard');
      final response = await _networkService.get(
        '${AppConstants.gamesEndpoint}/leaderboard?gameType=$gameType',
      );
      print('✅ Leaderboard loaded from database');
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      print('❌ Failed to get leaderboard: $e');
      throw Exception('Failed to load leaderboard. Please check your connection.');
    }
  }
}
