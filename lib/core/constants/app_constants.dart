import '../config/environment.dart';

class AppConstants {
  // API Configuration - Using ngrok for public access
  // IMPORTANT: Update ngrokUrl in environment.dart with your actual ngrok URL
  // Example: https://abc123.ngrok.io (from ngrok http 5248)
  static String get baseUrl => Environment.apiBaseUrl; // Dynamic ngrok URL
  static const String fallbackUrl = 'https://jsonplaceholder.typicode.com'; // Demo fallback
  static const String apiVersion = '/api';
  
  // Endpoints
  static const String authEndpoint = '$apiVersion/auth';
  static const String gamesEndpoint = '$apiVersion/games';
  static const String socialEndpoint = '$apiVersion/social';
  static const String battleshipEndpoint = '$apiVersion/battleship';
  
  // SignalR
  static const String signalRHub = '/hubs/realtime';
  
  // Storage Keys
  static const String tokenKey = 'jwt_token';
  static const String userKey = 'user_data';
  static const String settingsKey = 'app_settings';
  
  // Game Types
  static const int battleshipGame = 1;
  static const int sudokuGame = 2;
  static const int rubikGame = 3;
  static const int game2048 = 4;
  
  // Difficulties
  static const int easyDifficulty = 1;
  static const int mediumDifficulty = 2;
  static const int hardDifficulty = 3;
  static const int expertDifficulty = 4;
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 300);
  static const Duration mediumAnimation = Duration(milliseconds: 500);
  static const Duration longAnimation = Duration(milliseconds: 800);
  
  // UI Constants
  static const double borderRadius = 16.0;
  static const double cardElevation = 8.0;
  static const double iconSize = 24.0;
  static const double buttonHeight = 56.0;
}
