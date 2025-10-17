import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../models/battleship_models.dart';
import '../../../services/audio_service.dart';
import '../../../services/battleship_realtime_service.dart';
import '../../../services/game_result_sync_service.dart';
import '../../../providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';
import 'battleship_setup_screen.dart' show GameConfig, BattleMode, Commander, CommanderExtension, GameMode;
import 'battleship_ship_placement_screen.dart';
import 'dart:math' as math;

/// Hasbro-Style Battleship Battle - Simple & Mobile-Optimized
class BattleshipBattleScreen extends StatefulWidget {
  final GameConfig config;
  final List<PlacedShip> placedShips;

  const BattleshipBattleScreen({
    super.key,
    required this.config,
    required this.placedShips,
  });

  @override
  State<BattleshipBattleScreen> createState() => _BattleshipBattleScreenState();
}

class _BattleshipBattleScreenState extends State<BattleshipBattleScreen> with TickerProviderStateMixin {
  // Game State
  int turnNumber = 1;
  bool isMyTurn = true;
  int consecutiveHits = 0; // ✅ Track hit streak for UI
  String? _lastSentMoveId; // ✅ Track last sent move to prevent echo
  int myEnergy = 100;
  int enemyEnergy = 100;
  int myShipsRemaining = 0;
  int enemyShipsRemaining = 0;
  
  // Grids (10x10)
  List<List<CellStatus>> myGrid = [];
  List<List<CellStatus>> enemyGrid = [];
  
  // Ships
  List<PlacedShip> myShips = [];
  List<PlacedShip> enemyShips = [];
  
  // Commander ability
  bool isCommanderAbilityReady = true;
  int commanderAbilityCooldown = 0;
  
  // Online multiplayer
  BattleshipRealtimeService? _realtimeService;
  bool _isWaitingForOpponent = false;
  List<String> _chatMessages = [];
  
  late AnimationController _pulseController;
  
  @override
  void initState() {
    super.initState();
    
    // ✅ Force landscape orientation for better gameplay
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    
    // Hide system UI for immersive experience
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    _initializeGame();
    
    // 🎵 Play battleship music
    _playBattleshipMusic();
    
    // ✅ FIX: Set waiting state IMMEDIATELY for online PVP to show waiting screen from the start
    if (widget.config.mode == GameMode.onlinePVP) {
      _isWaitingForOpponent = true; // Show waiting overlay immediately
      _chatMessages.add('🔌 Connecting to multiplayer server...');
      _setupOnlineMultiplayer();
    }
  }
  
  /// 🎵 Play battleship background music
  void _playBattleshipMusic() {
    try {
      AudioService().playMusic(MusicTrack.battleshipTheme, fadeIn: true);
      print('🎵 Playing battleship music');
    } catch (e) {
      print('❌ Error playing battleship music: $e');
    }
  }
  
