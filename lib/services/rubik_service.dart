import 'dart:async';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/rubik_models.dart';

class RubikService {
  static final RubikService _instance = RubikService._internal();
  factory RubikService() => _instance;
  RubikService._internal();

  static RubikService get instance => _instance;

  // Local storage keys
  static const String _gameStateKey = 'rubik_game_state';
  static const String _bestTimesKey = 'rubik_best_times';
  static const String _statsKey = 'rubik_stats';

  final Random _random = Random();

  // Create new game
  Future<RubikGameState> createNewGame(GameDifficulty difficulty) async {
    CubeState cubeState = CubeState();
    
    // Generate scramble based on difficulty
    List<Move> scramble = generateScramble(
      DifficultySettings.settings[difficulty]!.shuffleCount
    );
    
    // Apply scramble to cube
    for (Move move in scramble) {
      cubeState.executeMove(move);
    }

    RubikGameState gameState = RubikGameState(
      cubeState: cubeState,
      difficulty: difficulty,
      status: GameStatus.playing,
      moveHistory: [],
    );

    await saveGameState(gameState);
    return gameState;
  }

  // Generate scramble algorithm
  List<Move> generateScramble(int moveCount) {
    List<Move> scramble = [];
    Face? lastFace;
    Face? secondLastFace;

    for (int i = 0; i < moveCount; i++) {
      Face face;
      do {
        face = Face.values[_random.nextInt(6)];
      } while (face == lastFace || 
               (face == secondLastFace && _isOppositeFace(face, lastFace)));

      RotationType rotation = RotationType.values[_random.nextInt(3)];
      scramble.add(Move(face, rotation));

      secondLastFace = lastFace;
      lastFace = face;
    }

    return scramble;
  }

  bool _isOppositeFace(Face face1, Face? face2) {
    if (face2 == null) return false;
    Map<Face, Face> opposites = {
      Face.front: Face.back,
      Face.back: Face.front,
      Face.left: Face.right,
      Face.right: Face.left,
      Face.up: Face.down,
      Face.down: Face.up,
    };
    return opposites[face1] == face2;
  }

  // Execute move and update game state
  RubikGameState executeMove(RubikGameState gameState, Move move) {
    if (gameState.status != GameStatus.playing) return gameState;

    // Create new cube state
    CubeState newCubeState = CubeState.fromState(gameState.cubeState);
    newCubeState.executeMove(move);

    // Update move history
    List<Move> newMoveHistory = List.from(gameState.moveHistory);
    
    // Remove any moves after current index (for undo/redo)
    if (gameState.currentMoveIndex < newMoveHistory.length - 1) {
      newMoveHistory = newMoveHistory.sublist(0, gameState.currentMoveIndex + 1);
    }
    
    newMoveHistory.add(move);

    // Analyze solve progress
    SolveProgress progress = analyzeSolveProgress(newCubeState);

    // Check if solved
    GameStatus status = newCubeState.isSolved() 
        ? GameStatus.completed 
        : GameStatus.playing;

    RubikGameState newGameState = RubikGameState(
      cubeState: newCubeState,
      moveHistory: newMoveHistory,
      currentMoveIndex: newMoveHistory.length - 1,
      elapsedTime: gameState.elapsedTime,
      isPaused: gameState.isPaused,
      difficulty: gameState.difficulty,
      status: status,
      progress: progress,
      rotationX: gameState.rotationX,
      rotationY: gameState.rotationY,
      zoom: gameState.zoom,
    );

    // Save best time if solved
    if (status == GameStatus.completed) {
      _saveBestTime(gameState.difficulty, gameState.elapsedTime);
    }

    return newGameState;
  }

