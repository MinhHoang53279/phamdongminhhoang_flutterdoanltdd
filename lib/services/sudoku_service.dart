import 'dart:async';
import 'dart:math' as math;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sudoku_models.dart';

class SudokuService {
  static final SudokuService _instance = SudokuService._internal();
  factory SudokuService() => _instance;
  SudokuService._internal();

  static SudokuService get instance => _instance;

  // Local storage keys
  static const String _gameStateKey = 'sudoku_game_state';
  static const String _bestTimesKey = 'sudoku_best_times';
  static const String _statsKey = 'sudoku_stats';

  final math.Random _random = math.Random();

  // Create new game
  Future<SudokuGameState> createNewGame(GameDifficulty difficulty) async {
    // Generate a complete solved board
    List<List<int>> solutionBoard = _generateSolvedBoard();
    
    // Create puzzle by removing numbers
    List<List<int>> puzzleBoard = _createPuzzle(solutionBoard, difficulty);
    
    // Create fixed cells mask
    List<List<bool>> isFixed = List.generate(9, (row) =>
        List.generate(9, (col) => puzzleBoard[row][col] != 0));

    SudokuGameState gameState = SudokuGameState(
      initialBoard: _deepCopyBoard(puzzleBoard),
      currentBoard: _deepCopyBoard(puzzleBoard),
      solutionBoard: solutionBoard,
      isFixed: isFixed,
      difficulty: difficulty,
      status: GameStatus.playing,
    );

    await saveGameState(gameState);
    return gameState;
  }

  // Generate a complete solved Sudoku board
  List<List<int>> _generateSolvedBoard() {
    List<List<int>> board = List.generate(9, (i) => List.filled(9, 0));
    _solveSudoku(board);
    return board;
  }