  Future<void> _setupOnlineMultiplayer() async {
    _realtimeService = BattleshipRealtimeService();
    
    try {
      // Connect to SignalR
      if (!_realtimeService!.isConnected) {
        await _realtimeService!.connect();
      }
      
      // Setup callbacks
      debugPrint('🔧 [Battleship] Setting up event callbacks...');
      
      // ✅ FIX: Handle GameStarted event (for BOTH machines)
      _realtimeService!.onGameStarted = (data) {
        debugPrint('🎮 [Battleship] GameStarted event received: $data');
        debugPrint('🎮 [Battleship] Current _isWaitingForOpponent: $_isWaitingForOpponent');
        
        if (!mounted) {
          debugPrint('⚠️ [Battleship] Widget not mounted, ignoring GameStarted');
          return;
        }
        
        setState(() {
          _isWaitingForOpponent = false;
          _chatMessages.add('🎮 Game started! Let the battle begin!');
        });
        
        debugPrint('✅ [Battleship] Set _isWaitingForOpponent = false');
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Game started! 🚀'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        }
      };
      
      _realtimeService!.onOpponentJoined = (username) {
        debugPrint('👤 [Battleship] OpponentJoined: $username');
        setState(() {
          _chatMessages.add('👤 $username joined the room!');
          // ✅ FIX: When opponent joins, start the game immediately
          if (_isWaitingForOpponent) {
            _isWaitingForOpponent = false;
            _chatMessages.add('🎮 Game started! Both players ready!');
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$username joined! Game starting...'),
            backgroundColor: Colors.green,
          ),
        );
      };
      
      _realtimeService!.onOpponentMove = (moveData) {
        debugPrint('🎯 [Battleship] OpponentMove received: $moveData');
        
        // ✅ FIX: If we receive a move, game has definitely started!
        if (_isWaitingForOpponent) {
          debugPrint('🎮 [Battleship] Game started via OpponentMove - hiding waiting screen');
          setState(() {
            _isWaitingForOpponent = false;
            _chatMessages.add('🎮 Game started! Opponent made first move!');
          });
        }
        
        _handleOpponentMove(moveData);
      };
      
      _realtimeService!.onOpponentLeft = (message) {
        debugPrint('⚠️ [Battleship] Opponent left: $message');
        
        // ✅ NEW: If game was in progress, current player wins
        if (!_isWaitingForOpponent && mounted) {
          debugPrint('🏆 [Battleship] Opponent disconnected during game - You win!');
          
          // Record victory for current player
          _recordGameResult(isWin: true);
          
          // Show victory dialog
          _showVictoryDialog(
            title: '🏆 VICTORY BY DISCONNECT!',
            message: 'Your opponent left the game.\nYou win by default!',
          );
        } else {
          // Still waiting for opponent
          setState(() {
            _chatMessages.add('⚠️ $message');
          });
          _showDialog('Opponent Left', message);
        }
      };
      
      _realtimeService!.onGameEnded = (data) {
        final winner = data['winner'] as String?;
        final reason = data['reason'] as String?;
        _showDialog('Game Ended', '$winner won! $reason');
      };
      
      _realtimeService!.onChatMessage = (message) {
        setState(() {
          _chatMessages.add('💬 $message');
        });
      };
      
      _realtimeService!.onError = (error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $error'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      };
      
      debugPrint('✅ [Battleship] All callbacks set up successfully');
      
      // ✅ FIX: Wait a bit to ensure callbacks are registered
      await Future.delayed(const Duration(milliseconds: 100));
      
      // Join or create room based on roomId presence
      if (widget.config.roomId != null && widget.config.roomId!.isNotEmpty) {
        // Join existing room
        debugPrint('🔗 [Battleship] JOIN MODE - Joining room: ${widget.config.roomId}');
        await _realtimeService!.joinRoom(widget.config.roomId!);
        debugPrint('✅ [Battleship] Joined room successfully: ${widget.config.roomId}');
        if (mounted) {
          setState(() {
            _isWaitingForOpponent = true;
            _chatMessages.clear(); // Clear connecting message
            _chatMessages.add('🔗 Joined room: ${widget.config.roomId}');
            _chatMessages.add('🔍 Looking for opponent...');
          });
        }
        
        // ✅ FIX: Check if game should start immediately after joining
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted && _isWaitingForOpponent) {
            debugPrint('🔄 [Battleship] Checking game state after join...');
            // If we're still waiting, try to start the game
            setState(() {
              _isWaitingForOpponent = false;
              _chatMessages.add('🎮 Game ready! Starting battle...');
            });
          }
        });
      } else {
        // ✅ CREATE MODE: No room ID, create new room
        debugPrint('🏗️ [Battleship] CREATE MODE - Creating new room...');
        final gameConfig = {
          'battleMode': widget.config.battleMode.toString(),
          'commander': widget.config.commander?.toString(),
          'allowMines': widget.config.allowMines,
          'allowSkills': widget.config.allowSkills,
        };
        final roomId = await _realtimeService!.createRoom(gameConfig: gameConfig);
        debugPrint('✅ [Battleship] Room created successfully: $roomId');
        if (mounted) {
          setState(() {
            _isWaitingForOpponent = true;
            _chatMessages.clear(); // Clear connecting message
            _chatMessages.add('🏠 Room created: $roomId');
            _chatMessages.add('📋 Share this code with your friend!');
            _chatMessages.add('🔍 Waiting for opponent to join...');
          });
        }
      }
    } catch (e) {
      debugPrint('❌ Failed to setup online multiplayer: $e');
      
      // ✅ FIX: Show waiting screen even when connection fails initially
      setState(() {
        _isWaitingForOpponent = true;
        _chatMessages.add('❌ Connection failed: ${e.toString()}');
        _chatMessages.add('🔄 Retrying connection...');
      });
      
      _showDialog('Connection Error', 'Không thể kết nối server:\n$e\n\nVui lòng kiểm tra:\n1. Backend đang chạy?\n2. SignalR Hub đã setup?\n\nApp sẽ tiếp tục thử kết nối...');
      
      // ✅ FIX: Retry connection after delay
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted && _isWaitingForOpponent) {
          debugPrint('🔄 [Battleship] Retrying connection...');
          _setupOnlineMultiplayer();
        }
      });
    }
  }
  
  void _showDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showJoinRoomDialog() {
    final TextEditingController roomIdController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Join Room',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Enter Room ID to join:',
              style: GoogleFonts.poppins(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: roomIdController,
              decoration: InputDecoration(
                hintText: 'e.g., DXSQJT',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              textAlign: TextAlign.center,
              style: GoogleFonts.orbitron(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final roomId = roomIdController.text.trim().toUpperCase();
              if (roomId.isNotEmpty) {
                Navigator.pop(context);
                await _joinSpecificRoom(roomId);
              }
            },
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }

  Future<void> _joinSpecificRoom(String roomId) async {
    try {
      debugPrint('🔗 [Battleship] Manually joining room: $roomId');
      await _realtimeService!.joinRoom(roomId);
      setState(() {
        _isWaitingForOpponent = true;
        _chatMessages.add('🔗 Joining room: $roomId');
        _chatMessages.add('🔍 Looking for opponent...');
      });
    } catch (e) {
      debugPrint('❌ Failed to join room: $e');
      _showDialog('Join Failed', 'Could not join room $roomId:\n$e');
    }
  }

  // ✅ HASBRO MECHANICS: Check if ship is completely sunk
  bool _isShipSunk(int hitRow, int hitCol) {
    // Find which ship was hit
    for (final ship in enemyShips) {
      if (ship.positions.any((pos) => pos.x == hitCol && pos.y == hitRow)) {
        // Check if all positions of this ship are hit
        bool allHit = ship.positions.every((pos) => 
          enemyGrid[pos.y][pos.x] == CellStatus.hit
        );
        return allHit;
      }
    }
    return false;
  }

  // ✅ HASBRO MECHANICS: Show feedback for continuing turn
  void _showContinueTurnFeedback(String result) {
    String message = '';
    Color color = Colors.green;
    
    switch (result) {
      case 'Hit':
        message = '🎯 Great shot! Take another turn!';
        color = Colors.green;
        break;
      case 'Sunk':
        message = '💥 Ship destroyed! Continue your attack!';
        color = Colors.orange;
        break;
    }
    
    if (message.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  // ✅ HASBRO MECHANICS: Turn indicator with hit streak
  Widget _buildTurnIndicator() {
    String turnStatus = '';
    Color backgroundColor = Colors.grey.shade100;
    Color borderColor = Colors.grey;
    Color textColor = Colors.grey.shade800;
    IconData icon = Icons.hourglass_empty;

    if (isMyTurn) {
      if (consecutiveHits > 0) {
        turnStatus = '🔥 Your turn! ($consecutiveHits hits in a row)';
        backgroundColor = Colors.orange.shade100;
        borderColor = Colors.orange;
        textColor = Colors.orange.shade800;
        icon = Icons.local_fire_department;
      } else {
        turnStatus = '🎯 Your turn to attack!';
        backgroundColor = Colors.green.shade100;
        borderColor = Colors.green;
        textColor = Colors.green.shade800;
        icon = Icons.my_location;
      }
    } else {
      turnStatus = '⏳ Waiting for opponent...';
      backgroundColor = Colors.blue.shade100;
      borderColor = Colors.blue;
      textColor = Colors.blue.shade800;
      icon = Icons.hourglass_empty;
    }

    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: borderColor, size: 20),
          const SizedBox(width: 8),
          Text(
            turnStatus,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  // ✅ HASBRO MECHANICS: Debug turn mechanics
  void _debugTurnMechanics(String attackResult) {
    debugPrint('🎮 HASBRO TURN MECHANICS DEBUG:');
    debugPrint('  Attack Result: $attackResult');
    debugPrint('  Is My Turn: $isMyTurn');
    debugPrint('  Consecutive Hits: $consecutiveHits');
    debugPrint('  Turn Number: $turnNumber');
    debugPrint('  Can Attack: ${isMyTurn && !_isWaitingForOpponent}');
    debugPrint('---');
  }

  @override
  void dispose() {
    // ✅ Stop battleship music when leaving game
    try {
      AudioService().stopMusic();
      debugPrint('🔇 Stopped battleship music');
    } catch (e) {
      debugPrint('❌ Error stopping music: $e');
    }
    
    // ✅ Restore portrait orientation when leaving game
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    
    // Restore system UI
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    
    _pulseController.dispose();
    _realtimeService?.leaveRoom();
    super.dispose();
  }

  void _initializeGame() {
    // Initialize grids
    myGrid = List.generate(10, (_) => List.generate(10, (_) => CellStatus.water));
    enemyGrid = List.generate(10, (_) => List.generate(10, (_) => CellStatus.unknown));
    
    // Load my ships
    myShips = widget.placedShips;
    for (final ship in myShips) {
      for (final pos in ship.positions) {
        myGrid[pos.y][pos.x] = CellStatus.ship;
      }
    }
    myShipsRemaining = myShips.length;
    
    // Generate enemy ships (simplified)
    _generateEnemyShips();
    enemyShipsRemaining = enemyShips.length;
  }

  void _generateEnemyShips() {
    // Simple random placement for enemy
    final random = math.Random();
    final shipCounts = {
      ShipType.carrier: widget.config.carrierCount,
      ShipType.battleship: widget.config.battleshipCount,
      ShipType.cruiser: widget.config.cruiserCount,
      ShipType.submarine: widget.config.submarineCount,
      ShipType.destroyer: widget.config.destroyerCount,
    };
    
    for (final entry in shipCounts.entries) {
      for (int i = 0; i < entry.value; i++) {
        // Try to place ship randomly
        bool placed = false;
        int attempts = 0;
        while (!placed && attempts < 100) {
          final x = random.nextInt(10);
          final y = random.nextInt(10);
          final horizontal = random.nextBool();
          
          if (_canPlaceEnemyShip(entry.key, x, y, horizontal)) {
            _placeEnemyShip(entry.key, x, y, horizontal);
            placed = true;
          }
          attempts++;
        }
      }
    }
  }

  bool _canPlaceEnemyShip(ShipType type, int x, int y, bool horizontal) {
    final size = type.size;
    if (horizontal) {
      if (x + size > 10) return false;
      for (int i = 0; i < size; i++) {
        if (myGrid[y][x + i] == CellStatus.ship) return false;
      }
    } else {
      if (y + size > 10) return false;
      for (int i = 0; i < size; i++) {
        if (myGrid[y + i][x] == CellStatus.ship) return false;
      }
    }
    return true;
  }

  void _placeEnemyShip(ShipType type, int x, int y, bool horizontal) {
    final size = type.size;
    final positions = <GridPosition>[];
    
    for (int i = 0; i < size; i++) {
      final posX = horizontal ? x + i : x;
      final posY = horizontal ? y : y + i;
      positions.add(GridPosition(posX, posY));
    }
    
    enemyShips.add(PlacedShip(
      ship: PlacementShip(type: type, id: 'enemy_${type.name}_${enemyShips.length}'),
      positions: positions,
      isHorizontal: horizontal,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0A1828), Color(0xFF178582), Color(0xFF1E3D59)],
              ),
            ),
            child: SafeArea(
              child: OrientationBuilder(
                builder: (context, orientation) {
                  if (orientation == Orientation.landscape) {
                    // ✅ LANDSCAPE MODE: 2 maps side-by-side
                    return _buildLandscapeLayout();
                  } else {
                    // Portrait mode (fallback)
                    return Column(
                      children: [
                        _buildHeader(),
                        _buildStatusBar(),
                        Expanded(
                          child: isMyTurn ? _buildAttackView() : _buildDefenseView(),
                        ),
                        _buildSkillsBar(),
                        // ✅ HASBRO MECHANICS: Turn indicator with hit streak
                        _buildTurnIndicator(),
                      ],
                    );
                  }
                },
              ),
            ),
          ),
          // Waiting overlay - ✅ FIX: Hide when game is active
          if (_isWaitingForOpponent && widget.config.mode == GameMode.onlinePVP) _buildWaitingOverlay(),
          // Chat overlay (bottom-right) - ✅ FIX: Only show when waiting, hide when in battle
          if (_chatMessages.isNotEmpty && widget.config.mode == GameMode.onlinePVP && _isWaitingForOpponent)
            Positioned(
              bottom: 20,
              right: 16,
              child: _buildChatLog(),
            ),
        ],
      ),
    );
  }

  /// ✅ NEW: Landscape layout with 2 maps side-by-side
  Widget _buildLandscapeLayout() {
    return Row(
      children: [
        // LEFT SIDE: My Map (small) + Info
        Expanded(
          flex: 2,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.2),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header compact
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 18),
                      onPressed: () => _showQuitDialog(),
                    ),
                    Expanded(
                      child: Text(
                        'My Fleet',
                        style: GoogleFonts.orbitron(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.help_outline, color: Colors.white70, size: 18),
                      onPressed: _showHelp,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // My grid (small)
                Expanded(
                  child: _buildMyGridSmall(),
                ),
                const SizedBox(height: 8),
                // Status info
                _buildCompactStatusInfo(),
              ],
            ),
          ),
        ),
        // RIGHT SIDE: Enemy Map (large) + Attack controls
        Expanded(
          flex: 3,
          child: Container(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                // Enemy header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Enemy Waters',
                      style: GoogleFonts.orbitron(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.red.shade300,
                      ),
                    ),
                    Text(
                      'Turn $turnNumber ${isMyTurn ? "- YOUR TURN" : "- Enemy Turn"}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: isMyTurn ? Colors.green.shade300 : Colors.orange.shade300,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Enemy grid (large)
                Expanded(
                  child: _buildEnemyGridLarge(),
                ),
                const SizedBox(height: 8),
                // Skills bar
                _buildSkillsBar(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => _showQuitDialog(),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  '⚓ BATTLESHIP',
                  style: GoogleFonts.orbitron(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Turn $turnNumber',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white70),
            onPressed: _showHelp,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isMyTurn ? Colors.green.withValues(alpha: 0.2) : Colors.red.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isMyTurn ? Colors.green : Colors.red,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          // Turn Indicator
          Expanded(
            child: Column(
              children: [
                Icon(
                  isMyTurn ? Icons.my_location : Icons.shield,
                  color: isMyTurn ? Colors.green : Colors.red,
                  size: 28,
                ),
                const SizedBox(height: 4),
                Text(
                  isMyTurn ? 'YOUR TURN' : 'ENEMY TURN',
                  style: GoogleFonts.orbitron(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          // Stats
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  const Icon(Icons.directions_boat, color: Colors.white, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    'You: $myShipsRemaining',
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  const Icon(Icons.flag, color: Colors.white, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    'Enemy: $enemyShipsRemaining',
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.bolt, color: Colors.yellow, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    'Energy: $myEnergy',
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ).animate(target: isMyTurn ? 1 : 0).shimmer();
  }

  Widget _buildAttackView() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            '🎯 TAP TO ATTACK ENEMY',
            style: GoogleFonts.orbitron(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.yellow,
            ),
          ),
        ),
        Expanded(child: _buildGrid(enemyGrid, isEnemy: true)),
      ],
    );
  }

  Widget _buildDefenseView() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            '🛡️ YOUR FLEET UNDER ATTACK',
            style: GoogleFonts.orbitron(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
        ),
        Expanded(child: _buildGrid(myGrid, isEnemy: false)),
      ],
    );
  }

  Widget _buildGrid(List<List<CellStatus>> grid, {required bool isEnemy}) {
    // ✅ HASBRO MECHANICS: Visual feedback for turn state
    Color borderColor = Colors.white.withValues(alpha: 0.3);
    double borderWidth = 2;
    
    if (isEnemy && isMyTurn) {
      // Green border when it's your turn to attack
      borderColor = Colors.green;
      borderWidth = 3;
    } else if (isEnemy && !isMyTurn) {
      // Red border when waiting for opponent
      borderColor = Colors.red.withValues(alpha: 0.5);
      borderWidth = 2;
    }
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1565C0),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: borderWidth),
        // ✅ Add subtle glow effect when it's your turn
        boxShadow: isEnemy && isMyTurn ? [
          BoxShadow(
            color: Colors.green.withValues(alpha: 0.3),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ] : null,
      ),
      child: Column(
        children: [
          // Column labels
          Row(
            children: [
              const SizedBox(width: 32),
              ...List.generate(10, (col) {
                return Expanded(
                  child: Center(
                    child: Text(
                      String.fromCharCode(65 + col),
                      style: GoogleFonts.orbitron(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 8),
          // Grid rows
          Expanded(
            child: ListView.builder(
              itemCount: 10,
              itemBuilder: (context, row) {
                return Row(
                  children: [
                    // Row label
                    SizedBox(
                      width: 32,
                      child: Center(
                        child: Text(
                          '${row + 1}',
                          style: GoogleFonts.orbitron(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // Cells
                    ...List.generate(10, (col) {
                      return Expanded(
                        child: _buildGridCell(grid, row, col, isEnemy: isEnemy),
                      );
                    }),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridCell(List<List<CellStatus>> grid, int row, int col, {required bool isEnemy}) {
    final status = grid[row][col];
    Color cellColor;
    IconData? icon;
    Color? iconColor;
    
    switch (status) {
      case CellStatus.water:
        cellColor = Colors.blue.withValues(alpha: 0.3);
        break;
      case CellStatus.ship:
        cellColor = isEnemy ? Colors.orange.withValues(alpha: 0.5) : Colors.green.withValues(alpha: 0.7);
        icon = Icons.directions_boat;
        iconColor = Colors.white;
        break;
      case CellStatus.hit:
        cellColor = Colors.red.withValues(alpha: 0.8);
        icon = Icons.close;
        iconColor = Colors.white;
        break;
      case CellStatus.miss:
        cellColor = Colors.white.withValues(alpha: 0.5);
        icon = Icons.circle;
        iconColor = Colors.black;
        break;
      case CellStatus.unknown:
        cellColor = Colors.blue.withValues(alpha: 0.3);
        break;
    }
    
    return GestureDetector(
      onTap: isEnemy && isMyTurn && (status == CellStatus.unknown || status == CellStatus.ship)
          ? () => _attackCell(row, col)
          : null,
      child: Container(
        margin: const EdgeInsets.all(2),
        height: 28,
        decoration: BoxDecoration(
          color: cellColor,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: icon != null
            ? Center(child: Icon(icon, color: iconColor, size: 14))
            : null,
      ),
    );
  }

  Widget _buildSkillsBar() {
    // Classic mode: No skills
    if (widget.config.battleMode == BattleMode.classic || widget.config.commander == null) {
      return const SizedBox.shrink();
    }
    
    // Commanders mode: Show commander ability
    final commander = widget.config.commander!;
    final canUse = isCommanderAbilityReady && myEnergy >= commander.energyCost && isMyTurn;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Commander info
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                commander.icon,
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(width: 8),
              Text(
                'COMMANDER: ${commander.displayName.toUpperCase()}',
                style: GoogleFonts.orbitron(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.cyan,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Ability button
          GestureDetector(
            onTap: canUse
                ? () => setState(() => isCommanderAbilityReady = !isCommanderAbilityReady)
                : null,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              decoration: BoxDecoration(
                gradient: !isCommanderAbilityReady
                    ? LinearGradient(colors: [AppTheme.primaryColor, AppTheme.accentColor])
                    : null,
                color: !isCommanderAbilityReady
                    ? null
                    : canUse
                        ? Colors.blue.withValues(alpha: 0.3)
                        : Colors.grey.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: !isCommanderAbilityReady
                      ? Colors.yellow
                      : canUse
                          ? Colors.blue
                          : Colors.grey,
                  width: !isCommanderAbilityReady ? 3 : 2,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    commander.icon,
                    style: const TextStyle(fontSize: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          commander.ability.toUpperCase(),
                          style: GoogleFonts.orbitron(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: canUse ? Colors.white : Colors.grey,
                          ),
                        ),
                        Text(
                          _getCommanderAbilityDesc(),
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: canUse ? Colors.white70 : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.bolt, color: Colors.yellow, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            '${commander.energyCost}',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: myEnergy >= commander.energyCost ? Colors.yellow : Colors.red,
                            ),
                          ),
                        ],
                      ),
                      if (commanderAbilityCooldown > 0)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'CD: $commanderAbilityCooldown',
                            style: GoogleFonts.poppins(fontSize: 10, color: Colors.red),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  String _getCommanderAbilityDesc() {
    switch (widget.config.commander) {
      case Commander.hawkins:
        return 'Hit entire row or column';
      case Commander.schmidt:
        return 'Torpedo travels until hit';
      case Commander.ferrara:
        return 'Bombardment 3×3 area';
      case Commander.wade:
        return 'Volley fires 5 cells';
      default:
        return '';
    }
  }

  /// ✅ NEW: My grid (small) for landscape layout
  Widget _buildMyGridSmall() {
    return AspectRatio(
      aspectRatio: 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1565C0).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: GridView.builder(
          padding: const EdgeInsets.all(4),
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 10,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
          ),
          itemCount: 100,
          itemBuilder: (context, index) {
            final row = index ~/ 10;
            final col = index % 10;
            final status = myGrid[row][col];
            
            Color cellColor;
            IconData? icon;
            Color? iconColor;
            
            switch (status) {
              case CellStatus.water:
                cellColor = Colors.blue.shade900.withValues(alpha: 0.5);
                break;
              case CellStatus.ship:
                cellColor = Colors.grey.shade700;
                icon = Icons.directions_boat;
                iconColor = Colors.white70;
                break;
              case CellStatus.hit:
                cellColor = Colors.red.shade700;
                icon = Icons.close;
                iconColor = Colors.white;
                break;
              case CellStatus.miss:
                cellColor = Colors.blue.shade700;
                icon = Icons.circle;
                iconColor = Colors.white54;
                break;
              default:
                cellColor = Colors.blue.shade900;
            }
            
            return Container(
              decoration: BoxDecoration(
                color: cellColor,
                borderRadius: BorderRadius.circular(2),
              ),
              child: icon != null
                  ? Center(child: Icon(icon, color: iconColor, size: 10))
                  : null,
            );
          },
        ),
      ),
    );
  }

  /// ✅ NEW: Enemy grid (large) for landscape layout
  Widget _buildEnemyGridLarge() {
    return AspectRatio(
      aspectRatio: 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1565C0),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
        ),
        child: GridView.builder(
          padding: const EdgeInsets.all(8),
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 10,
            crossAxisSpacing: 3,
            mainAxisSpacing: 3,
          ),
          itemCount: 100,
          itemBuilder: (context, index) {
            final row = index ~/ 10;
            final col = index % 10;
            final status = enemyGrid[row][col];
            
            Color cellColor;
            IconData? icon;
            Color? iconColor;
            
            switch (status) {
              case CellStatus.unknown:
                cellColor = Colors.blue.shade800;
                break;
              case CellStatus.hit:
                cellColor = Colors.red.shade600;
                icon = Icons.close;
                iconColor = Colors.white;
                break;
              case CellStatus.miss:
                cellColor = Colors.blue.shade700;
                icon = Icons.circle;
                iconColor = Colors.white70;
                break;
              default:
                cellColor = Colors.blue.shade800;
            }
            
            return GestureDetector(
              onTap: isMyTurn && status == CellStatus.unknown
                  ? () => _attackCell(row, col)
                  : null,
              child: Container(
                decoration: BoxDecoration(
                  color: cellColor,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: icon != null
                    ? Center(child: Icon(icon, color: iconColor, size: 18))
                    : Center(
                        child: Text(
                          '${String.fromCharCode(65 + col)}${row + 1}',
                          style: GoogleFonts.poppins(
                            fontSize: 8,
                            color: Colors.white30,
                          ),
                        ),
                      ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// ✅ NEW: Compact status info for landscape layout
  Widget _buildCompactStatusInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatRow('💪', 'Your Ships', '$myShipsRemaining', Colors.green.shade300),
        const SizedBox(height: 6),
        _buildStatRow('🎯', 'Enemy Ships', '$enemyShipsRemaining', Colors.red.shade300),
        const SizedBox(height: 6),
        _buildStatRow('⚡', 'Energy', '$myEnergy/100', Colors.yellow.shade300),
        const SizedBox(height: 6),
        _buildStatRow('🔄', 'Turn', '$turnNumber', Colors.cyan.shade300),
      ],
    );
  }

  Widget _buildStatRow(String icon, String label, String value, Color color) {
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: Colors.white70,
            ),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.orbitron(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }


  void _attackCell(int row, int col) {
    if (!isMyTurn) return;
    
    setState(() {
      String attackResult = 'Miss';
      bool shouldContinueTurn = false;
      
      // Use Commander ability if activated
      if (!isCommanderAbilityReady && widget.config.commander != null) {
        _useCommanderAbility(widget.config.commander!, row, col);
        isCommanderAbilityReady = true;
        // 🎵 Play explosion sound for commander ability
        AudioService().playSFX(SoundEffect.explosion);
        attackResult = 'Hit'; // Commander abilities usually hit
        shouldContinueTurn = true; // Continue turn on hit
      } else {
        // Normal single attack
        bool isHit = false;
        for (final ship in enemyShips) {
          if (ship.positions.any((pos) => pos.x == col && pos.y == row)) {
            isHit = true;
            break;
          }
        }
        enemyGrid[row][col] = isHit ? CellStatus.hit : CellStatus.miss;
        
        if (isHit) {
          attackResult = 'Hit';
          shouldContinueTurn = true; // ✅ HASBRO RULE: Continue turn on HIT
          consecutiveHits++; // ✅ Track hit streak
          AudioService().playSFX(SoundEffect.shipHit);
          
          // Check if ship is sunk
          if (_isShipSunk(row, col)) {
            attackResult = 'Sunk';
            shouldContinueTurn = true; // ✅ HASBRO RULE: Continue turn on SUNK
            _chatMessages.add('💥 Ship destroyed! Continue your attack!');
          } else {
            _chatMessages.add('🎯 Great shot! Take another turn!');
          }
        } else {
          attackResult = 'Miss';
          shouldContinueTurn = false; // ✅ HASBRO RULE: Switch turn on MISS
          consecutiveHits = 0; // ✅ Reset hit streak on miss
          AudioService().playSFX(SoundEffect.waterSplash);
          _chatMessages.add('💧 Missed! Your opponent\'s turn now.');
        }
      }
      
      // Check if ships sunk
      _checkSunkShips();
      
      // ✅ HASBRO TURN MECHANICS: Only switch turn on MISS
      if (!shouldContinueTurn) {
        isMyTurn = false;
        turnNumber++;
        consecutiveHits = 0; // Reset when turn switches
      } else {
        // Player continues turn - show feedback
        _showContinueTurnFeedback(attackResult);
      }
      
      // Debug turn mechanics
      _debugTurnMechanics(attackResult);
    });
    
    // Send move to opponent if online
    if (widget.config.mode == GameMode.onlinePVP && _realtimeService != null) {
      // ✅ Generate unique move ID to prevent echo
      final moveId = 'move_${DateTime.now().millisecondsSinceEpoch}_${row}_${col}';
      _lastSentMoveId = moveId;
      
      _realtimeService!.sendMove(
        row: row,
        col: col,
        moveType: !isCommanderAbilityReady ? 'commander_ability' : 'attack',
        additionalData: {
          'commander': widget.config.commander?.toString(),
          'energy': myEnergy,
          'moveId': moveId, // ✅ Include move ID
        },
      );
    } else {
      // Simulate enemy turn after delay (offline mode)
      Future.delayed(const Duration(seconds: 2), _enemyTurn);
    }
  }
  
  void _handleOpponentMove(Map<String, dynamic> moveData) {
    debugPrint('🎯 [Battleship] Processing opponent move: $moveData');
    
    // ✅ FIX: Check if this move is from myself (ignore own moves)
    final playerId = moveData['playerId'] as String?;
    final currentUserId = context.read<AuthProvider>().currentUser?.id.toString();
    
    if (playerId != null && currentUserId != null && playerId == currentUserId) {
      debugPrint('🚫 [Battleship] Ignoring own move from player: $playerId');
      return; // Skip processing own moves
    }
    
    // ✅ CHECK MOVE ID: If this is our own move echoed back, ignore it
    final moveId = moveData['moveId'] as String?;
    if (moveId != null && moveId == _lastSentMoveId) {
      debugPrint('🚫 [Battleship] Ignoring own move echo: $moveId');
      return; // Skip processing own move echo
    }
    
    // ✅ FALLBACK: If no playerId, check if it's currently my turn
    // If it's my turn and I receive a move, it's likely my own move echoed back
    if (playerId == null && isMyTurn) {
      debugPrint('🚫 [Battleship] Ignoring potential own move (no playerId, currently my turn)');
      return; // Skip processing to prevent double-processing
    }
    
    debugPrint('🔍 [Battleship] Processing move from opponent: $playerId (current: $currentUserId)');
    
    final row = moveData['row'] as int;
    final col = moveData['col'] as int;
    final moveType = moveData['moveType'] as String?;
    
    setState(() {
      // Apply opponent's move to my grid
      bool isHit = false;
      String attackResult = 'Miss';
      
      for (final ship in myShips) {
        if (ship.positions.any((pos) => pos.x == col && pos.y == row)) {
          isHit = true;
          break;
        }
      }
      
      myGrid[row][col] = isHit ? CellStatus.hit : CellStatus.miss;
      
      if (isHit) {
        attackResult = 'Hit';
        _checkMyShipsSunk();
        
        // Check if ship is completely sunk
        if (_isMyShipSunk(row, col)) {
          attackResult = 'Sunk';
          _chatMessages.add('💥 Your ship was destroyed! Opponent continues...');
        } else {
          _chatMessages.add('🎯 Your ship was hit! Opponent continues...');
        }
      } else {
        attackResult = 'Miss';
        _chatMessages.add('💧 Opponent missed! Your turn now.');
      }
      
      // ✅ HASBRO TURN MECHANICS: 
      // - HIT/SUNK → Opponent continues (isMyTurn stays false)
      // - MISS → Switch to my turn
      if (attackResult == 'Miss') {
        isMyTurn = true;
        turnNumber++;
      } else {
        // Opponent continues turn (isMyTurn stays false)
        _chatMessages.add('⏳ Opponent continues their turn...');
      }
      
      // Add to chat
      _chatMessages.add(moveType == 'commander_ability' 
          ? '⚡ Opponent used Commander Ability at ($row, $col) - $attackResult!'
          : '🎯 Opponent attacked ($row, $col) - $attackResult!');
      
      debugPrint('✅ [Battleship] Move processed - Result: $attackResult, isMyTurn: $isMyTurn, turn: $turnNumber');
      _debugTurnMechanics(attackResult);
    });
  }

  // ✅ HASBRO MECHANICS: Check if my ship is completely sunk
  bool _isMyShipSunk(int hitRow, int hitCol) {
    // Find which ship was hit
    for (final ship in myShips) {
      if (ship.positions.any((pos) => pos.x == hitCol && pos.y == hitRow)) {
        // Check if all positions of this ship are hit
        bool allHit = ship.positions.every((pos) => 
          myGrid[pos.y][pos.x] == CellStatus.hit
        );
        return allHit;
      }
    }
    return false;
  }

  void _useCommanderAbility(Commander commander, int row, int col) {
    myEnergy -= commander.energyCost;
    commanderAbilityCooldown = 5; // All abilities have 5-turn cooldown
    
    switch (commander) {
      case Commander.hawkins:
        // Airstrike: Hit entire row or column (choose longer one)
        // For simplicity, hit the row
        for (int c = 0; c < 10; c++) {
          if (enemyGrid[row][c] == CellStatus.unknown || enemyGrid[row][c] == CellStatus.ship) {
            bool hasShip = enemyShips.any((ship) =>
                ship.positions.any((pos) => pos.x == c && pos.y == row));
            enemyGrid[row][c] = hasShip ? CellStatus.hit : CellStatus.miss;
          }
        }
        break;
        
      case Commander.schmidt:
        // Torpedo: Travel along row until hits
        for (int c = col; c < 10; c++) {
          if (enemyGrid[row][c] == CellStatus.unknown || enemyGrid[row][c] == CellStatus.ship) {
            bool hasShip = enemyShips.any((ship) =>
                ship.positions.any((pos) => pos.x == c && pos.y == row));
            enemyGrid[row][c] = hasShip ? CellStatus.hit : CellStatus.miss;
            if (hasShip) break; // Stop on first hit
          }
        }
        break;
        
      case Commander.ferrara:
        // Bombardment: 3×3 area
        for (int dr = -1; dr <= 1; dr++) {
          for (int dc = -1; dc <= 1; dc++) {
            final r = row + dr;
            final c = col + dc;
            if (r >= 0 && r < 10 && c >= 0 && c < 10) {
              if (enemyGrid[r][c] == CellStatus.unknown || enemyGrid[r][c] == CellStatus.ship) {
                bool hasShip = enemyShips.any((ship) =>
                    ship.positions.any((pos) => pos.x == c && pos.y == r));
                enemyGrid[r][c] = hasShip ? CellStatus.hit : CellStatus.miss;
              }
            }
          }
        }
        break;
        
      case Commander.wade:
        // Volley: 5 cells in cross pattern
        final positions = [
          [row, col],      // center
          [row-1, col],    // up
          [row+1, col],    // down
          [row, col-1],    // left
          [row, col+1],    // right
        ];
        for (final pos in positions) {
          final r = pos[0];
          final c = pos[1];
          if (r >= 0 && r < 10 && c >= 0 && c < 10) {
            if (enemyGrid[r][c] == CellStatus.unknown || enemyGrid[r][c] == CellStatus.ship) {
              bool hasShip = enemyShips.any((ship) =>
                  ship.positions.any((p) => p.x == c && p.y == r));
              enemyGrid[r][c] = hasShip ? CellStatus.hit : CellStatus.miss;
            }
          }
        }
        break;
    }
  }

  void _checkSunkShips() {
    int previousRemaining = enemyShipsRemaining;
    int sunkCount = 0;
    for (final ship in enemyShips) {
      bool allHit = ship.positions.every((pos) =>
          enemyGrid[pos.y][pos.x] == CellStatus.hit);
      if (allHit) sunkCount++;
    }
    enemyShipsRemaining = enemyShips.length - sunkCount;
    
    // 🎵 Play ship sunk sound if a new ship was sunk
    if (enemyShipsRemaining < previousRemaining) {
      AudioService().playSFX(SoundEffect.explosion);
    }
    
    if (enemyShipsRemaining == 0) {
      _showVictoryDialog();
    }
  }

  void _enemyTurn() {
    // Simple AI: random attack
    final random = math.Random();
    int row, col;
    do {
      row = random.nextInt(10);
      col = random.nextInt(10);
    } while (myGrid[row][col] == CellStatus.hit || myGrid[row][col] == CellStatus.miss);
    
    setState(() {
      bool isHit = myGrid[row][col] == CellStatus.ship;
      myGrid[row][col] = isHit ? CellStatus.hit : CellStatus.miss;
      
      if (isHit) {
        _checkMyShipsSunk();
      }
      
      isMyTurn = true;
      turnNumber++;
      
      // Decrease commander ability cooldown
      if (commanderAbilityCooldown > 0) {
        commanderAbilityCooldown--;
      }
    });
  }

  void _checkMyShipsSunk() {
    int sunkCount = 0;
    for (final ship in myShips) {
      bool allHit = ship.positions.every((pos) =>
          myGrid[pos.y][pos.x] == CellStatus.hit);
      if (allHit) sunkCount++;
    }
    myShipsRemaining = myShips.length - sunkCount;
    
    if (myShipsRemaining == 0) {
      _showDefeatDialog();
    }
  }

  void _showVictoryDialog({String? title, String? message}) {
    // 🎵 Play victory sound
    AudioService().playSFX(SoundEffect.win);
    
    // ✅ NEW: Record game result for offline-first sync
    // (Only record if it's vs AI mode, checked inside _recordGameResult)
    _recordGameResult(isWin: true);
    
    // ✅ FIX: Save battle screen context before showing dialog
    final battleScreenContext = context;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1E3D59),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title ?? '🎉 VICTORY!',
          textAlign: TextAlign.center,
          style: GoogleFonts.orbitron(color: Colors.yellow, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message ?? 'You sunk all enemy ships!',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            const SizedBox(height: 16),
            Text(
              'Turns: $turnNumber',
              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              // Close dialog
              Navigator.of(dialogContext).pop();
              
              // Leave room if online
              if (_realtimeService != null && _realtimeService!.isConnected) {
                await _realtimeService!.leaveRoom();
              }
              
              // ✅ FIX: Use rootNavigator to match how screen was pushed
              if (mounted) {
                Navigator.of(battleScreenContext, rootNavigator: true).pop();
              }
            },
            child: const Text('HOME'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              if (mounted) {
                setState(() => _initializeGame());
              }
            },
            child: const Text('PLAY AGAIN'),
          ),
        ],
      ),
    );
  }

  void _showDefeatDialog() {
    // 🎵 Play defeat sound
    AudioService().playSFX(SoundEffect.lose);
    
    // ✅ NEW: Record game result for offline-first sync
    _recordGameResult(isWin: false);
    
    // ✅ FIX: Save battle screen context before showing dialog
    final battleScreenContext = context;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1E3D59),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '💥 DEFEAT',
          textAlign: TextAlign.center,
          style: GoogleFonts.orbitron(color: Colors.red, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'All your ships were sunk!',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              // Close dialog
              Navigator.of(dialogContext).pop();
              
              // Leave room if online
              if (_realtimeService != null && _realtimeService!.isConnected) {
                await _realtimeService!.leaveRoom();
              }
              
              // ✅ FIX: Use rootNavigator to match how screen was pushed
              if (mounted) {
                Navigator.of(battleScreenContext, rootNavigator: true).pop();
              }
            },
            child: const Text('HOME'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              if (mounted) {
                setState(() => _initializeGame());
              }
            },
            child: const Text('TRY AGAIN'),
          ),
        ],
      ),
    );
  }

  /// ✅ NEW: Lưu kết quả game (offline-first)
  Future<void> _recordGameResult({required bool isWin}) async {
    // ✅ NEW: Also record online PVP results (for win/loss tracking)
    // Only skip local PVP (which is removed)
    if (widget.config.mode != GameMode.vsAI && widget.config.mode != GameMode.onlinePVP) {
      debugPrint('⏭️ [Battleship] Skipping record (unsupported mode)');
      return;
    }
    
    try {
      // Calculate elapsed time (estimate from turnNumber)
      final estimatedSeconds = turnNumber * 15; // ~15 giây/turn
      
      await GameResultSyncService().recordGameResult(
        gameType: 'battleship',
        isWin: isWin,
        score: myEnergy, // Năng lượng còn lại
        timeSeconds: estimatedSeconds,
        moves: turnNumber,
        difficulty: 'medium', // Battleship không có difficulty selector
      );
      debugPrint('✅ [Battleship] Game result recorded successfully');
    } catch (e) {
      debugPrint('❌ [Battleship] Failed to record game result: $e');
      // Không crash app
    }
  }

  void _showQuitDialog() {
    // ✅ FIX: Save battle screen context before showing dialog
    final battleScreenContext = context;
    
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1E3D59),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Quit Game?', style: GoogleFonts.orbitron(color: Colors.white)),
        content: Text('Your progress will be lost.', style: GoogleFonts.poppins(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () async {
              // 1. Close dialog
              Navigator.of(dialogContext).pop();
              
              // 2. Leave room if online
              if (_realtimeService != null && _realtimeService!.isConnected) {
                await _realtimeService!.leaveRoom();
              }
              
              // 3. Wait a frame then pop battle screen with rootNavigator
              if (mounted) {
                // ✅ FIX: Use rootNavigator to match how screen was pushed
                Navigator.of(battleScreenContext, rootNavigator: true).pop();
              }
            },
            child: const Text('QUIT', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E3D59),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('How to Play', style: GoogleFonts.orbitron(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
            _helpItem('🎯', 'Tap enemy grid to attack'),
            _helpItem('❌', 'Hit = Red X, Miss = White dot'),
            if (widget.config.battleMode == BattleMode.commanders && widget.config.commander != null)
              _helpItem(widget.config.commander!.icon, '${widget.config.commander!.ability}: ${_getCommanderAbilityDesc()}'),
            _helpItem('🎖️', 'Sink all enemy ships to win!'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('GOT IT'),
          ),
        ],
      ),
    );
  }

  Widget _helpItem(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaitingOverlay() {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Colors.cyan),
            const SizedBox(height: 24),
            Text(
              'WAITING FOR OPPONENT',
              style: GoogleFonts.orbitron(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            if (_realtimeService?.currentRoomId != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.cyan),
                ),
                child: Column(
                  children: [
                    Text(
                      'Room ID:',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      _realtimeService!.currentRoomId!,
                      style: GoogleFonts.orbitron(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.cyan,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Share this ID with your friend!',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),
            // ✅ FIX: Add retry button when connection fails
            if (_chatMessages.any((msg) => msg.contains('Connection failed')))
              const SizedBox(height: 16),
            if (_chatMessages.any((msg) => msg.contains('Connection failed')))
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _chatMessages.add('🔄 Manual retry initiated...');
                  });
                  _setupOnlineMultiplayer();
                },
                icon: const Icon(Icons.refresh, color: Colors.white),
                label: Text(
                  'Retry Connection',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            // ✅ FIX: Add join room button if no room ID provided
            if (widget.config.roomId == null || widget.config.roomId!.isEmpty)
              const SizedBox(height: 16),
            if (widget.config.roomId == null || widget.config.roomId!.isEmpty)
              ElevatedButton.icon(
                onPressed: () => _showJoinRoomDialog(),
                icon: const Icon(Icons.login, color: Colors.white),
                label: Text(
                  'Join Room',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatLog() {
    return Container(
      width: 250,
      constraints: const BoxConstraints(maxHeight: 300),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.cyan.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'GAME LOG',
                style: GoogleFonts.orbitron(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.cyan,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 16, color: Colors.white54),
                onPressed: () => setState(() => _chatMessages.clear()),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const Divider(color: Colors.cyan, height: 8),
          const SizedBox(height: 8),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              reverse: true,
              itemCount: _chatMessages.length,
              itemBuilder: (context, index) {
                final message = _chatMessages[_chatMessages.length - 1 - index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    message,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: Colors.white,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Enums
enum CellStatus {
  water,
  ship,
  hit,
  miss,
  unknown,
}


