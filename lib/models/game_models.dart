import 'user_model.dart';

// Base Game Model
abstract class GameModel {
  final String id;
  final int difficulty;
  final DateTime startTime;
  final bool isCompleted;

  GameModel({
    required this.id,
    required this.difficulty,
    required this.startTime,
    required this.isCompleted,
  });
}

// Sudoku Game Model
class SudokuGame extends GameModel {
  final List<List<int>> initialBoard;
  final List<List<int>> currentBoard;
  final List<List<int>> solutionBoard;
  final int hintsUsed;
  final int errorCount;
  final List<SudokuMove> moves;

  SudokuGame({
    required String id,
    required int difficulty,
    required DateTime startTime,
    required bool isCompleted,
    required this.initialBoard,
    required this.currentBoard,
    required this.solutionBoard,
    required this.hintsUsed,
    required this.errorCount,
    required this.moves,
  }) : super(
          id: id,
          difficulty: difficulty,
          startTime: startTime,
          isCompleted: isCompleted,
        );

  factory SudokuGame.fromJson(Map<String, dynamic> json) {
    return SudokuGame(
      id: json['id'],
      difficulty: json['difficulty'],
      startTime: DateTime.parse(json['startTime']),
      isCompleted: json['isCompleted'],
      initialBoard: (json['initialBoard'] as List)
          .map((row) => (row as List).cast<int>())
          .toList(),
      currentBoard: (json['currentBoard'] as List)
          .map((row) => (row as List).cast<int>())
          .toList(),
      solutionBoard: (json['solutionBoard'] as List)
          .map((row) => (row as List).cast<int>())
          .toList(),
      hintsUsed: json['hintsUsed'],
      errorCount: json['errorCount'],
      moves: (json['moves'] as List)
          .map((move) => SudokuMove.fromJson(move))
          .toList(),
    );
  }
}

class SudokuMove {
  final int row;
  final int col;
  final int value;
  final DateTime timestamp;

  SudokuMove({
    required this.row,
    required this.col,
    required this.value,
    required this.timestamp,
  });

  factory SudokuMove.fromJson(Map<String, dynamic> json) {
    return SudokuMove(
      row: json['row'],
      col: json['col'],
      value: json['value'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

// 2048 Game Model
class Game2048 extends GameModel {
  final List<List<int>> board;
  final int score;
  final int bestTile;
  final bool isGameOver;
  final bool hasWon;
  final int moveCount;
  final List<Game2048Move> moves;
  final List<List<List<int>>> boardHistory;

  Game2048({
    required String id,
    required int difficulty,
    required DateTime startTime,
    required bool isCompleted,
    required this.board,
    required this.score,
    required this.bestTile,
    required this.isGameOver,
    required this.hasWon,
    required this.moveCount,
    required this.moves,
    required this.boardHistory,
  }) : super(
          id: id,
          difficulty: difficulty,
          startTime: startTime,
          isCompleted: isCompleted,
        );

  factory Game2048.fromJson(Map<String, dynamic> json) {
    return Game2048(
      id: json['id'],
      difficulty: json['difficulty'],
      startTime: DateTime.parse(json['startTime']),
      isCompleted: json['isCompleted'] ?? false,
      board: (json['board'] as List)
          .map((row) => (row as List).cast<int>())
          .toList(),
      score: json['score'],
      bestTile: json['bestTile'],
      isGameOver: json['isGameOver'],
      hasWon: json['hasWon'],
      moveCount: json['moveCount'],
      moves: (json['moves'] as List?)
              ?.map((move) => Game2048Move.fromJson(move))
              .toList() ??
          [],
      boardHistory: (json['boardHistory'] as List?)
              ?.map((board) => (board as List)
                  .map((row) => (row as List).cast<int>())
                  .toList())
              .toList() ??
          [],
    );
  }
}

class Game2048Move {
  final int direction;
  final DateTime timestamp;
  final int scoreGained;

  Game2048Move({
    required this.direction,
    required this.timestamp,
    required this.scoreGained,
  });

  factory Game2048Move.fromJson(Map<String, dynamic> json) {
    return Game2048Move(
      direction: json['direction'],
      timestamp: DateTime.parse(json['timestamp']),
      scoreGained: json['scoreGained'],
    );
  }
}

// Rubik Cube Model
class RubikCube extends GameModel {
  final RubikState initialState;
  final RubikState currentState;
  final int moveCount;
  final List<RubikMove> moves;
  final int shuffleCount;

  RubikCube({
    required String id,
    required int difficulty,
    required DateTime startTime,
    required bool isCompleted,
    required this.initialState,
    required this.currentState,
    required this.moveCount,
    required this.moves,
    required this.shuffleCount,
  }) : super(
          id: id,
          difficulty: difficulty,
          startTime: startTime,
          isCompleted: isCompleted,
        );

  factory RubikCube.fromJson(Map<String, dynamic> json) {
    return RubikCube(
      id: json['id'],
      difficulty: json['difficulty'],
      startTime: DateTime.parse(json['startTime']),
      isCompleted: json['isCompleted'],
      initialState: RubikState.fromJson(json['initialState']),
      currentState: RubikState.fromJson(json['currentState']),
      moveCount: json['moveCount'],
      moves: (json['moves'] as List)
          .map((move) => RubikMove.fromJson(move))
          .toList(),
      shuffleCount: json['shuffleCount'],
    );
  }
}

class RubikState {
  final List<List<int>> front;
  final List<List<int>> back;
  final List<List<int>> left;
  final List<List<int>> right;
  final List<List<int>> up;
  final List<List<int>> down;

  RubikState({
    required this.front,
    required this.back,
    required this.left,
    required this.right,
    required this.up,
    required this.down,
  });

  factory RubikState.fromJson(Map<String, dynamic> json) {
    return RubikState(
      front: (json['front'] as List)
          .map((row) => (row as List).cast<int>())
          .toList(),
      back: (json['back'] as List)
          .map((row) => (row as List).cast<int>())
          .toList(),
      left: (json['left'] as List)
          .map((row) => (row as List).cast<int>())
          .toList(),
      right: (json['right'] as List)
          .map((row) => (row as List).cast<int>())
          .toList(),
      up: (json['up'] as List)
          .map((row) => (row as List).cast<int>())
          .toList(),
      down: (json['down'] as List)
          .map((row) => (row as List).cast<int>())
          .toList(),
    );
  }
}

class RubikMove {
  final int moveType;
  final bool isClockwise;
  final DateTime timestamp;

  RubikMove({
    required this.moveType,
    required this.isClockwise,
    required this.timestamp,
  });

  factory RubikMove.fromJson(Map<String, dynamic> json) {
    return RubikMove(
      moveType: json['moveType'],
      isClockwise: json['isClockwise'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

// Leaderboard Entry
class LeaderboardEntry {
  final User user;
  final int score;
  final int completionTimeSeconds;
  final int rank;
  final DateTime achievedAt;

  LeaderboardEntry({
    required this.user,
    required this.score,
    required this.completionTimeSeconds,
    required this.rank,
    required this.achievedAt,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      user: User.fromJson(json['user']),
      score: json['score'],
      completionTimeSeconds: json['completionTimeSeconds'],
      rank: json['rank'],
      achievedAt: DateTime.parse(json['achievedAt']),
    );
  }
}
