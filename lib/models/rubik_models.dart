import 'package:flutter/material.dart';

// Enums for Rubik's Cube
enum CubeColor {
  white,
  yellow,
  red,
  orange,
  green,
  blue,
}

enum Face {
  front,  // F - 0
  back,   // B - 1
  left,   // L - 2
  right,  // R - 3
  up,     // U - 4
  down,   // D - 5
}

enum RotationType {
  clockwise,        // F
  counterClockwise, // F'
  double,          // F2
}

enum GameDifficulty {
  easy,    // 10 shuffles
  medium,  // 20 shuffles
  hard,    // 35 shuffles
  expert,  // 50 shuffles
}

enum GameStatus {
  setup,
  playing,
  paused,
  completed,
}

// Difficulty Settings
class DifficultySettings {
  final String name;
  final int shuffleCount;
  final Color color;
  final String description;

  const DifficultySettings({
    required this.name,
    required this.shuffleCount,
    required this.color,
    required this.description,
  });

  static const Map<GameDifficulty, DifficultySettings> settings = {
    GameDifficulty.easy: DifficultySettings(
      name: 'Easy',
      shuffleCount: 10,
      color: Color(0xFF4CAF50),
      description: '10 shuffles - Perfect for beginners',
    ),
    GameDifficulty.medium: DifficultySettings(
      name: 'Medium',
      shuffleCount: 20,
      color: Color(0xFF2196F3),
      description: '20 shuffles - Good challenge',
    ),
    GameDifficulty.hard: DifficultySettings(
      name: 'Hard',
      shuffleCount: 35,
      color: Color(0xFFFF9800),
      description: '35 shuffles - For experienced players',
    ),
    GameDifficulty.expert: DifficultySettings(
      name: 'Expert',
      shuffleCount: 50,
      color: Color(0xFFF44336),
      description: '50 shuffles - Master level',
    ),
  };
}

// Move representation
class Move {
  final Face face;
  final RotationType rotation;

  const Move(this.face, this.rotation);

  @override
  String toString() {
    String faceStr = _getFaceNotation(face);
    switch (rotation) {
      case RotationType.clockwise:
        return faceStr;
      case RotationType.counterClockwise:
        return "$faceStr'";
      case RotationType.double:
        return "${faceStr}2";
    }
  }

  String _getFaceNotation(Face face) {
    switch (face) {
      case Face.front: return 'F';
      case Face.back: return 'B';
      case Face.left: return 'L';
      case Face.right: return 'R';
      case Face.up: return 'U';
      case Face.down: return 'D';
    }
  }

  Move get inverse {
    switch (rotation) {
      case RotationType.clockwise:
        return Move(face, RotationType.counterClockwise);
      case RotationType.counterClockwise:
        return Move(face, RotationType.clockwise);
      case RotationType.double:
        return Move(face, RotationType.double);
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Move &&
          runtimeType == other.runtimeType &&
          face == other.face &&
          rotation == other.rotation;

  @override
  int get hashCode => face.hashCode ^ rotation.hashCode;
}

// Solve Progress tracking
class SolveProgress {
  final bool crossComplete;
  final bool f2lComplete;
  final bool ollComplete;
  final bool pllComplete;

  const SolveProgress({
    this.crossComplete = false,
    this.f2lComplete = false,
    this.ollComplete = false,
    this.pllComplete = false,
  });

  double get progressPercentage {
    int completed = 0;
    if (crossComplete) completed++;
    if (f2lComplete) completed++;
    if (ollComplete) completed++;
    if (pllComplete) completed++;
    return completed / 4.0;
  }

  String get currentStage {
    if (!crossComplete) return 'Cross';
    if (!f2lComplete) return 'F2L';
    if (!ollComplete) return 'OLL';
    if (!pllComplete) return 'PLL';
    return 'Solved';
  }
}

// Cube State - represents the entire 3x3x3 cube
class CubeState {
  // 6 faces, each 3x3 grid
  late List<List<List<CubeColor>>> faces;

  // Face indices constants
  static const int front = 0;
  static const int back = 1;
  static const int left = 2;
  static const int right = 3;
  static const int up = 4;
  static const int down = 5;

  CubeState() {
    _initializeSolvedCube();
  }

  CubeState.fromState(CubeState other) {
    faces = List.generate(6, (face) =>
        List.generate(3, (row) =>
            List.generate(3, (col) => other.faces[face][row][col])));
  }

  void _initializeSolvedCube() {
    faces = List.generate(6, (faceIndex) =>
        List.generate(3, (row) =>
            List.generate(3, (col) => CubeColor.values[faceIndex])));
  }

  // Execute a move on the cube
  void executeMove(Move move) {
    int faceIndex = move.face.index;
    
    switch (move.rotation) {
      case RotationType.clockwise:
        _rotateFace(faceIndex, true);
        break;
      case RotationType.counterClockwise:
        _rotateFace(faceIndex, false);
        break;
      case RotationType.double:
        _rotateFace(faceIndex, true);
        _rotateFace(faceIndex, true);
        break;
    }
  }

  void _rotateFace(int faceIndex, bool clockwise) {
    // Rotate the face itself
    if (clockwise) {
      faces[faceIndex] = _rotateMatrix90CW(faces[faceIndex]);
    } else {
      faces[faceIndex] = _rotateMatrix90CCW(faces[faceIndex]);
    }

    // Rotate adjacent edges
    _rotateAdjacentEdges(faceIndex, clockwise);
  }

  List<List<CubeColor>> _rotateMatrix90CW(List<List<CubeColor>> matrix) {
    List<List<CubeColor>> rotated = List.generate(3, (i) => List.generate(3, (j) => CubeColor.white));
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        rotated[j][2 - i] = matrix[i][j];
      }
    }
    return rotated;
  }

