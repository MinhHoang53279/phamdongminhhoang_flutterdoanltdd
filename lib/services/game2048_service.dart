import 'dart:math';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game2048_models.dart';

class Game2048Service {
  static Game2048Service? _instance;
  static Game2048Service get instance {
    _instance ??= Game2048Service._();
    return _instance!;
  }
  Game2048Service._();

  final Random _random = Random();

  // Create new game
  Game2048State createNewGame(int gridSize, GameDifficulty difficulty) {
    final goalTile = DifficultySettings.settings[difficulty]!.goalTile;
    final board = List.generate(gridSize, (_) => List.generate(gridSize, (_) => 0));
    
    final state = Game2048State(
      board: board,
      gridSize: gridSize,
      goalTile: goalTile,
    );

    // Add initial tiles
    _addRandomTile(state.board);
    _addRandomTile(state.board);

    return state;
  }

  // Add random tile (90% chance for 2, 10% chance for 4)
  void _addRandomTile(List<List<int>> board) {
    final emptyCells = _getEmptyCells(board);
    if (emptyCells.isNotEmpty) {
      final randomCell = emptyCells[_random.nextInt(emptyCells.length)];
      final value = _random.nextDouble() < 0.9 ? 2 : 4;
      board[randomCell.row][randomCell.col] = value;
    }
  }

  // Get empty cells
  List<({int row, int col})> _getEmptyCells(List<List<int>> board) {
    final emptyCells = <({int row, int col})>[];
    for (int i = 0; i < board.length; i++) {
      for (int j = 0; j < board[i].length; j++) {
        if (board[i][j] == 0) {
          emptyCells.add((row: i, col: j));
        }
      }
    }
    return emptyCells;
  }

  // Process move
  MoveResult processMove(Game2048State state, Direction direction) {
    final newBoard = state.board.map((row) => List<int>.from(row)).toList();
    final movements = <TileMovement>[];
    final merges = <TileMerge>[];
    int scoreGained = 0;
    bool moved = false;

    switch (direction) {
      case Direction.left:
        for (int row = 0; row < newBoard.length; row++) {
          final result = _processLine(newBoard[row]);
          newBoard[row] = result.line;
          scoreGained += result.score;
          if (result.moved) moved = true;
          
          // Track movements and merges
          for (int col = 0; col < result.line.length; col++) {
            if (result.line[col] != state.board[row][col]) {
              if (result.line[col] > state.board[row][col]) {
                merges.add(TileMerge(row, col, result.line[col]));
              }
            }
          }
        }
        break;

      case Direction.right:
        for (int row = 0; row < newBoard.length; row++) {
          final reversed = newBoard[row].reversed.toList();
          final result = _processLine(reversed);
          newBoard[row] = result.line.reversed.toList();
          scoreGained += result.score;
          if (result.moved) moved = true;
        }
        break;

      case Direction.up:
        for (int col = 0; col < newBoard[0].length; col++) {
          final column = [for (int row = 0; row < newBoard.length; row++) newBoard[row][col]];
          final result = _processLine(column);
          for (int row = 0; row < newBoard.length; row++) {
            newBoard[row][col] = result.line[row];
          }
          scoreGained += result.score;
          if (result.moved) moved = true;
        }
        break;

      case Direction.down:
        for (int col = 0; col < newBoard[0].length; col++) {
          final column = [for (int row = 0; row < newBoard.length; row++) newBoard[row][col]];
          final reversed = column.reversed.toList();
          final result = _processLine(reversed);
          final processedColumn = result.line.reversed.toList();
          for (int row = 0; row < newBoard.length; row++) {
            newBoard[row][col] = processedColumn[row];
          }
          scoreGained += result.score;
          if (result.moved) moved = true;
        }
        break;
    }

    return MoveResult(newBoard, movements, merges, scoreGained, moved);
  }

