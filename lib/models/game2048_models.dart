import 'package:flutter/material.dart';

// Game enums
enum Direction { up, down, left, right }
enum GameStatus { playing, won, lost, paused }
enum GameDifficulty { easy, medium, hard, expert }
enum AnimationType { move, merge, appear }

// Game difficulty settings
class DifficultySettings {
  final String name;
  final int goalTile;
  final Color color;

  const DifficultySettings({
    required this.name,
    required this.goalTile,
    required this.color,
  });

  static const Map<GameDifficulty, DifficultySettings> settings = {
    GameDifficulty.easy: DifficultySettings(
      name: 'Easy (Goal: 1024)',
      goalTile: 1024,
      color: Colors.green,
    ),
    GameDifficulty.medium: DifficultySettings(
      name: 'Medium (Goal: 2048)',
      goalTile: 2048,
      color: Colors.orange,
    ),
    GameDifficulty.hard: DifficultySettings(
      name: 'Hard (Goal: 4096)',
      goalTile: 4096,
      color: Colors.red,
    ),
    GameDifficulty.expert: DifficultySettings(
      name: 'Expert (Goal: 8192)',
      goalTile: 8192,
      color: Colors.purple,
    ),
  };
}

// Tile styling
class TileStyle {
  final Color backgroundColor;
  final Color textColor;
  final double fontSize;

  const TileStyle({
    required this.backgroundColor,
    required this.textColor,
    required this.fontSize,
  });

  static const Map<int, TileStyle> styles = {
    2: TileStyle(
      backgroundColor: Color(0xFFEEE4DA),
      textColor: Color(0xFF776E65),
      fontSize: 32,
    ),
    4: TileStyle(
      backgroundColor: Color(0xFFEDE0C8),
      textColor: Color(0xFF776E65),
      fontSize: 32,
    ),
    8: TileStyle(
      backgroundColor: Color(0xFFF2B179),
      textColor: Color(0xFFF9F6F2),
      fontSize: 32,
    ),
    16: TileStyle(
      backgroundColor: Color(0xFFF59563),
      textColor: Color(0xFFF9F6F2),
      fontSize: 30,
    ),
    32: TileStyle(
      backgroundColor: Color(0xFFF67C5F),
      textColor: Color(0xFFF9F6F2),
      fontSize: 30,
    ),
    64: TileStyle(
      backgroundColor: Color(0xFFF65E3B),
      textColor: Color(0xFFF9F6F2),
      fontSize: 28,
    ),
    128: TileStyle(
      backgroundColor: Color(0xFFEDCF72),
      textColor: Color(0xFFF9F6F2),
      fontSize: 26,
    ),
    256: TileStyle(
      backgroundColor: Color(0xFFEDCC61),
      textColor: Color(0xFFF9F6F2),
      fontSize: 26,
    ),
    512: TileStyle(
      backgroundColor: Color(0xFFEDC850),
      textColor: Color(0xFFF9F6F2),
      fontSize: 24,
    ),
    1024: TileStyle(
      backgroundColor: Color(0xFFEDC53F),
      textColor: Color(0xFFF9F6F2),
      fontSize: 22,
    ),
    2048: TileStyle(
      backgroundColor: Color(0xFFEDC22E),
      textColor: Color(0xFFF9F6F2),
      fontSize: 22,
    ),
    4096: TileStyle(
      backgroundColor: Color(0xFF3C3A32),
      textColor: Color(0xFFF9F6F2),
      fontSize: 20,
    ),
    8192: TileStyle(
      backgroundColor: Color(0xFF3C3A32),
      textColor: Color(0xFFF9F6F2),
      fontSize: 18,
    ),
  };

  static TileStyle getStyle(int value) {
    return styles[value] ?? const TileStyle(
      backgroundColor: Color(0xFF3C3A32),
      textColor: Color(0xFFF9F6F2),
      fontSize: 16,
    );
  }
}

// Animation models
class TileAnimation {
  final AnimationType type;
  final int fromRow;
  final int fromCol;
  final int toRow;
  final int toCol;
  final int value;
  final Duration duration;
  final Duration delay;

  TileAnimation({
    required this.type,
    this.fromRow = 0,
    this.fromCol = 0,
    this.toRow = 0,
    this.toCol = 0,
    required this.value,
    this.duration = const Duration(milliseconds: 150),
    this.delay = Duration.zero,
  });
}

class TileMovement {
  final int fromRow;
  final int fromCol;
  final int toRow;
  final int toCol;
  final int value;

  TileMovement(this.fromRow, this.fromCol, this.toRow, this.toCol, this.value);
}

class TileMerge {
  final int row;
  final int col;
  final int value;

