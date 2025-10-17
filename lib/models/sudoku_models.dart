import 'package:flutter/material.dart';

// Enums for Sudoku Game
enum GameDifficulty {
  easy,    // 35 clues
  medium,  // 45 clues
  hard,    // 55 clues
  expert,  // 65 clues
}

enum GameStatus {
  setup,
  playing,
  paused,
  completed,
}

enum HintType {
  onlyPossible,
  nakedSingle,
  hiddenSingle,
  random,
}

enum CellState {
  empty,
  given,
  userInput,
  error,
  selected,
  highlighted,
}

// Difficulty Settings
class DifficultySettings {
  final String name;
  final int clues;
  final Color color;
  final String description;

  const DifficultySettings({
    required this.name,
    required this.clues,
    required this.color,
    required this.description,
  });

  static const Map<GameDifficulty, DifficultySettings> settings = {
    GameDifficulty.easy: DifficultySettings(
      name: 'Easy',
      clues: 35,
      color: Color(0xFF4CAF50),
      description: '35 clues - Perfect for beginners',
    ),
    GameDifficulty.medium: DifficultySettings(
      name: 'Medium',
      clues: 45,
      color: Color(0xFF2196F3),
      description: '45 clues - Good challenge',
    ),
    GameDifficulty.hard: DifficultySettings(
      name: 'Hard',
      clues: 55,
      color: Color(0xFFFF9800),
      description: '55 clues - For experienced players',
    ),
    GameDifficulty.expert: DifficultySettings(
      name: 'Expert',
      clues: 65,
      color: Color(0xFFF44336),
      description: '65 clues - Master level',
    ),
  };
}

// Sudoku Move representation
class SudokuMove {
  final int row;
  final int col;
  final int oldValue;
  final int newValue;
  final Set<int>? oldNotes;
  final Set<int>? newNotes;
  final DateTime timestamp;

  const SudokuMove({
    required this.row,
    required this.col,
    required this.oldValue,
    required this.newValue,
    this.oldNotes,
    this.newNotes,
    required this.timestamp,
  });

  SudokuMove get inverse => SudokuMove(
    row: row,
    col: col,
    oldValue: newValue,
    newValue: oldValue,
    oldNotes: newNotes,
    newNotes: oldNotes,
    timestamp: DateTime.now(),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SudokuMove &&
          runtimeType == other.runtimeType &&
          row == other.row &&
          col == other.col &&
          oldValue == other.oldValue &&
          newValue == other.newValue;

  @override
  int get hashCode => row.hashCode ^ col.hashCode ^ oldValue.hashCode ^ newValue.hashCode;
}

// Sudoku Hint
class SudokuHint {
  final int row;
  final int col;
  final int value;
  final HintType type;
  final String explanation;

  const SudokuHint({
    required this.row,
    required this.col,
    required this.value,
    required this.type,
    this.explanation = '',
  });

  factory SudokuHint.fromJson(Map<String, dynamic> json) {
    return SudokuHint(
      row: json['row'] ?? 0,
      col: json['col'] ?? 0,
      value: json['value'] ?? 0,
      type: HintType.values[json['type'] ?? 0],
      explanation: json['explanation'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'row': row,
      'col': col,
      'value': value,
      'type': type.index,
      'explanation': explanation,
    };
  }
}

// Notes Manager
class NotesManager {
  final Map<String, Set<int>> _notes = {};

  Set<int> getNotes(int row, int col) {
    String key = "$row,$col";
    return _notes[key] ?? {};
  }

  void toggleNote(int row, int col, int value) {
    String key = "$row,$col";
    if (!_notes.containsKey(key)) {
      _notes[key] = {};
    }

    if (_notes[key]!.contains(value)) {
      _notes[key]!.remove(value);
      if (_notes[key]!.isEmpty) {
        _notes.remove(key);
      }
    } else {
      _notes[key]!.add(value);
    }
  }

  void clearNotes(int row, int col) {
    _notes.remove("$row,$col");
  }

  void clearAllNotes() {
    _notes.clear();
  }