  // Process single line (row or column)
  ({List<int> line, int score, bool moved}) _processLine(List<int> line) {
    final newLine = <int>[];
    int score = 0;
    bool moved = false;

    // Remove zeros
    final nonZeros = line.where((x) => x != 0).toList();

    // Process merges
    int i = 0;
    while (i < nonZeros.length) {
      if (i < nonZeros.length - 1 && nonZeros[i] == nonZeros[i + 1]) {
        // Merge tiles
        final mergedValue = nonZeros[i] * 2;
        newLine.add(mergedValue);
        score += mergedValue;
        i += 2; // Skip next tile
      } else {
        newLine.add(nonZeros[i]);
        i++;
      }
    }

    // Fill remaining with zeros
    while (newLine.length < line.length) {
      newLine.add(0);
    }

    // Check if line changed
    moved = !_listEquals(line, newLine);

    return (line: newLine, score: score, moved: moved);
  }

  // Helper method to compare lists
  bool _listEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  // Check if move is possible
  bool canMove(List<List<int>> board) {
    return _hasEmptyCells(board) || _canMerge(board);
  }

  // Check if board has empty cells
  bool _hasEmptyCells(List<List<int>> board) {
    return _getEmptyCells(board).isNotEmpty;
  }

  // Check if any tiles can merge
  bool _canMerge(List<List<int>> board) {
    final size = board.length;
    
    // Check horizontal merges
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size - 1; col++) {
        if (board[row][col] != 0 && board[row][col] == board[row][col + 1]) {
          return true;
        }
      }
    }

    // Check vertical merges
    for (int row = 0; row < size - 1; row++) {
      for (int col = 0; col < size; col++) {
        if (board[row][col] != 0 && board[row][col] == board[row + 1][col]) {
          return true;
        }
      }
    }

    return false;
  }

  // Check if won
  bool hasWon(List<List<int>> board, int goalTile) {
    for (int i = 0; i < board.length; i++) {
      for (int j = 0; j < board[i].length; j++) {
        if (board[i][j] >= goalTile) return true;
      }
    }
    return false;
  }

  // Get highest tile
  int getHighestTile(List<List<int>> board) {
    int highest = 0;
    for (int i = 0; i < board.length; i++) {
      for (int j = 0; j < board[i].length; j++) {
        if (board[i][j] > highest) {
          highest = board[i][j];
        }
      }
    }
    return highest;
  }

  // Make move and update state
  Game2048State makeMove(Game2048State currentState, Direction direction) {
    final result = processMove(currentState, direction);
    
    if (!result.moved) {
      return currentState; // No change if move is invalid
    }

    final newState = currentState.copy();
    newState.board = result.board;
    newState.score += result.scoreGained;
    newState.moveCount++;

    // Add new tile after successful move
    _addRandomTile(newState.board);

    // Update tile statistics
    for (final merge in result.merges) {
      newState.tileStats[merge.value] = (newState.tileStats[merge.value] ?? 0) + 1;
    }

    // Check win condition
    if (!newState.hasWon && hasWon(newState.board, newState.goalTile)) {
      newState.hasWon = true;
      newState.status = GameStatus.won;
    }

    // Check lose condition
    if (!canMove(newState.board)) {
      newState.status = GameStatus.lost;
    }

    // Update best score
    if (newState.score > newState.bestScore) {
      newState.bestScore = newState.score;
    }

    return newState;
  }

  // Storage methods
  Future<void> saveGame(Game2048State state) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('2048_current_game', jsonEncode(state.toJson()));
  }

  Future<Game2048State?> loadGame() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('2048_current_game');
    if (data != null) {
      try {
        return Game2048State.fromJson(jsonDecode(data));
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  Future<void> saveBestScore(int gridSize, int score) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '2048_best_${gridSize}x$gridSize';
    final currentBest = prefs.getInt(key) ?? 0;
    if (score > currentBest) {
      await prefs.setInt(key, score);
    }
  }

  Future<int> getBestScore(int gridSize) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('2048_best_${gridSize}x$gridSize') ?? 0;
  }

  Future<Map<int, int>> getAllBestScores() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      4: prefs.getInt('2048_best_4x4') ?? 0,
      5: prefs.getInt('2048_best_5x5') ?? 0,
      6: prefs.getInt('2048_best_6x6') ?? 0,
    };
  }
}