  // Undo move
  RubikGameState undoMove(RubikGameState gameState) {
    if (gameState.currentMoveIndex < 0) return gameState;

    // Get the move to undo
    Move moveToUndo = gameState.moveHistory[gameState.currentMoveIndex];
    
    // Create new cube state and apply inverse move
    CubeState newCubeState = CubeState.fromState(gameState.cubeState);
    newCubeState.executeMove(moveToUndo.inverse);

    // Update current move index
    int newCurrentIndex = gameState.currentMoveIndex - 1;

    // Analyze solve progress
    SolveProgress progress = analyzeSolveProgress(newCubeState);

    return RubikGameState(
      cubeState: newCubeState,
      moveHistory: gameState.moveHistory,
      currentMoveIndex: newCurrentIndex,
      elapsedTime: gameState.elapsedTime,
      isPaused: gameState.isPaused,
      difficulty: gameState.difficulty,
      status: GameStatus.playing,
      progress: progress,
      rotationX: gameState.rotationX,
      rotationY: gameState.rotationY,
      zoom: gameState.zoom,
    );
  }

  // Redo move
  RubikGameState redoMove(RubikGameState gameState) {
    if (gameState.currentMoveIndex >= gameState.moveHistory.length - 1) {
      return gameState;
    }

    // Get the move to redo
    Move moveToRedo = gameState.moveHistory[gameState.currentMoveIndex + 1];
    
    // Create new cube state and apply move
    CubeState newCubeState = CubeState.fromState(gameState.cubeState);
    newCubeState.executeMove(moveToRedo);

    // Update current move index
    int newCurrentIndex = gameState.currentMoveIndex + 1;

    // Analyze solve progress
    SolveProgress progress = analyzeSolveProgress(newCubeState);

    // Check if solved
    GameStatus status = newCubeState.isSolved() 
        ? GameStatus.completed 
        : GameStatus.playing;

    return RubikGameState(
      cubeState: newCubeState,
      moveHistory: gameState.moveHistory,
      currentMoveIndex: newCurrentIndex,
      elapsedTime: gameState.elapsedTime,
      isPaused: gameState.isPaused,
      difficulty: gameState.difficulty,
      status: status,
      progress: progress,
      rotationX: gameState.rotationX,
      rotationY: gameState.rotationY,
      zoom: gameState.zoom,
    );
  }

  // Analyze solve progress
  SolveProgress analyzeSolveProgress(CubeState cubeState) {
    bool crossComplete = _isCrossComplete(cubeState);
    bool f2lComplete = crossComplete && _isF2LComplete(cubeState);
    bool ollComplete = f2lComplete && _isOLLComplete(cubeState);
    bool pllComplete = ollComplete && _isPLLComplete(cubeState);

    return SolveProgress(
      crossComplete: crossComplete,
      f2lComplete: f2lComplete,
      ollComplete: ollComplete,
      pllComplete: pllComplete,
    );
  }

  bool _isCrossComplete(CubeState cubeState) {
    // Check if white cross is formed on bottom face (down = 5)
    CubeColor white = CubeColor.white;
    List<List<CubeColor>> downFace = cubeState.faces[CubeState.down];
    
    // Check cross pieces (edges)
    return downFace[0][1] == white && // Top edge
           downFace[1][0] == white && // Left edge
           downFace[1][2] == white && // Right edge
           downFace[2][1] == white;   // Bottom edge
  }

