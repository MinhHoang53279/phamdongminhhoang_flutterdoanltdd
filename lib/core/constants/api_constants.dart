class ApiConstants {
  // Base URLs - Change these to your actual API endpoints
  static const String baseUrl = 'http://localhost:5248';
  static const String ngrokUrl = 'https://drippy-unmechanistic-mariel.ngrok-free.dev';
  
  // Use ngrok for testing with real device
  static String get apiBaseUrl => ngrokUrl;
  
  // Headers for ngrok
  static Map<String, String> get defaultHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'ngrok-skip-browser-warning': 'true',
  };
  static String get wsBaseUrl => '$apiBaseUrl/hubs/realtime';
  
  // API Endpoints
  static const String login = '/api/auth/login';
  static const String register = '/api/auth/register';
  static const String profile = '/api/auth/profile';
  static const String changePassword = '/api/auth/change-password';
  static const String forgotPassword = '/api/auth/forgot-password';
  static const String resetPassword = '/api/auth/reset-password';

  // Settings endpoints
  static const String settingsSync = '/api/settings/sync';
  static const String settingsGet = '/api/settings';
  static const String settingsUpdate = '/api/settings';
  static const String settingsReset = '/api/settings/reset';
  
  // ✅ Profile & Stats endpoints
  static const String userStats = '/api/user/stats'; // GET overall stats
  static const String userAchievements = '/api/user/achievements'; // GET achievements
  static const String userGameHistory = '/api/user/games/history'; // GET game history
  
  // ✅ Game Progress & Continue endpoints
  static const String gameProgress = '/api/games/progress'; // GET all active games
  static String gameProgressById(int gameId) => '/api/games/$gameId/progress'; // GET specific game progress
  static String gameSave(int gameId) => '/api/games/$gameId/save'; // PUT save game state
  static String gameResume(int gameId) => '/api/games/$gameId/resume'; // POST resume game
  static String gameQuit(int gameId) => '/api/games/$gameId/quit'; // POST quit/abandon game
  
  // Battleship
  static const String battleshipStart = '/api/battleship/start';
  static const String battleshipSubmit = '/api/battleship/submit';
  static const String battleshipLeaderboard = '/api/battleship/leaderboard';
  static const String battleshipStats = '/api/battleship/stats';
  static const String battleshipHistory = '/api/battleship/history';
  
  // Sudoku
  static const String sudokuCreate = '/api/games/sudoku/create';
  static const String sudokuGame = '/api/games/sudoku';
  static const String sudokuMove = '/api/games/sudoku/move';
  static const String sudokuHint = '/api/games/sudoku/hint';
  
  // Rubik
  static const String rubikCreate = '/api/games/rubik/create';
  static const String rubikMove = '/api/games/rubik/move';
  static const String rubikHint = '/api/games/rubik/hint';
  
  // 2048
  static const String game2048Create = '/api/games/2048/create';
  static const String game2048Move = '/api/games/2048/move';
  static const String game2048Undo = '/api/games/2048/undo';
  
  // Social
  static const String searchUsers = '/api/social/users/search';
  static const String friendRequest = '/api/social/friends/request';
  static const String friendRequests = '/api/social/friends/requests'; // GET received requests
  static const String friends = '/api/social/friends';
  static const String acceptFriend = '/api/social/friends/accept';
  static const String rejectFriend = '/api/social/friends/reject'; // Backend uses 'reject'
  static const String declineFriend = '/api/social/friends/decline'; // Alias
  static const String sendMessage = '/api/social/chat/send';
  static String chatHistory(int friendId) => '/api/social/chat/$friendId/history';
  static const String conversations = '/api/social/chat/conversations';
  static const String markMessagesRead = '/api/social/chat/mark-read';
  static const String unreadCount = '/api/social/chat/unread-count';
  static String deleteMessage(int messageId) => '/api/social/chat/message/$messageId';
  
  // Common
  static const String leaderboard = '/api/games/leaderboard';
  static const String submitScore = '/api/games/submit-score';
}

// Enums
enum GameType { battleship, sudoku, rubik, game2048 }

enum GameDifficulty { easy, medium, hard, expert }

enum GameStatus { waiting, inProgress, completed, cancelled }

enum MessageType { text, image, file, system }

enum MoveDirection { up, down, left, right }

extension GameTypeExtension on GameType {
  int get value {
    switch (this) {
      case GameType.battleship:
        return 1;
      case GameType.sudoku:
        return 2;
      case GameType.rubik:
        return 3;
      case GameType.game2048:
        return 4;
    }
  }
  
  String get displayName {
    switch (this) {
      case GameType.battleship:
        return 'Battleship';
      case GameType.sudoku:
        return 'Sudoku';
      case GameType.rubik:
        return 'Rubik Cube';
      case GameType.game2048:
        return '2048';
    }
  }
  
  String get icon {
    switch (this) {
      case GameType.battleship:
        return '⚓';
      case GameType.sudoku:
        return '🧩';
      case GameType.rubik:
        return '🎲';
      case GameType.game2048:
        return '🎯';
    }
  }
}

extension GameDifficultyExtension on GameDifficulty {
  int get value {
    switch (this) {
      case GameDifficulty.easy:
        return 1;
      case GameDifficulty.medium:
        return 2;
      case GameDifficulty.hard:
        return 3;
      case GameDifficulty.expert:
        return 4;
    }
  }
  
  String get displayName {
    switch (this) {
      case GameDifficulty.easy:
        return 'Easy';
      case GameDifficulty.medium:
        return 'Medium';
      case GameDifficulty.hard:
        return 'Hard';
      case GameDifficulty.expert:
        return 'Expert';
    }
  }
}
