import 'package:signalr_netcore/signalr_client.dart';
import 'package:flutter/foundation.dart';
import '../core/config/environment.dart';
import '../core/constants/app_constants.dart';
import 'network_service.dart';

/// 🎮 Battleship Online Multiplayer Service với SignalR
class BattleshipRealtimeService extends ChangeNotifier {
  static final BattleshipRealtimeService _instance = BattleshipRealtimeService._internal();
  factory BattleshipRealtimeService() => _instance;
  BattleshipRealtimeService._internal();

  HubConnection? _hubConnection;
  final NetworkService _networkService = NetworkService.instance;
  
  // Connection state
  bool get isConnected => _hubConnection?.state == HubConnectionState.Connected;
  String? currentRoomId;
  String? opponentId;
  String? opponentUsername;
  
  // Game state callbacks
  Function(Map<String, dynamic>)? onGameStarted;
  Function(Map<String, dynamic>)? onOpponentMove;
  Function(Map<String, dynamic>)? onGameEnded;
  Function(String)? onOpponentJoined;
  Function(String)? onOpponentLeft;
  Function(String)? onChatMessage;
  Function(String)? onError;

  /// Initialize SignalR connection
  Future<void> connect() async {
    if (isConnected) {
      debugPrint('✅ Already connected to SignalR');
      return;
    }

    try {
      final token = await _networkService.getAuthToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      // ✅ Clean URL construction (no port issues)
      final baseUrl = Environment.apiBaseUrl;
      final hubPath = AppConstants.signalRHub;
      
      // ✅ FIX: Ensure no port is added by SignalR client
      String hubUrl = '$baseUrl$hubPath';
      
      // Remove any existing port if present
      if (hubUrl.contains(':0')) {
        hubUrl = hubUrl.replaceAll(':0', '');
      }
      
      // Ensure clean URL format
      final uri = Uri.parse(hubUrl);
      hubUrl = '${uri.scheme}://${uri.host}${uri.path}';
      
      debugPrint('🔧 [SignalR] URL Processing:');
      debugPrint('   - Original: $baseUrl$hubPath');
      debugPrint('   - Cleaned: $hubUrl');
      
      debugPrint('🔌 SignalR Connection Details:');
      debugPrint('   - Base URL: $baseUrl');
      debugPrint('   - Hub Path: $hubPath');
      debugPrint('   - Full URL: $hubUrl');
      debugPrint('   - Environment.useNgrok: ${Environment.useNgrok}');
      debugPrint('   - Environment.ngrokUrl: ${Environment.ngrokUrl}');
      
      // Validate URL format
      if (hubUrl.contains(':0')) {
        debugPrint('❌ CRITICAL: URL contains :0 port!');
        debugPrint('   - Raw baseUrl: $baseUrl');
        debugPrint('   - Raw hubPath: $hubPath');
        throw Exception('Invalid SignalR URL with port :0 - $hubUrl');
      }
      
      // Additional validation
      if (!hubUrl.startsWith('https://') && !hubUrl.startsWith('http://')) {
        throw Exception('Invalid SignalR URL format - $hubUrl');
      }

      _hubConnection = HubConnectionBuilder()
          .withUrl(
            hubUrl,
            options: HttpConnectionOptions(
              accessTokenFactory: () async => token,
              skipNegotiation: true,
              transport: HttpTransportType.WebSockets,
              // Note: signalr_netcore doesn't support custom headers in HttpConnectionOptions
              // The ngrok header is already set in Dio interceptor in network_service.dart
            ),
          )
          .withAutomaticReconnect(retryDelays: [0, 2000, 5000, 10000])
          .build();

      _setupEventHandlers();

      await _hubConnection!.start();
      debugPrint('✅ Connected to SignalR Hub');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ SignalR connection error: $e');
      onError?.call('Failed to connect: $e');
      rethrow;
    }
  }

  /// Setup event handlers
  void _setupEventHandlers() {
    // Game started
    _hubConnection!.on('GameStarted', (args) {
      debugPrint('🎮 Game Started: $args');
      final data = args?[0] as Map<String, dynamic>?;
      if (data != null) {
        onGameStarted?.call(data);
      }
    });

    // Opponent joined
    _hubConnection!.on('OpponentJoined', (args) {
      final username = args?[0] as String?;
      debugPrint('👤 Opponent joined: $username');
      if (username != null) {
        opponentUsername = username;
        onOpponentJoined?.call(username);
        notifyListeners();
      }
    });

    // Opponent move
    _hubConnection!.on('OpponentMove', (args) {
      debugPrint('🎯 Opponent move received: $args');
      final data = args?[0] as Map<String, dynamic>?;
      if (data != null) {
        onOpponentMove?.call(data);
      }
    });

    // Opponent left
    _hubConnection!.on('OpponentLeft', (args) {
      final message = args?[0] as String?;
      debugPrint('👋 Opponent left: $message');
      if (message != null) {
        onOpponentLeft?.call(message);
      }
    });

    // Game ended
    _hubConnection!.on('GameEnded', (args) {
      debugPrint('🏁 Game ended: $args');
      final data = args?[0] as Map<String, dynamic>?;
      if (data != null) {
        onGameEnded?.call(data);
      }
    });

    // Chat message
    _hubConnection!.on('ChatMessage', (args) {
      final message = args?[0] as String?;
      debugPrint('💬 Chat: $message');
      if (message != null) {
        onChatMessage?.call(message);
      }
    });

    // Error
    _hubConnection!.on('Error', (args) {
      final error = args?[0] as String?;
      debugPrint('⚠️ Server error: $error');
      if (error != null) {
        onError?.call(error);
      }
    });

    // Reconnecting
    _hubConnection!.onreconnecting(({error}) {
      debugPrint('🔄 Reconnecting... Error: $error');
      notifyListeners();
    });

    // Reconnected
    _hubConnection!.onreconnected(({connectionId}) {
      debugPrint('✅ Reconnected! Connection ID: $connectionId');
      notifyListeners();
    });

    // Closed
    _hubConnection!.onclose(({error}) {
      debugPrint('❌ Connection closed. Error: $error');
      currentRoomId = null;
      opponentId = null;
      opponentUsername = null;
      notifyListeners();
    });
  }