  bool _isF2LComplete(CubeState cubeState) {
    // Check if first two layers are complete
    // This is a simplified check - in reality, F2L is more complex
    
    // Check if bottom two layers have consistent colors
    for (int face = 0; face < 4; face++) { // Front, Back, Left, Right
      CubeColor centerColor = cubeState.faces[face][1][1];
      
      // Check bottom two rows
      for (int row = 1; row < 3; row++) {
        for (int col = 0; col < 3; col++) {
          if (cubeState.faces[face][row][col] != centerColor) {
            return false;
          }
        }
      }
    }
    
    // Check if bottom face is complete
    CubeColor bottomCenter = cubeState.faces[CubeState.down][1][1];
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (cubeState.faces[CubeState.down][i][j] != bottomCenter) {
          return false;
        }
      }
    }
    
    return true;
  }

  bool _isOLLComplete(CubeState cubeState) {
    // Check if top face has uniform color (Orientation of Last Layer)
    CubeColor topCenter = cubeState.faces[CubeState.up][1][1];
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (cubeState.faces[CubeState.up][i][j] != topCenter) {
          return false;
        }
      }
    }
    return true;
  }

  bool _isPLLComplete(CubeState cubeState) {
    // Check if cube is completely solved (Permutation of Last Layer)
    return cubeState.isSolved();
  }

  // Get hint for next move
  Move? getHint(CubeState cubeState) {
    // This is a simplified hint system
    // In a real implementation, you'd use solving algorithms like CFOP
    
    SolveProgress progress = analyzeSolveProgress(cubeState);
    
    if (!progress.crossComplete) {
      // Suggest moves to complete cross
      return _getRandomMove();
    } else if (!progress.f2lComplete) {
      // Suggest F2L moves
      return _getRandomMove();
    } else if (!progress.ollComplete) {
      // Suggest OLL moves
      return _getRandomMove();
    } else if (!progress.pllComplete) {
      // Suggest PLL moves
      return _getRandomMove();
    }
    
    return null;
  }

  Move _getRandomMove() {
    Face face = Face.values[_random.nextInt(6)];
    RotationType rotation = RotationType.values[_random.nextInt(3)];
    return Move(face, rotation);
  }

  // Save and load game state
  Future<void> saveGameState(RubikGameState gameState) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Convert game state to JSON-like map
      Map<String, dynamic> gameData = {
        'cubeState': _cubeStateToJson(gameState.cubeState),
        'moveHistory': gameState.moveHistory.map((move) => {
          'face': move.face.index,
          'rotation': move.rotation.index,
        }).toList(),
        'currentMoveIndex': gameState.currentMoveIndex,
        'elapsedTime': gameState.elapsedTime.inSeconds,
        'isPaused': gameState.isPaused,
        'difficulty': gameState.difficulty.index,
        'status': gameState.status.index,
        'rotationX': gameState.rotationX,
        'rotationY': gameState.rotationY,
        'zoom': gameState.zoom,
      };
      
      await prefs.setString(_gameStateKey, gameData.toString());
    } catch (e) {
      print('Error saving game state: $e');
    }
  }

  Map<String, dynamic> _cubeStateToJson(CubeState cubeState) {
    return {
      'faces': cubeState.faces.map((face) =>
          face.map((row) =>
              row.map((color) => color.index).toList()
          ).toList()
      ).toList(),
    };
  }

  Future<RubikGameState?> loadGameState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? gameDataStr = prefs.getString(_gameStateKey);
      
      if (gameDataStr == null) return null;
      
      // In a real implementation, you'd properly parse JSON
      // For now, return null to force new game creation
      return null;
    } catch (e) {
      print('Error loading game state: $e');
      return null;
    }
  }

  // Best times management
  Future<void> _saveBestTime(GameDifficulty difficulty, Duration time) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String key = '${_bestTimesKey}_${difficulty.index}';
      
      int? currentBest = prefs.getInt(key);
      if (currentBest == null || time.inSeconds < currentBest) {
        await prefs.setInt(key, time.inSeconds);
      }
    } catch (e) {
      print('Error saving best time: $e');
    }
  }

  Future<Duration?> getBestTime(GameDifficulty difficulty) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String key = '${_bestTimesKey}_${difficulty.index}';
      int? seconds = prefs.getInt(key);
      return seconds != null ? Duration(seconds: seconds) : null;
    } catch (e) {
      print('Error loading best time: $e');
      return null;
    }
  }

  Future<Map<GameDifficulty, Duration>> getAllBestTimes() async {
    Map<GameDifficulty, Duration> bestTimes = {};
    
    for (GameDifficulty difficulty in GameDifficulty.values) {
      Duration? time = await getBestTime(difficulty);
      if (time != null) {
        bestTimes[difficulty] = time;
      }
    }
    
    return bestTimes;
  }

  // Statistics
  Future<RubikStats> getStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      Map<GameDifficulty, Duration> bestTimes = await getAllBestTimes();
      
      Map<GameDifficulty, int> gamesPlayed = {};
      Map<GameDifficulty, int> gamesCompleted = {};
      
      for (GameDifficulty difficulty in GameDifficulty.values) {
        gamesPlayed[difficulty] = prefs.getInt('games_played_${difficulty.index}') ?? 0;
        gamesCompleted[difficulty] = prefs.getInt('games_completed_${difficulty.index}') ?? 0;
      }
      
      int totalMoves = prefs.getInt('total_moves') ?? 0;
      int totalPlayTimeSeconds = prefs.getInt('total_play_time') ?? 0;
      
      return RubikStats(
        bestTimes: bestTimes,
        gamesPlayed: gamesPlayed,
        gamesCompleted: gamesCompleted,
        totalMoves: totalMoves,
        totalPlayTime: Duration(seconds: totalPlayTimeSeconds),
      );
    } catch (e) {
      print('Error loading stats: $e');
      return const RubikStats();
    }
  }

  Future<void> updateStats(GameDifficulty difficulty, bool completed, int moves, Duration playTime) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Update games played
      int gamesPlayed = prefs.getInt('games_played_${difficulty.index}') ?? 0;
      await prefs.setInt('games_played_${difficulty.index}', gamesPlayed + 1);
      
      // Update games completed
      if (completed) {
        int gamesCompleted = prefs.getInt('games_completed_${difficulty.index}') ?? 0;
        await prefs.setInt('games_completed_${difficulty.index}', gamesCompleted + 1);
      }
      
      // Update total moves
      int totalMoves = prefs.getInt('total_moves') ?? 0;
      await prefs.setInt('total_moves', totalMoves + moves);
      
      // Update total play time
      int totalPlayTime = prefs.getInt('total_play_time') ?? 0;
      await prefs.setInt('total_play_time', totalPlayTime + playTime.inSeconds);
      
    } catch (e) {
      print('Error updating stats: $e');
    }
  }

  // Reset cube to solved state
  RubikGameState resetCube(RubikGameState gameState) {
    return RubikGameState(
      cubeState: CubeState(), // Creates solved cube
      difficulty: gameState.difficulty,
      status: GameStatus.completed,
      moveHistory: [],
      currentMoveIndex: -1,
      elapsedTime: gameState.elapsedTime,
      progress: const SolveProgress(
        crossComplete: true,
        f2lComplete: true,
        ollComplete: true,
        pllComplete: true,
      ),
      rotationX: gameState.rotationX,
      rotationY: gameState.rotationY,
      zoom: gameState.zoom,
    );
  }

  // Update cube view rotation
  RubikGameState updateCubeRotation(RubikGameState gameState, double deltaX, double deltaY) {
    return RubikGameState(
      cubeState: gameState.cubeState,
      moveHistory: gameState.moveHistory,
      currentMoveIndex: gameState.currentMoveIndex,
      elapsedTime: gameState.elapsedTime,
      isPaused: gameState.isPaused,
      difficulty: gameState.difficulty,
      status: gameState.status,
      progress: gameState.progress,
      rotationX: (gameState.rotationX + deltaY).clamp(-1.5, 1.5),
      rotationY: (gameState.rotationY + deltaX) % (2 * pi),
      zoom: gameState.zoom,
    );
  }

  // Update cube zoom
  RubikGameState updateCubeZoom(RubikGameState gameState, double zoomDelta) {
    return RubikGameState(
      cubeState: gameState.cubeState,
      moveHistory: gameState.moveHistory,
      currentMoveIndex: gameState.currentMoveIndex,
      elapsedTime: gameState.elapsedTime,
      isPaused: gameState.isPaused,
      difficulty: gameState.difficulty,
      status: gameState.status,
      progress: gameState.progress,
      rotationX: gameState.rotationX,
      rotationY: gameState.rotationY,
      zoom: (gameState.zoom + zoomDelta).clamp(0.5, 2.0),
    );
  }

  // Format move history for display
  String formatMoveHistory(List<Move> moves, {int maxLength = 10}) {
    if (moves.isEmpty) return '';
    
    List<Move> displayMoves = moves.length > maxLength 
        ? moves.sublist(moves.length - maxLength)
        : moves;
    
    return displayMoves.map((move) => move.toString()).join(' ');
  }

  // Format time for display
  String formatTime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String minutes = twoDigits(duration.inMinutes);
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}