  void autoUpdateNotes(List<List<int>> board, int row, int col, int value) {
    // Remove notes that are no longer valid after placing a number
    
    // Update row
    for (int c = 0; c < 9; c++) {
      if (c != col) {
        String key = "$row,$c";
        _notes[key]?.remove(value);
        if (_notes[key]?.isEmpty == true) {
          _notes.remove(key);
        }
      }
    }

    // Update column
    for (int r = 0; r < 9; r++) {
      if (r != row) {
        String key = "$r,$col";
        _notes[key]?.remove(value);
        if (_notes[key]?.isEmpty == true) {
          _notes.remove(key);
        }
      }
    }

    // Update 3x3 box
    int boxRow = (row ~/ 3) * 3;
    int boxCol = (col ~/ 3) * 3;
    for (int r = boxRow; r < boxRow + 3; r++) {
      for (int c = boxCol; c < boxCol + 3; c++) {
        if (r != row || c != col) {
          String key = "$r,$c";
          _notes[key]?.remove(value);
          if (_notes[key]?.isEmpty == true) {
            _notes.remove(key);
          }
        }
      }
    }
  }

  Map<String, Set<int>> getAllNotes() {
    return Map.from(_notes);
  }

  void setAllNotes(Map<String, Set<int>> notes) {
    _notes.clear();
    _notes.addAll(notes);
  }
}

// Move History
class MoveHistory {
  final List<SudokuMove> _moves = [];
  int _currentIndex = -1;

  void addMove(SudokuMove move) {
    // Remove any moves after current index
    if (_currentIndex < _moves.length - 1) {
      _moves.removeRange(_currentIndex + 1, _moves.length);
    }
    
    _moves.add(move);
    _currentIndex++;
  }

  SudokuMove? undo() {
    if (_currentIndex >= 0) {
      return _moves[_currentIndex--];
    }
    return null;
  }

  SudokuMove? redo() {
    if (_currentIndex < _moves.length - 1) {
      return _moves[++_currentIndex];
    }
    return null;
  }

  bool get canUndo => _currentIndex >= 0;
  bool get canRedo => _currentIndex < _moves.length - 1;

  int get moveCount => _moves.length;

  void clear() {
    _moves.clear();
    _currentIndex = -1;
  }

  List<SudokuMove> get allMoves => List.unmodifiable(_moves);
}

// Game State
class SudokuGameState {
  List<List<int>> initialBoard;
  List<List<int>> currentBoard;
  List<List<int>> solutionBoard;
  List<List<bool>> isFixed;

  int selectedRow;
  int selectedCol;
  bool notesMode;

  Duration elapsedTime;
  bool isPaused;

  int errorsCount;
  int hintsUsed;
  int maxErrors;
  int maxHints;

  GameDifficulty difficulty;
  GameStatus status;

  NotesManager notesManager;
  MoveHistory moveHistory;

  SudokuGameState({
    required this.initialBoard,
    required this.currentBoard,
    required this.solutionBoard,
    required this.isFixed,
    this.selectedRow = -1,
    this.selectedCol = -1,
    this.notesMode = false,
    this.elapsedTime = Duration.zero,
    this.isPaused = false,
    this.errorsCount = 0,
    this.hintsUsed = 0,
    this.maxErrors = 3,
    this.maxHints = 5,
    required this.difficulty,
    this.status = GameStatus.setup,
    NotesManager? notesManager,
    MoveHistory? moveHistory,
  }) : notesManager = notesManager ?? NotesManager(),
       moveHistory = moveHistory ?? MoveHistory();

  factory SudokuGameState.newGame(GameDifficulty difficulty) {
    // Create empty boards - will be filled by service
    List<List<int>> emptyBoard = List.generate(9, (i) => List.filled(9, 0));
    List<List<bool>> emptyFixed = List.generate(9, (i) => List.filled(9, false));

    return SudokuGameState(
      initialBoard: emptyBoard,
      currentBoard: emptyBoard,
      solutionBoard: emptyBoard,
      isFixed: emptyFixed,
      difficulty: difficulty,
      status: GameStatus.setup,
    );
  }

  bool get isCompleted => status == GameStatus.completed;
  bool get hasSelectedCell => selectedRow >= 0 && selectedCol >= 0;
  
  int get selectedValue => hasSelectedCell ? currentBoard[selectedRow][selectedCol] : 0;
  bool get isSelectedCellFixed => hasSelectedCell ? isFixed[selectedRow][selectedCol] : false;

  // Check if board is complete
  bool isBoardComplete() {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (currentBoard[row][col] == 0) return false;
      }
    }
    return true;
  }