  List<List<CubeColor>> _rotateMatrix90CCW(List<List<CubeColor>> matrix) {
    List<List<CubeColor>> rotated = List.generate(3, (i) => List.generate(3, (j) => CubeColor.white));
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        rotated[2 - j][i] = matrix[i][j];
      }
    }
    return rotated;
  }

  void _rotateAdjacentEdges(int faceIndex, bool clockwise) {
    // Define adjacent edges for each face
    List<CubeColor> temp = List.filled(3, CubeColor.white);

    switch (faceIndex) {
      case front: // F
        if (clockwise) {
          // Save up bottom row
          for (int i = 0; i < 3; i++) temp[i] = faces[up][2][i];
          // up bottom <- left right column (reversed)
          for (int i = 0; i < 3; i++) faces[up][2][i] = faces[left][2-i][2];
          // left right <- down top row
          for (int i = 0; i < 3; i++) faces[left][i][2] = faces[down][0][i];
          // down top <- right left column (reversed)
          for (int i = 0; i < 3; i++) faces[down][0][i] = faces[right][2-i][0];
          // right left <- temp (up bottom)
          for (int i = 0; i < 3; i++) faces[right][i][0] = temp[2-i];
        } else {
          // Counter-clockwise: reverse the above
          for (int i = 0; i < 3; i++) temp[i] = faces[up][2][i];
          for (int i = 0; i < 3; i++) faces[up][2][i] = faces[right][2-i][0];
          for (int i = 0; i < 3; i++) faces[right][i][0] = faces[down][0][2-i];
          for (int i = 0; i < 3; i++) faces[down][0][i] = faces[left][i][2];
          for (int i = 0; i < 3; i++) faces[left][i][2] = temp[2-i];
        }
        break;

      case back: // B
        if (clockwise) {
          for (int i = 0; i < 3; i++) temp[i] = faces[up][0][i];
          for (int i = 0; i < 3; i++) faces[up][0][i] = faces[right][i][2];
          for (int i = 0; i < 3; i++) faces[right][i][2] = faces[down][2][2-i];
          for (int i = 0; i < 3; i++) faces[down][2][i] = faces[left][2-i][0];
          for (int i = 0; i < 3; i++) faces[left][i][0] = temp[i];
        } else {
          for (int i = 0; i < 3; i++) temp[i] = faces[up][0][i];
          for (int i = 0; i < 3; i++) faces[up][0][i] = faces[left][i][0];
          for (int i = 0; i < 3; i++) faces[left][i][0] = faces[down][2][2-i];
          for (int i = 0; i < 3; i++) faces[down][2][i] = faces[right][2-i][2];
          for (int i = 0; i < 3; i++) faces[right][i][2] = temp[i];
        }
        break;

      case left: // L
        if (clockwise) {
          for (int i = 0; i < 3; i++) temp[i] = faces[up][i][0];
          for (int i = 0; i < 3; i++) faces[up][i][0] = faces[back][2-i][2];
          for (int i = 0; i < 3; i++) faces[back][i][2] = faces[down][2-i][0];
          for (int i = 0; i < 3; i++) faces[down][i][0] = faces[front][i][0];
          for (int i = 0; i < 3; i++) faces[front][i][0] = temp[i];
        } else {
          for (int i = 0; i < 3; i++) temp[i] = faces[up][i][0];
          for (int i = 0; i < 3; i++) faces[up][i][0] = faces[front][i][0];
          for (int i = 0; i < 3; i++) faces[front][i][0] = faces[down][i][0];
          for (int i = 0; i < 3; i++) faces[down][i][0] = faces[back][2-i][2];
          for (int i = 0; i < 3; i++) faces[back][i][2] = temp[2-i];
        }
        break;

      case right: // R
        if (clockwise) {
          for (int i = 0; i < 3; i++) temp[i] = faces[up][i][2];
          for (int i = 0; i < 3; i++) faces[up][i][2] = faces[front][i][2];
          for (int i = 0; i < 3; i++) faces[front][i][2] = faces[down][i][2];
          for (int i = 0; i < 3; i++) faces[down][i][2] = faces[back][2-i][0];
          for (int i = 0; i < 3; i++) faces[back][i][0] = temp[2-i];
        } else {
          for (int i = 0; i < 3; i++) temp[i] = faces[up][i][2];
          for (int i = 0; i < 3; i++) faces[up][i][2] = faces[back][2-i][0];
          for (int i = 0; i < 3; i++) faces[back][i][0] = faces[down][2-i][2];
          for (int i = 0; i < 3; i++) faces[down][i][2] = faces[front][i][2];
          for (int i = 0; i < 3; i++) faces[front][i][2] = temp[i];
        }
        break;

      case up: // U
        if (clockwise) {
          for (int i = 0; i < 3; i++) temp[i] = faces[front][0][i];
          for (int i = 0; i < 3; i++) faces[front][0][i] = faces[right][0][i];
          for (int i = 0; i < 3; i++) faces[right][0][i] = faces[back][0][i];
          for (int i = 0; i < 3; i++) faces[back][0][i] = faces[left][0][i];
          for (int i = 0; i < 3; i++) faces[left][0][i] = temp[i];
        } else {
          for (int i = 0; i < 3; i++) temp[i] = faces[front][0][i];
          for (int i = 0; i < 3; i++) faces[front][0][i] = faces[left][0][i];
          for (int i = 0; i < 3; i++) faces[left][0][i] = faces[back][0][i];
          for (int i = 0; i < 3; i++) faces[back][0][i] = faces[right][0][i];
          for (int i = 0; i < 3; i++) faces[right][0][i] = temp[i];
        }
        break;

      case down: // D
        if (clockwise) {
          for (int i = 0; i < 3; i++) temp[i] = faces[front][2][i];
          for (int i = 0; i < 3; i++) faces[front][2][i] = faces[left][2][i];
          for (int i = 0; i < 3; i++) faces[left][2][i] = faces[back][2][i];
          for (int i = 0; i < 3; i++) faces[back][2][i] = faces[right][2][i];
          for (int i = 0; i < 3; i++) faces[right][2][i] = temp[i];
        } else {
          for (int i = 0; i < 3; i++) temp[i] = faces[front][2][i];
          for (int i = 0; i < 3; i++) faces[front][2][i] = faces[right][2][i];
          for (int i = 0; i < 3; i++) faces[right][2][i] = faces[back][2][i];
          for (int i = 0; i < 3; i++) faces[back][2][i] = faces[left][2][i];
          for (int i = 0; i < 3; i++) faces[left][2][i] = temp[i];
        }
        break;
    }
  }

  // Check if cube is solved
  bool isSolved() {
    for (int face = 0; face < 6; face++) {
      CubeColor faceColor = faces[face][1][1]; // Center piece
      for (int i = 0; i < 3; i++) {
        for (int j = 0; j < 3; j++) {
          if (faces[face][i][j] != faceColor) return false;
        }
      }
    }
    return true;
  }

  // Get cube color as Flutter Color
  static Color getCubeColor(CubeColor cubeColor) {
    switch (cubeColor) {
      case CubeColor.white: return const Color(0xFFFFFFFF);
      case CubeColor.yellow: return const Color(0xFFFFFF00);
      case CubeColor.red: return const Color(0xFFFF0000);
      case CubeColor.orange: return const Color(0xFFFFA500);
      case CubeColor.green: return const Color(0xFF00FF00);
      case CubeColor.blue: return const Color(0xFF0000FF);
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CubeState &&
          runtimeType == other.runtimeType &&
          _facesEqual(faces, other.faces);

  bool _facesEqual(List<List<List<CubeColor>>> faces1, List<List<List<CubeColor>>> faces2) {
    for (int f = 0; f < 6; f++) {
      for (int i = 0; i < 3; i++) {
        for (int j = 0; j < 3; j++) {
          if (faces1[f][i][j] != faces2[f][i][j]) return false;
        }
      }
    }
    return true;
  }

  @override
  int get hashCode => faces.hashCode;
}

// Game State
class RubikGameState {
  CubeState cubeState;
  List<Move> moveHistory;
  int currentMoveIndex;
  
  Duration elapsedTime;
  bool isPaused;
  
  GameDifficulty difficulty;
  GameStatus status;
  
  SolveProgress progress;
  
  // 3D view rotation
  double rotationX;
  double rotationY;
  double zoom;

  RubikGameState({
    required this.cubeState,
    this.moveHistory = const [],
    this.currentMoveIndex = -1,
    this.elapsedTime = Duration.zero,
    this.isPaused = false,
    required this.difficulty,
    this.status = GameStatus.setup,
    this.progress = const SolveProgress(),
    this.rotationX = -0.5,
    this.rotationY = 0.5,
    this.zoom = 1.0,
  });

  factory RubikGameState.newGame(GameDifficulty difficulty) {
    return RubikGameState(
      cubeState: CubeState(),
      difficulty: difficulty,
      status: GameStatus.setup,
    );
  }
}

// Statistics
class RubikStats {
  final Map<GameDifficulty, Duration> bestTimes;
  final Map<GameDifficulty, int> gamesPlayed;
  final Map<GameDifficulty, int> gamesCompleted;
  final int totalMoves;
  final Duration totalPlayTime;

  const RubikStats({
    this.bestTimes = const {},
    this.gamesPlayed = const {},
    this.gamesCompleted = const {},
    this.totalMoves = 0,
    this.totalPlayTime = Duration.zero,
  });

  double getCompletionRate(GameDifficulty difficulty) {
    int played = gamesPlayed[difficulty] ?? 0;
    int completed = gamesCompleted[difficulty] ?? 0;
    return played > 0 ? completed / played : 0.0;
  }

  String formatTime(Duration? duration) {
    if (duration == null) return '--:--';
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String minutes = twoDigits(duration.inMinutes);
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}

// API Response Models
class RubikGame {
  final String id;
  final CubeState cubeState;
  final List<Move> moveHistory;
  final GameDifficulty difficulty;
  final GameStatus status;
  final Duration elapsedTime;
  final bool isSolved;

  const RubikGame({
    required this.id,
    required this.cubeState,
    required this.moveHistory,
    required this.difficulty,
    required this.status,
    required this.elapsedTime,
    required this.isSolved,
  });

  factory RubikGame.fromJson(Map<String, dynamic> json) {
    // Parse cube state from JSON
    CubeState cubeState = CubeState();
    if (json['cubeState'] != null) {
      List<dynamic> facesData = json['cubeState']['faces'];
      for (int f = 0; f < 6; f++) {
        for (int i = 0; i < 3; i++) {
          for (int j = 0; j < 3; j++) {
            cubeState.faces[f][i][j] = CubeColor.values[facesData[f][i][j]];
          }
        }
      }
    }

    // Parse move history
    List<Move> moveHistory = [];
    if (json['moveHistory'] != null) {
      for (var moveData in json['moveHistory']) {
        Face face = Face.values[moveData['face']];
        RotationType rotation = RotationType.values[moveData['rotation']];
        moveHistory.add(Move(face, rotation));
      }
    }

    return RubikGame(
      id: json['id'] ?? '',
      cubeState: cubeState,
      moveHistory: moveHistory,
      difficulty: GameDifficulty.values[json['difficulty'] ?? 0],
      status: GameStatus.values[json['status'] ?? 0],
      elapsedTime: Duration(seconds: json['elapsedTime'] ?? 0),
      isSolved: json['isSolved'] ?? false,
    );
  }
}

class RubikMoveResponse {
  final bool isValid;
  final CubeState newCubeState;
  final bool isSolved;
  final SolveProgress progress;
  final String message;

  const RubikMoveResponse({
    required this.isValid,
    required this.newCubeState,
    required this.isSolved,
    required this.progress,
    this.message = '',
  });

  factory RubikMoveResponse.fromJson(Map<String, dynamic> json) {
    CubeState cubeState = CubeState();
    if (json['cubeState'] != null) {
      List<dynamic> facesData = json['cubeState']['faces'];
      for (int f = 0; f < 6; f++) {
        for (int i = 0; i < 3; i++) {
          for (int j = 0; j < 3; j++) {
            cubeState.faces[f][i][j] = CubeColor.values[facesData[f][i][j]];
          }
        }
      }
    }

    SolveProgress progress = SolveProgress(
      crossComplete: json['progress']?['crossComplete'] ?? false,
      f2lComplete: json['progress']?['f2lComplete'] ?? false,
      ollComplete: json['progress']?['ollComplete'] ?? false,
      pllComplete: json['progress']?['pllComplete'] ?? false,
    );

    return RubikMoveResponse(
      isValid: json['isValid'] ?? false,
      newCubeState: cubeState,
      isSolved: json['isSolved'] ?? false,
      progress: progress,
      message: json['message'] ?? '',
    );
  }
}