  /// Create a new game room
  Future<String> createRoom({
    required Map<String, dynamic> gameConfig,
  }) async {
    if (!isConnected) {
      await connect();
    }

    try {
      debugPrint('🏗️ Creating room with config: $gameConfig');
      final result = await _hubConnection!.invoke(
        'CreateRoom',
        args: <Object>[gameConfig],
      );
      final roomId = result as String;

      currentRoomId = roomId;
      debugPrint('✅ Room created: $roomId');
      notifyListeners();
      return roomId;
    } catch (e) {
      debugPrint('❌ Failed to create room: $e');
      onError?.call('Failed to create room: $e');
      rethrow;
    }
  }

  /// Join an existing room
  Future<void> joinRoom(String roomId) async {
    if (!isConnected) {
      await connect();
    }

    try {
      debugPrint('🚪 Joining room: $roomId');
      
      // IMPORTANT: Only set currentRoomId AFTER successful join
      await _hubConnection!.invoke(
        'JoinRoom',
        args: <Object>[roomId],
      );

      // If we reach here, join was successful
      currentRoomId = roomId;
      debugPrint('✅ Joined room successfully: $roomId');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Failed to join room: $e');
      // Don't set currentRoomId if join failed!
      currentRoomId = null;
      onError?.call('Không thể vào phòng: $e');
      rethrow;
    }
  }

  /// Send move to opponent
  Future<void> sendMove({
    required int row,
    required int col,
    String? moveType, // 'attack', 'skill'
    Map<String, dynamic>? additionalData,
  }) async {
    if (!isConnected || currentRoomId == null) {
      throw Exception('Not connected to a game room');
    }

    try {
      final moveData = {
        'row': row,
        'col': col,
        'moveType': moveType ?? 'attack',
        'timestamp': DateTime.now().toIso8601String(),
        ...?additionalData,
      };

      debugPrint('📤 Sending move: $moveData');
      await _hubConnection!.invoke(
        'SendMove',
        args: <Object>[currentRoomId!, moveData],
      );
    } catch (e) {
      debugPrint('❌ Failed to send move: $e');
      onError?.call('Failed to send move: $e');
      rethrow;
    }
  }

  /// Send chat message
  Future<void> sendChatMessage(String message) async {
    if (!isConnected || currentRoomId == null) return;

    try {
      await _hubConnection!.invoke(
        'SendChatMessage',
        args: <Object>[currentRoomId!, message],
      );
    } catch (e) {
      debugPrint('❌ Failed to send chat: $e');
    }
  }

  /// Leave current room
  Future<void> leaveRoom() async {
    if (!isConnected || currentRoomId == null) return;

    try {
      debugPrint('👋 Leaving room: $currentRoomId');
      await _hubConnection!.invoke(
        'LeaveRoom',
        args: <Object>[currentRoomId!],
      );

      currentRoomId = null;
      opponentId = null;
      opponentUsername = null;
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Failed to leave room: $e');
    }
  }

  /// Disconnect from SignalR
  Future<void> disconnect() async {
    if (_hubConnection != null) {
      await leaveRoom();
      await _hubConnection!.stop();
      _hubConnection = null;
      debugPrint('🔌 Disconnected from SignalR');
      notifyListeners();
    }
  }

  /// 🧪 Test SignalR connection (for debugging)
  static Future<void> testConnection() async {
    try {
      final baseUrl = Environment.apiBaseUrl;
      final hubPath = AppConstants.signalRHub;
      final hubUrl = '$baseUrl$hubPath';
      
      print('🧪 Testing SignalR Connection:');
      print('   - Base URL: $baseUrl');
      print('   - Hub Path: $hubPath');
      print('   - Full URL: $hubUrl');
      
      // Validate URL format
      if (hubUrl.contains(':0')) {
        print('❌ INVALID URL: Contains port :0');
        return;
      }
      
      if (!hubUrl.startsWith('https://') && !hubUrl.startsWith('http://')) {
        print('❌ INVALID URL: Missing protocol');
        return;
      }
      
      print('✅ URL format is valid');
      print('🔌 Ready to connect to SignalR Hub');
    } catch (e) {
      print('❌ Connection test failed: $e');
    }
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}