  // Get cell state for UI
  CellState getCellState(int row, int col) {
    if (row == selectedRow && col == selectedCol) {
      return CellState.selected;
    }
    
    if (selectedRow >= 0 && selectedCol >= 0) {
      // Highlight same row, column, or 3x3 box
      if (row == selectedRow || col == selectedCol ||
          (row ~/ 3 == selectedRow ~/ 3 && col ~/ 3 == selectedCol ~/ 3)) {
        return CellState.highlighted;
      }
    }

    if (currentBoard[row][col] != 0) {
      if (isFixed[row][col]) {
        return CellState.given;
      } else {
        // Check for errors
        if (_hasConflict(row, col)) {
          return CellState.error;
        }
        return CellState.userInput;
      }
    }

    return CellState.empty;
  }

  bool _hasConflict(int row, int col) {
    int value = currentBoard[row][col];
    if (value == 0) return false;

    // Check row
    for (int c = 0; c < 9; c++) {
      if (c != col && currentBoard[row][c] == value) return true;
    }

    // Check column
    for (int r = 0; r < 9; r++) {
      if (r != row && currentBoard[r][col] == value) return true;
    }

    // Check 3x3 box
    int boxRow = (row ~/ 3) * 3;
    int boxCol = (col ~/ 3) * 3;
    for (int r = boxRow; r < boxRow + 3; r++) {
      for (int c = boxCol; c < boxCol + 3; c++) {
        if ((r != row || c != col) && currentBoard[r][c] == value) return true;
      }
    }

    return false;
  }

  // Deep copy for state management
  SudokuGameState copyWith({
    List<List<int>>? initialBoard,
    List<List<int>>? currentBoard,
    List<List<int>>? solutionBoard,
    List<List<bool>>? isFixed,
    int? selectedRow,
    int? selectedCol,
    bool? notesMode,
    Duration? elapsedTime,
    bool? isPaused,
    int? errorsCount,
    int? hintsUsed,
    GameDifficulty? difficulty,
    GameStatus? status,
  }) {
    return SudokuGameState(
      initialBoard: initialBoard ?? _deepCopyBoard(this.initialBoard),
      currentBoard: currentBoard ?? _deepCopyBoard(this.currentBoard),
      solutionBoard: solutionBoard ?? _deepCopyBoard(this.solutionBoard),
      isFixed: isFixed ?? _deepCopyFixed(this.isFixed),
      selectedRow: selectedRow ?? this.selectedRow,
      selectedCol: selectedCol ?? this.selectedCol,
      notesMode: notesMode ?? this.notesMode,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      isPaused: isPaused ?? this.isPaused,
      errorsCount: errorsCount ?? this.errorsCount,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      difficulty: difficulty ?? this.difficulty,
      status: status ?? this.status,
      notesManager: notesManager,
      moveHistory: moveHistory,
    );
  }

  List<List<int>> _deepCopyBoard(List<List<int>> board) {
    return board.map((row) => List<int>.from(row)).toList();
  }

  List<List<bool>> _deepCopyFixed(List<List<bool>> fixed) {
    return fixed.map((row) => List<bool>.from(row)).toList();
  }
}

// Statistics
class SudokuStats {
  final Map<GameDifficulty, Duration> bestTimes;
  final Map<GameDifficulty, int> gamesPlayed;
  final Map<GameDifficulty, int> gamesCompleted;
  final int totalMoves;
  final Duration totalPlayTime;
  final int totalHintsUsed;

  const SudokuStats({
    this.bestTimes = const {},
    this.gamesPlayed = const {},
    this.gamesCompleted = const {},
    this.totalMoves = 0,
    this.totalPlayTime = Duration.zero,
    this.totalHintsUsed = 0,
  });

  double getCompletionRate(GameDifficulty difficulty) {
    int played = gamesPlayed[difficulty] ?? 0;
    int completed = gamesCompleted[difficulty] ?? 0;
    return played > 0 ? completed / played : 0.0;
  }

