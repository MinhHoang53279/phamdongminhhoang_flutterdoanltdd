class Environment {
  // 🌐 NGROK Configuration
  // IMPORTANT: Update this with your actual ngrok URL before testing!
  
  static const bool isDevelopment = true;
  static const bool useNgrok = true; // Set to true for ngrok, false for local IP
  
  // 🔗 NGROK URLs (Update these with your actual ngrok URLs)
  static const String ngrokUrl = 'https://drippy-unmechanistic-mariel.ngrok-free.dev'; // ✅ Updated!
  static const String localUrl = 'http://192.168.1.100:5248'; // Fallback local IP
  
  // 📍 Current API Base URL
  static String get apiBaseUrl {
    if (useNgrok) {
      return ngrokUrl; // Clean ngrok URL without port
    }
    return localUrl;
  }
  
  // 🔌 SignalR Hub URL (clean construction)
  static String get signalrUrl {
    return '$apiBaseUrl/hubs/realtime'; // No port issues
  }
  
  // ✅ Validate configuration
  static bool get isValidConfiguration {
    if (useNgrok && !ngrokUrl.startsWith('https://')) {
      return false;
    }
    if (useNgrok && ngrokUrl.contains(':0')) {
      return false; // Invalid port
    }
    return true;
  }
  
  // 🔍 Connection Status
  static void logConnectionInfo() {
    print('🌐 Environment Configuration:');
    print('   - Development Mode: $isDevelopment');
    print('   - Using ngrok: $useNgrok');
    print('   - API Base URL: $apiBaseUrl');
    print('   - Expected Endpoints:');
    print('     • Login: $apiBaseUrl/api/auth/login');
    print('     • Register: $apiBaseUrl/api/auth/register');
    print('     • Games: $apiBaseUrl/api/games/*');
    print('');
    print('🚨 REMINDER: Update ngrokUrl with your actual ngrok URL!');
    print('   Example: https://abc123.ngrok.io');
  }
  
  // 🛠️ Quick Setup Instructions
  static void printSetupInstructions() {
    print('');
    print('🔧 NGROK SETUP INSTRUCTIONS:');
    print('1. Start your backend API on localhost:5248');
    print('2. Run: ngrok http 5248');
    print('3. Copy the HTTPS URL (e.g., https://abc123.ngrok.io)');
    print('4. Update ngrokUrl in environment.dart');
    print('5. Run: flutter run');
    print('');
  }
  
  // 🧪 Test Connection
  static Map<String, String> get testEndpoints => {
    'Health Check': '$apiBaseUrl/api/health',
    'Login': '$apiBaseUrl/api/auth/login',
    'Register': '$apiBaseUrl/api/auth/register',
    'Sudoku': '$apiBaseUrl/api/games/sudoku/create',
    'Battleship': '$apiBaseUrl/api/games/battleship/create',
  };
}
