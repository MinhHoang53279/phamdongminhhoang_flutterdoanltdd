/// Model để lưu kết quả game chưa sync lên server
class PendingGameResult {
  final String id;              // UUID local
  final String gameType;        // "2048", "sudoku", "rubik", "battleship"
  final bool isWin;             // Win or Loss
  final int score;              // Điểm số (nếu có)
  final int timeSeconds;        // Thời gian chơi (giây)
  final int moves;              // Số nước đi
  final int errors;             // Số lỗi (sudoku)
  final int hintsUsed;          // Số hints dùng
  final String difficulty;      // "easy", "medium", "hard", "expert"
  final DateTime timestamp;     // Khi nào chơi
  final bool isSynced;          // Đã sync lên server chưa?

  PendingGameResult({
    required this.id,
    required this.gameType,
    required this.isWin,
    required this.score,
    required this.timeSeconds,
    this.moves = 0,
    this.errors = 0,
    this.hintsUsed = 0,
    this.difficulty = 'medium',
    required this.timestamp,
    this.isSynced = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'gameType': gameType,
    'isWin': isWin,
    'score': score,
    'timeSeconds': timeSeconds,
    'moves': moves,
    'errors': errors,
    'hintsUsed': hintsUsed,
    'difficulty': difficulty,
    'timestamp': timestamp.toIso8601String(),
    'isSynced': isSynced,
  };

  factory PendingGameResult.fromJson(Map<String, dynamic> json) {
    return PendingGameResult(
      id: json['id'] as String,
      gameType: json['gameType'] as String,
      isWin: json['isWin'] as bool,
      score: json['score'] as int? ?? 0,
      timeSeconds: json['timeSeconds'] as int,
      moves: json['moves'] as int? ?? 0,
      errors: json['errors'] as int? ?? 0,
      hintsUsed: json['hintsUsed'] as int? ?? 0,
      difficulty: json['difficulty'] as String? ?? 'medium',
      timestamp: DateTime.parse(json['timestamp'] as String),
      isSynced: json['isSynced'] as bool? ?? false,
    );
  }

  PendingGameResult copyWith({
    String? id,
    String? gameType,
    bool? isWin,
    int? score,
    int? timeSeconds,
    int? moves,
    int? errors,
    int? hintsUsed,
    String? difficulty,
    DateTime? timestamp,
    bool? isSynced,
  }) {
    return PendingGameResult(
      id: id ?? this.id,
      gameType: gameType ?? this.gameType,
      isWin: isWin ?? this.isWin,
      score: score ?? this.score,
      timeSeconds: timeSeconds ?? this.timeSeconds,
      moves: moves ?? this.moves,
      errors: errors ?? this.errors,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      difficulty: difficulty ?? this.difficulty,
      timestamp: timestamp ?? this.timestamp,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  @override
  String toString() {
    return 'PendingGameResult(id: $id, gameType: $gameType, isWin: $isWin, score: $score, time: $timeSeconds, timestamp: $timestamp, isSynced: $isSynced)';
  }
}