  String formatTime(Duration? duration) {
    if (duration == null) return '--:--';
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

  factory SudokuStats.fromJson(Map<String, dynamic> json) {
    Map<GameDifficulty, Duration> bestTimes = {};
    Map<GameDifficulty, int> gamesPlayed = {};
    Map<GameDifficulty, int> gamesCompleted = {};

    if (json['bestTimes'] != null) {
      Map<String, dynamic> times = json['bestTimes'];
      for (var entry in times.entries) {
        int difficultyIndex = int.parse(entry.key);
        if (difficultyIndex < GameDifficulty.values.length) {
          bestTimes[GameDifficulty.values[difficultyIndex]] = 
              Duration(seconds: entry.value);
        }
      }
    }

    if (json['gamesPlayed'] != null) {
      Map<String, dynamic> played = json['gamesPlayed'];
      for (var entry in played.entries) {
        int difficultyIndex = int.parse(entry.key);
        if (difficultyIndex < GameDifficulty.values.length) {
          gamesPlayed[GameDifficulty.values[difficultyIndex]] = entry.value;
        }
      }
    }

    if (json['gamesCompleted'] != null) {
      Map<String, dynamic> completed = json['gamesCompleted'];
      for (var entry in completed.entries) {
        int difficultyIndex = int.parse(entry.key);
        if (difficultyIndex < GameDifficulty.values.length) {
          gamesCompleted[GameDifficulty.values[difficultyIndex]] = entry.value;
        }
      }
    }

    return SudokuStats(
      bestTimes: bestTimes,
      gamesPlayed: gamesPlayed,
      gamesCompleted: gamesCompleted,
      totalMoves: json['totalMoves'] ?? 0,
      totalPlayTime: Duration(seconds: json['totalPlayTime'] ?? 0),
      totalHintsUsed: json['totalHintsUsed'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    Map<String, int> bestTimesJson = {};
    for (var entry in bestTimes.entries) {
      bestTimesJson[entry.key.index.toString()] = entry.value.inSeconds;
    }

    Map<String, int> gamesPlayedJson = {};
    for (var entry in gamesPlayed.entries) {
      gamesPlayedJson[entry.key.index.toString()] = entry.value;
    }

    Map<String, int> gamesCompletedJson = {};
    for (var entry in gamesCompleted.entries) {
      gamesCompletedJson[entry.key.index.toString()] = entry.value;
    }

    return {
      'bestTimes': bestTimesJson,
      'gamesPlayed': gamesPlayedJson,
      'gamesCompleted': gamesCompletedJson,
      'totalMoves': totalMoves,
      'totalPlayTime': totalPlayTime.inSeconds,
      'totalHintsUsed': totalHintsUsed,
    };
  }
}

// API Response Models
class SudokuGame {
  final String id;
  final List<List<int>> initialBoard;
  final List<List<int>> currentBoard;
  final List<List<int>> solutionBoard;
  final GameDifficulty difficulty;
  final GameStatus status;
  final Duration elapsedTime;
  final int errorsCount;
  final int hintsUsed;

  const SudokuGame({
    required this.id,
    required this.initialBoard,
    required this.currentBoard,
    required this.solutionBoard,
    required this.difficulty,
    required this.status,
    required this.elapsedTime,
    required this.errorsCount,
    required this.hintsUsed,
  });

  factory SudokuGame.fromJson(Map<String, dynamic> json) {
    List<List<int>> parseBoard(List<dynamic> boardData) {
      return boardData.map((row) => 
          (row as List<dynamic>).map((cell) => cell as int).toList()
      ).toList();
    }

    return SudokuGame(
      id: json['id'] ?? '',
      initialBoard: parseBoard(json['initialBoard'] ?? []),
      currentBoard: parseBoard(json['currentBoard'] ?? []),
      solutionBoard: parseBoard(json['solutionBoard'] ?? []),
      difficulty: GameDifficulty.values[json['difficulty'] ?? 0],
      status: GameStatus.values[json['status'] ?? 0],
      elapsedTime: Duration(seconds: json['elapsedTime'] ?? 0),
      errorsCount: json['errorsCount'] ?? 0,
      hintsUsed: json['hintsUsed'] ?? 0,
    );
  }
}

class SudokuMoveResponse {
  final bool isValid;
  final bool isCorrect;
  final List<List<int>> newBoard;
  final bool isCompleted;
  final String message;

  const SudokuMoveResponse({
    required this.isValid,
    required this.isCorrect,
    required this.newBoard,
    required this.isCompleted,
    this.message = '',
  });

  factory SudokuMoveResponse.fromJson(Map<String, dynamic> json) {
    List<List<int>> parseBoard(List<dynamic> boardData) {
      return boardData.map((row) => 
          (row as List<dynamic>).map((cell) => cell as int).toList()
      ).toList();
    }

    return SudokuMoveResponse(
      isValid: json['isValid'] ?? false,
      isCorrect: json['isCorrect'] ?? false,
      newBoard: parseBoard(json['board'] ?? []),
      isCompleted: json['isCompleted'] ?? false,
      message: json['message'] ?? '',
    );
  }
}