  TileMerge(this.row, this.col, this.value);
}

class MoveResult {
  final List<List<int>> board;
  final List<TileMovement> movements;
  final List<TileMerge> merges;
  final int scoreGained;
  final bool moved;

  MoveResult(this.board, this.movements, this.merges, this.scoreGained, this.moved);
}

// Game state
class Game2048State {
  List<List<int>> board;
  int score;
  int bestScore;
  int moveCount;
  int gridSize;
  int goalTile;
  Duration elapsedTime;
  bool isPaused;
  GameStatus status;
  bool hasWon;
  bool continueAfterWin;
  Map<int, int> tileStats;

  Game2048State({
    required this.board,
    this.score = 0,
    this.bestScore = 0,
    this.moveCount = 0,
    required this.gridSize,
    required this.goalTile,
    this.elapsedTime = Duration.zero,
    this.isPaused = false,
    this.status = GameStatus.playing,
    this.hasWon = false,
    this.continueAfterWin = false,
    Map<int, int>? tileStats,
  }) : tileStats = tileStats ?? {};

  Game2048State copy() {
    return Game2048State(
      board: board.map((row) => List<int>.from(row)).toList(),
      score: score,
      bestScore: bestScore,
      moveCount: moveCount,
      gridSize: gridSize,
      goalTile: goalTile,
      elapsedTime: elapsedTime,
      isPaused: isPaused,
      status: status,
      hasWon: hasWon,
      continueAfterWin: continueAfterWin,
      tileStats: Map<int, int>.from(tileStats),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'board': board,
      'score': score,
      'bestScore': bestScore,
      'moveCount': moveCount,
      'gridSize': gridSize,
      'goalTile': goalTile,
      'elapsedTime': elapsedTime.inMilliseconds,
      'isPaused': isPaused,
      'status': status.index,
      'hasWon': hasWon,
      'continueAfterWin': continueAfterWin,
      'tileStats': tileStats,
    };
  }

  factory Game2048State.fromJson(Map<String, dynamic> json) {
    return Game2048State(
      board: (json['board'] as List).map((row) => List<int>.from(row)).toList(),
      score: json['score'],
      bestScore: json['bestScore'],
      moveCount: json['moveCount'],
      gridSize: json['gridSize'],
      goalTile: json['goalTile'],
      elapsedTime: Duration(milliseconds: json['elapsedTime']),
      isPaused: json['isPaused'],
      status: GameStatus.values[json['status']],
      hasWon: json['hasWon'],
      continueAfterWin: json['continueAfterWin'],
      tileStats: Map<int, int>.from(json['tileStats']),
    );
  }
}

// Game history for undo/redo
class GameHistory {
  List<Game2048State> _history = [];
  int _currentIndex = -1;
  static const int maxHistorySize = 10;

  void saveState(Game2048State state) {
    // Remove any future states if we're not at the end
    _history = _history.sublist(0, _currentIndex + 1);
    _history.add(state.copy());
    _currentIndex++;

    // Limit history size
    if (_history.length > maxHistorySize) {
      _history.removeAt(0);
      _currentIndex--;
    }
  }

  Game2048State? undo() {
    if (_currentIndex > 0) {
      _currentIndex--;
      return _history[_currentIndex];
    }
    return null;
  }

  Game2048State? redo() {
    if (_currentIndex < _history.length - 1) {
      _currentIndex++;
      return _history[_currentIndex];
    }
    return null;
  }

  bool get canUndo => _currentIndex > 0;
  bool get canRedo => _currentIndex < _history.length - 1;

  void clear() {
    _history.clear();
    _currentIndex = -1;
  }
}

// Statistics
class Game2048Stats {
  final int gamesPlayed;
  final int gamesWon;
  final int totalScore;
  final int bestScore;
  final int bestTile;
  final Map<int, int> gridSizeBestScores;
  final Duration totalPlayTime;

  Game2048Stats({
    required this.gamesPlayed,
    required this.gamesWon,
    required this.totalScore,
    required this.bestScore,
    required this.bestTile,
    required this.gridSizeBestScores,
    required this.totalPlayTime,
  });

  double get winRate => gamesPlayed > 0 ? gamesWon / gamesPlayed : 0.0;

  factory Game2048Stats.fromJson(Map<String, dynamic> json) {
    return Game2048Stats(
      gamesPlayed: json['gamesPlayed'],
      gamesWon: json['gamesWon'],
      totalScore: json['totalScore'],
      bestScore: json['bestScore'],
      bestTile: json['bestTile'],
      gridSizeBestScores: Map<int, int>.from(json['gridSizeBestScores']),
      totalPlayTime: Duration(milliseconds: json['totalPlayTime']),
    );
  }
}