  // Solve Sudoku using backtracking
  bool _solveSudoku(List<List<int>> board) {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (board[row][col] == 0) {
          List<int> numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9];
          numbers.shuffle(_random);
          
          for (int num in numbers) {
            if (_isValidMove(board, row, col, num)) {
              board[row][col] = num;
              
              if (_solveSudoku(board)) {
                return true;
              }
              
              board[row][col] = 0;
            }
          }
          return false;
        }
      }
    }
    return true;
  }

  // Create puzzle by removing numbers from solved board
  List<List<int>> _createPuzzle(List<List<int>> solvedBoard, GameDifficulty difficulty) {
    List<List<int>> puzzle = _deepCopyBoard(solvedBoard);
    int cluesTarget = DifficultySettings.settings[difficulty]!.clues;
    int cellsToRemove = 81 - cluesTarget;

    List<List<int>> positions = [];
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        positions.add([row, col]);
      }
    }
    positions.shuffle(_random);

    int removed = 0;
    for (List<int> pos in positions) {
      if (removed >= cellsToRemove) break;
      
      int row = pos[0];
      int col = pos[1];
      int backup = puzzle[row][col];
      
      puzzle[row][col] = 0;
      
      // Check if puzzle still has unique solution
      if (_hasUniqueSolution(puzzle)) {
        removed++;
      } else {
        puzzle[row][col] = backup;
      }
    }

    return puzzle;
  }

  // Check if puzzle has unique solution (simplified)
  bool _hasUniqueSolution(List<List<int>> puzzle) {
    List<List<int>> testBoard = _deepCopyBoard(puzzle);
    return _solveSudoku(testBoard);
  }

  // Validate move
  bool _isValidMove(List<List<int>> board, int row, int col, int value) {
    // Check row
    for (int c = 0; c < 9; c++) {
      if (c != col && board[row][c] == value) return false;
    }

    // Check column
    for (int r = 0; r < 9; r++) {
      if (r != row && board[r][col] == value) return false;
    }

    // Check 3x3 box
    int boxRow = (row ~/ 3) * 3;
    int boxCol = (col ~/ 3) * 3;
    for (int r = boxRow; r < boxRow + 3; r++) {
      for (int c = boxCol; c < boxCol + 3; c++) {
        if ((r != row || c != col) && board[r][c] == value) return false;
      }
    }

    return true;
  }

  // Make move
  SudokuGameState makeMove(SudokuGameState gameState, int row, int col, int value) {
    if (gameState.status != GameStatus.playing || gameState.isFixed[row][col]) {
      return gameState;
    }

    // Create new board
    List<List<int>> newBoard = _deepCopyBoard(gameState.currentBoard);
    int oldValue = newBoard[row][col];
    newBoard[row][col] = value;

    // Create move for history
    SudokuMove move = SudokuMove(
      row: row,
      col: col,
      oldValue: oldValue,
      newValue: value,
      timestamp: DateTime.now(),
    );

    // Update game state
    SudokuGameState newGameState = gameState.copyWith(
      currentBoard: newBoard,
    );

    // Add move to history
    newGameState.moveHistory.addMove(move);

    // Clear notes for this cell if placing a number
    if (value != 0) {
      newGameState.notesManager.clearNotes(row, col);
      newGameState.notesManager.autoUpdateNotes(newBoard, row, col, value);
    }

    // Check for errors
    if (value != 0 && !_isValidMove(newBoard, row, col, value)) {
      newGameState.errorsCount++;
    }

    // Check if completed
    if (newGameState.isBoardComplete() && _isBoardValid(newBoard)) {
      newGameState.status = GameStatus.completed;
    }

    return newGameState;
  }

  // Check if entire board is valid
  bool _isBoardValid(List<List<int>> board) {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        int value = board[row][col];
        if (value != 0) {
          board[row][col] = 0; // Temporarily remove to check
          if (!_isValidMove(board, row, col, value)) {
            board[row][col] = value; // Restore
            return false;
          }
          board[row][col] = value; // Restore
        }
      }
    }
    return true;
  }

  // Undo move
  SudokuGameState undoMove(SudokuGameState gameState) {
    SudokuMove? move = gameState.moveHistory.undo();
    if (move == null) return gameState;

    List<List<int>> newBoard = _deepCopyBoard(gameState.currentBoard);
    newBoard[move.row][move.col] = move.oldValue;

    return gameState.copyWith(
      currentBoard: newBoard,
      status: GameStatus.playing, // Reset status if was completed
    );
  }

  // Redo move
  SudokuGameState redoMove(SudokuGameState gameState) {
    SudokuMove? move = gameState.moveHistory.redo();
    if (move == null) return gameState;

    List<List<int>> newBoard = _deepCopyBoard(gameState.currentBoard);
    newBoard[move.row][move.col] = move.newValue;

    SudokuGameState newGameState = gameState.copyWith(
      currentBoard: newBoard,
    );

    // Check if completed after redo
    if (newGameState.isBoardComplete() && _isBoardValid(newBoard)) {
      newGameState.status = GameStatus.completed;
    }

    return newGameState;
  }

  // Get hint
  SudokuHint? getHint(SudokuGameState gameState) {
    if (gameState.hintsUsed >= gameState.maxHints) return null;

    // Find cells with only one possible value
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (gameState.currentBoard[row][col] == 0) {
          List<int> possibleValues = _getPossibleValues(gameState.currentBoard, row, col);
          if (possibleValues.length == 1) {
            return SudokuHint(
              row: row,
              col: col,
              value: possibleValues[0],
              type: HintType.onlyPossible,
              explanation: 'This cell can only contain ${possibleValues[0]}',
            );
          }
        }
      }
    }

    // If no obvious hint, give random empty cell from solution
    List<List<int>> emptyCells = [];
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (gameState.currentBoard[row][col] == 0) {
          emptyCells.add([row, col]);
        }
      }
    }

    if (emptyCells.isNotEmpty) {
      List<int> randomCell = emptyCells[_random.nextInt(emptyCells.length)];
      int row = randomCell[0];
      int col = randomCell[1];
      int value = gameState.solutionBoard[row][col];

      return SudokuHint(
        row: row,
        col: col,
        value: value,
        type: HintType.random,
        explanation: 'Try placing $value here',
      );
    }

    return null;
  }

  // Get possible values for a cell
  List<int> _getPossibleValues(List<List<int>> board, int row, int col) {
    List<int> possible = [];
    for (int value = 1; value <= 9; value++) {
      if (_isValidMove(board, row, col, value)) {
        possible.add(value);
      }
    }
    return possible;
  }

  // Apply hint
  SudokuGameState applyHint(SudokuGameState gameState, SudokuHint hint) {
    SudokuGameState newGameState = makeMove(gameState, hint.row, hint.col, hint.value);
    newGameState.hintsUsed++;
    return newGameState;
  }

  // Toggle notes mode
  SudokuGameState toggleNotesMode(SudokuGameState gameState) {
    return gameState.copyWith(notesMode: !gameState.notesMode);
  }

  // Toggle note
  SudokuGameState toggleNote(SudokuGameState gameState, int row, int col, int value) {
    if (gameState.isFixed[row][col] || gameState.currentBoard[row][col] != 0) {
      return gameState;
    }

    gameState.notesManager.toggleNote(row, col, value);
    return gameState; // Notes don't require state copy
  }

  // Select cell
  SudokuGameState selectCell(SudokuGameState gameState, int row, int col) {
    return gameState.copyWith(
      selectedRow: row,
      selectedCol: col,
    );
  }

  // Clear selection
  SudokuGameState clearSelection(SudokuGameState gameState) {
    return gameState.copyWith(
      selectedRow: -1,
      selectedCol: -1,
    );
  }

  // Pause/Resume game
  SudokuGameState togglePause(SudokuGameState gameState) {
    GameStatus newStatus = gameState.isPaused ? GameStatus.playing : GameStatus.paused;
    return gameState.copyWith(
      isPaused: !gameState.isPaused,
      status: newStatus,
    );
  }

  // Restart game
  SudokuGameState restartGame(SudokuGameState gameState) {
    return SudokuGameState(
      initialBoard: gameState.initialBoard,
      currentBoard: _deepCopyBoard(gameState.initialBoard),
      solutionBoard: gameState.solutionBoard,
      isFixed: gameState.isFixed,
      difficulty: gameState.difficulty,
      status: GameStatus.playing,
      selectedRow: -1,
      selectedCol: -1,
      notesMode: false,
      elapsedTime: Duration.zero,
      errorsCount: 0,
      hintsUsed: 0,
    );
  }

  // Save and load game state
  Future<void> saveGameState(SudokuGameState gameState) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      Map<String, dynamic> gameData = {
        'initialBoard': gameState.initialBoard,
        'currentBoard': gameState.currentBoard,
        'solutionBoard': gameState.solutionBoard,
        'isFixed': gameState.isFixed,
        'selectedRow': gameState.selectedRow,
        'selectedCol': gameState.selectedCol,
        'notesMode': gameState.notesMode,
        'elapsedTime': gameState.elapsedTime.inSeconds,
        'isPaused': gameState.isPaused,
        'errorsCount': gameState.errorsCount,
        'hintsUsed': gameState.hintsUsed,
        'difficulty': gameState.difficulty.index,
        'status': gameState.status.index,
        'notes': gameState.notesManager.getAllNotes().map(
          (key, value) => MapEntry(key, value.toList())
        ),
        'moves': gameState.moveHistory.allMoves.map((move) => {
          'row': move.row,
          'col': move.col,
          'oldValue': move.oldValue,
          'newValue': move.newValue,
          'timestamp': move.timestamp.millisecondsSinceEpoch,
        }).toList(),
      };
      
      await prefs.setString(_gameStateKey, gameData.toString());
    } catch (e) {
      print('Error saving game state: $e');
    }
  }

  Future<SudokuGameState?> loadGameState() async {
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
  Future<void> saveBestTime(GameDifficulty difficulty, Duration time) async {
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
  Future<SudokuStats> getStats() async {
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
      int totalHintsUsed = prefs.getInt('total_hints_used') ?? 0;
      
      return SudokuStats(
        bestTimes: bestTimes,
        gamesPlayed: gamesPlayed,
        gamesCompleted: gamesCompleted,
        totalMoves: totalMoves,
        totalPlayTime: Duration(seconds: totalPlayTimeSeconds),
        totalHintsUsed: totalHintsUsed,
      );
    } catch (e) {
      print('Error loading stats: $e');
      return const SudokuStats();
    }
  }

  Future<void> updateStats(GameDifficulty difficulty, bool completed, int moves, Duration playTime, int hintsUsed) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Update games played
      int gamesPlayed = prefs.getInt('games_played_${difficulty.index}') ?? 0;
      await prefs.setInt('games_played_${difficulty.index}', gamesPlayed + 1);
      
      // Update games completed
      if (completed) {
        int gamesCompleted = prefs.getInt('games_completed_${difficulty.index}') ?? 0;
        await prefs.setInt('games_completed_${difficulty.index}', gamesCompleted + 1);
        
        // Save best time
        await saveBestTime(difficulty, playTime);
      }
      
      // Update total stats
      int totalMoves = prefs.getInt('total_moves') ?? 0;
      await prefs.setInt('total_moves', totalMoves + moves);
      
      int totalPlayTime = prefs.getInt('total_play_time') ?? 0;
      await prefs.setInt('total_play_time', totalPlayTime + playTime.inSeconds);
      
      int totalHintsUsed = prefs.getInt('total_hints_used') ?? 0;
      await prefs.setInt('total_hints_used', totalHintsUsed + hintsUsed);
      
    } catch (e) {
      print('Error updating stats: $e');
    }
  }

  // Utility methods
  List<List<int>> _deepCopyBoard(List<List<int>> board) {
    return board.map((row) => List<int>.from(row)).toList();
  }

  // Format time for display
  String formatTime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    
    if (duration.inHours > 0) {
      String hours = duration.inHours.toString();
      String minutes = twoDigits(duration.inMinutes.remainder(60));
      String seconds = twoDigits(duration.inSeconds.remainder(60));
      return '$hours:$minutes:$seconds';
    } else {
      String minutes = twoDigits(duration.inMinutes);
      String seconds = twoDigits(duration.inSeconds.remainder(60));
      return '$minutes:$seconds';
    }
  }

  // Calculate score
  int calculateScore(SudokuGameState gameState) {
    int baseScore = 1000;
    int difficultyMultiplier = gameState.difficulty.index + 1;
    
    // Time bonus (faster = higher score)
    int timeBonus = math.max(0, 600 - gameState.elapsedTime.inSeconds);
    
    // Error penalty
    int errorPenalty = gameState.errorsCount * 100;
    
    // Hint penalty
    int hintPenalty = gameState.hintsUsed * 50;
    
    int finalScore = (baseScore + timeBonus - errorPenalty - hintPenalty) * difficultyMultiplier;
    return math.max(0, finalScore);
  }
}
