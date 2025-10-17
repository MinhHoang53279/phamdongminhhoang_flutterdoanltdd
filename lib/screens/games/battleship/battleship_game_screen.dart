import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../services/game_service.dart';
import '../../../models/battleship_models.dart';
import 'battleship_setup_screen.dart';
import 'battleship_ship_placement_screen.dart';

class BattleshipGameScreen extends StatefulWidget {
  final GameConfig config;
  final List<PlacedShip> placedShips;

  const BattleshipGameScreen({
    super.key,
    required this.config,
    required this.placedShips,
  });

  @override
  State<BattleshipGameScreen> createState() => _BattleshipGameScreenState();
}

class _BattleshipGameScreenState extends State<BattleshipGameScreen> with TickerProviderStateMixin {
  final GameService _gameService = GameService.instance;
  late AnimationController _animationController;
  bool isLoading = true;
  bool isOnline = false;
  
  // Modern Hasbro Game State
  GamePhase currentPhase = GamePhase.placement;
  List<List<String>> playerGrid = [];
  List<List<String>> enemyGrid = [];
  List<Ship> playerFleet = [];
  List<Ship> enemyFleet = [];
  List<Mine> playerMines = [];
  List<Mine> enemyMines = [];
  
  // Game Stats
  int playerEnergy = 100;
  int enemyEnergy = 100;
  int playerShipsRemaining = 5;
  int enemyShipsRemaining = 5;
  int playerMinesRemaining = 3;
  int turnNumber = 1;
  String currentTurn = 'player';
  String gameTime = '00:00';
  
  // Skills & Cooldowns
  Map<BattleshipSkill, int> skillCooldowns = {};
  BattleshipSkill? selectedSkill;
  
  // UI State
  ShipType? selectedShipForPlacement;
  MineType? selectedMineType;
  bool isPlacingShips = true;
  bool isPlacingMines = false;
  
  // Chat
  final TextEditingController _chatController = TextEditingController();
  final List<Map<String, String>> _chatMessages = [];
  
  // Missing variables
  bool isMyTurn = true;
  int energy = 100;
  int myShipsRemaining = 5;
  
  @override
  void initState() {
    super.initState();
    _initializeGame();
    _initializeAnimations();
  }
  
  void _initializeGame() async {
    setState(() {
      isLoading = true;
    });

    // Check connection
    isOnline = await _gameService.checkConnection();
    
    // Initialize grids
    playerGrid = List.generate(10, (_) => List.generate(10, (_) => ''));
    enemyGrid = List.generate(10, (_) => List.generate(10, (_) => ''));
    
    // Load player's placed ships
    playerFleet.clear();
    for (final placedShip in widget.placedShips) {
      playerFleet.add(Ship(
        type: placedShip.ship.type,
        positions: placedShip.positions,
        isHorizontal: placedShip.isHorizontal,
        hitPositions: List.generate(placedShip.positions.length, (_) => false),
        isSunk: false,
      ));
      
      // Mark grid
      for (final pos in placedShip.positions) {
        playerGrid[pos.y][pos.x] = 'ship';
      }
    }
    
    // AI/Enemy ships placement
    _placeEnemyShips();
    
    // Reset game state
    playerMines.clear();
    enemyMines.clear();
    skillCooldowns.clear();
    
    // Reset stats
    playerEnergy = 100;
    enemyEnergy = 100;
    playerShipsRemaining = playerFleet.length;
    enemyShipsRemaining = enemyFleet.length;
    playerMinesRemaining = widget.config.allowMines ? 3 : 0;
    turnNumber = 1;
    currentTurn = 'player';
    currentPhase = widget.config.allowMines ? GamePhase.mineDeployment : GamePhase.battle;
    
    setState(() {
      isLoading = false;
    });
  }
  
  void _placeEnemyShips() {
    // TODO: Implement smart AI ship placement
    // For now, random placement
    enemyFleet.clear();
    
    // Similar to player's ships based on config
    final shipCounts = {
      ShipType.carrier: widget.config.carrierCount,
      ShipType.battleship: widget.config.battleshipCount,
      ShipType.cruiser: widget.config.cruiserCount,
      ShipType.submarine: widget.config.submarineCount,
      ShipType.destroyer: widget.config.destroyerCount,
    };
    
    for (final entry in shipCounts.entries) {
      for (int i = 0; i < entry.value; i++) {
        // Random placement logic here
        // (similar to auto-place in ship placement screen)
      }
    }
  }
  
  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _animationController.forward();
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    _chatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return _buildLoadingScreen();
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D47A1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          '⚓ Modern Hasbro Battleship ${isOnline ? '🌐' : '📱'}',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white),
            onPressed: () => _showRulesDialog(),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _initializeGame,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildGamePhaseHeader(),
              _buildEnergyAndStats(),
              Expanded(
                child: _buildGameContent(),
              ),
              _buildSkillsPanel(),
            ],
          ),
        ),
      ),
    );
  }
  
  // Modern Hasbro UI Methods
  Widget _buildGamePhaseHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _buildPhaseIndicator(),
          const Spacer(),
          _buildTurnIndicator(),
          const Spacer(),
          _buildGameTimer(),
        ],
      ),
    );
  }

  Widget _buildPhaseIndicator() {
    String phaseText = '';
    IconData phaseIcon = Icons.anchor;
    Color phaseColor = Colors.white;

    switch (currentPhase) {
      case GamePhase.placement:
        phaseText = 'Ship Placement';
        phaseIcon = Icons.directions_boat;
        phaseColor = Colors.orange;
        break;
      case GamePhase.mineDeployment:
        phaseText = 'Mine Deployment';
        phaseIcon = Icons.dangerous;
        phaseColor = Colors.red;
        break;
      case GamePhase.battle:
        phaseText = 'Battle Phase';
        phaseIcon = Icons.gps_fixed;
        phaseColor = Colors.green;
        break;
      case GamePhase.gameOver:
        phaseText = 'Game Over';
        phaseIcon = Icons.flag;
        phaseColor = Colors.grey;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: phaseColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: phaseColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(phaseIcon, color: phaseColor, size: 16),
          const SizedBox(width: 4),
          Text(
            phaseText,
            style: TextStyle(
              color: phaseColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTurnIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: currentTurn == 'player' ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: currentTurn == 'player' ? Colors.green : Colors.red,
        ),
      ),
      child: Text(
        currentTurn == 'player' ? 'Your Turn' : 'Enemy Turn',
        style: TextStyle(
          color: currentTurn == 'player' ? Colors.green : Colors.red,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildGameTimer() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer, color: Colors.white, size: 16),
          const SizedBox(width: 4),
          Text(
            gameTime,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnergyAndStats() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(child: _buildPlayerStats()),
          const SizedBox(width: 16),
          Expanded(child: _buildEnemyStats()),
        ],
      ),
    );
  }

  Widget _buildPlayerStats() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Fleet',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildStatChip('⚡', playerEnergy.toString(), Colors.yellow),
              const SizedBox(width: 8),
              _buildStatChip('🚢', playerShipsRemaining.toString(), Colors.blue),
              const SizedBox(width: 8),
              _buildStatChip('💣', playerMinesRemaining.toString(), Colors.red),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEnemyStats() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Enemy Fleet',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildStatChip('⚡', enemyEnergy.toString(), Colors.yellow),
              const SizedBox(width: 8),
              _buildStatChip('🚢', enemyShipsRemaining.toString(), Colors.blue),
              const SizedBox(width: 8),
              _buildStatChip('💣', '?', Colors.red),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String icon, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameContent() {
    switch (currentPhase) {
      case GamePhase.placement:
        return _buildShipPlacementUI();
      case GamePhase.mineDeployment:
        return _buildMineDeploymentUI();
      case GamePhase.battle:
        return _buildBattleUI();
      case GamePhase.gameOver:
        return _buildGameOverUI();
    }
  }

  Widget _buildShipPlacementUI() {
    return Column(
      children: [
        // Fleet Selection Panel
        Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Place Your Fleet (5 Ships)',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildFleetSelectionRow(),
            ],
          ),
        ),
        // Grid for placement
        Expanded(
          child: _buildPlacementGrid(),
        ),
      ],
    );
  }

  Widget _buildFleetSelectionRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: ShipType.values.map((shipType) {
          final isSelected = selectedShipForPlacement == shipType;
          final isPlaced = playerFleet.any((ship) => ship.type == shipType);
          
          return Container(
            margin: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: isPlaced ? null : () {
                setState(() {
                  selectedShipForPlacement = shipType;
                });
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isPlaced 
                      ? Colors.green.withOpacity(0.3)
                      : isSelected 
                          ? Colors.blue.withOpacity(0.3)
                          : Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isPlaced 
                        ? Colors.green
                        : isSelected 
                            ? Colors.blue
                            : Colors.white.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      shipType.icon,
                      style: const TextStyle(fontSize: 24),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      shipType.displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${shipType.size} cells',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 8,
                      ),
                    ),
                    if (isPlaced)
                      const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 16,
                      ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPlacementGrid() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1565C0),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.3)),
          ),
          child: GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 10,
              crossAxisSpacing: 2,
              mainAxisSpacing: 2,
            ),
            itemCount: 100,
            itemBuilder: (context, index) {
              final x = index % 10;
              final y = index ~/ 10;
              return _buildPlacementCell(x, y);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPlacementCell(int x, int y) {
    final position = GridPosition(x, y);
    final hasShip = playerFleet.any((ship) => 
        ship.positions.any((pos) => pos.x == x && pos.y == y));
    
    return GestureDetector(
      onTap: () => _onPlacementCellTapped(x, y),
      child: Container(
        decoration: BoxDecoration(
          color: hasShip 
              ? Colors.green.withOpacity(0.7)
              : Colors.blue.withOpacity(0.3),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: Colors.white.withOpacity(0.5),
            width: 0.5,
          ),
        ),
        child: Center(
          child: hasShip
              ? const Icon(
                  Icons.directions_boat,
                  color: Colors.white,
                  size: 12,
                )
              : Text(
                  '${String.fromCharCode(65 + x)}${y + 1}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildMineDeploymentUI() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Deploy Mines (Max 3)',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildMineSelectionRow(),
            ],
          ),
        ),
        Expanded(
          child: _buildMineDeploymentGrid(),
        ),
      ],
    );
  }

  Widget _buildMineSelectionRow() {
    return Row(
      children: MineType.values.map((mineType) {
        final isSelected = selectedMineType == mineType;
        final mineCount = playerMines.where((mine) => mine.type == mineType).length;
        
        return Expanded(
          child: Container(
            margin: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: playerMines.length < 3 ? () {
                setState(() {
                  selectedMineType = mineType;
                });
              } : null,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isSelected 
                      ? Colors.red.withOpacity(0.3)
                      : Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected 
                        ? Colors.red
                        : Colors.white.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      mineType.icon,
                      style: const TextStyle(fontSize: 20),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      mineType.displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      '${mineType.energyCost} energy',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 8,
                      ),
                    ),
                    Text(
                      'Placed: $mineCount',
                      style: TextStyle(
                        color: mineCount > 0 ? Colors.green : Colors.white.withOpacity(0.7),
                        fontSize: 8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMineDeploymentGrid() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1565C0),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.3)),
          ),
          child: GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 10,
              crossAxisSpacing: 2,
              mainAxisSpacing: 2,
            ),
            itemCount: 100,
            itemBuilder: (context, index) {
              final x = index % 10;
              final y = index ~/ 10;
              return _buildMineDeploymentCell(x, y);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildMineDeploymentCell(int x, int y) {
    final hasMine = playerMines.any((mine) => 
        mine.position.x == x && mine.position.y == y);
    final hasShip = playerFleet.any((ship) => 
        ship.positions.any((pos) => pos.x == x && pos.y == y));
    
    return GestureDetector(
      onTap: () => _onMineDeploymentCellTapped(x, y),
      child: Container(
        decoration: BoxDecoration(
          color: hasMine 
              ? Colors.red.withOpacity(0.7)
              : hasShip
                  ? Colors.green.withOpacity(0.5)
                  : Colors.blue.withOpacity(0.3),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: Colors.white.withOpacity(0.5),
            width: 0.5,
          ),
        ),
        child: Center(
          child: hasMine
              ? const Text('💣', style: TextStyle(fontSize: 12))
              : hasShip
                  ? const Icon(
                      Icons.directions_boat,
                      color: Colors.white,
                      size: 10,
                    )
                  : Text(
                      '${String.fromCharCode(65 + x)}${y + 1}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildBattleUI() {
    return Row(
      children: [
        // Your Fleet Grid
        Expanded(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                child: const Text(
                  'Your Fleet',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(child: _buildPlayerFleetGrid()),
            ],
          ),
        ),
        // Enemy Waters Grid
        Expanded(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                child: const Text(
                  'Enemy Waters',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(child: _buildEnemyWatersGrid()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlayerFleetGrid() {
    return Container(
      margin: const EdgeInsets.all(8),
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1565C0),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.withOpacity(0.5)),
          ),
          child: GridView.builder(
            padding: const EdgeInsets.all(4),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 10,
              crossAxisSpacing: 1,
              mainAxisSpacing: 1,
            ),
            itemCount: 100,
            itemBuilder: (context, index) {
              final x = index % 10;
              final y = index ~/ 10;
              return _buildPlayerFleetCell(x, y);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildEnemyWatersGrid() {
    return Container(
      margin: const EdgeInsets.all(8),
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1565C0),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.withOpacity(0.5)),
          ),
          child: GridView.builder(
            padding: const EdgeInsets.all(4),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 10,
              crossAxisSpacing: 1,
              mainAxisSpacing: 1,
            ),
            itemCount: 100,
            itemBuilder: (context, index) {
              final x = index % 10;
              final y = index ~/ 10;
              return _buildEnemyWatersCell(x, y);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerFleetCell(int x, int y) {
    final hasShip = playerFleet.any((ship) => 
        ship.positions.any((pos) => pos.x == x && pos.y == y));
    final hasMine = playerMines.any((mine) => 
        mine.position.x == x && mine.position.y == y);
    
    // Check if this cell was hit by enemy
    final isHit = false; // TODO: Implement hit tracking
    
    return Container(
      decoration: BoxDecoration(
        color: isHit
            ? (hasShip ? Colors.red : Colors.white)
            : hasShip 
                ? Colors.green.withOpacity(0.7)
                : hasMine
                    ? Colors.orange.withOpacity(0.7)
                    : Colors.blue.withOpacity(0.3),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 0.5,
        ),
      ),
      child: Center(
        child: isHit
            ? Icon(
                hasShip ? Icons.close : Icons.circle,
                color: hasShip ? Colors.white : Colors.black,
                size: 8,
              )
            : hasShip
                ? const Icon(
                    Icons.directions_boat,
                    color: Colors.white,
                    size: 8,
                  )
                : hasMine
                    ? const Text('💣', style: TextStyle(fontSize: 8))
                    : null,
      ),
    );
  }

  Widget _buildEnemyWatersCell(int x, int y) {
    // Check attack history for this position
    final isAttacked = false; // TODO: Implement attack tracking
    final isHit = false; // TODO: Implement hit tracking
    
    return GestureDetector(
      onTap: currentTurn == 'player' && !isAttacked 
          ? () => _onEnemyCellAttacked(x, y)
          : null,
      child: Container(
        decoration: BoxDecoration(
          color: isAttacked
              ? (isHit ? Colors.red : Colors.white.withOpacity(0.7))
              : Colors.blue.withOpacity(0.3),
          borderRadius: BorderRadius.circular(2),
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 0.5,
          ),
        ),
        child: Center(
          child: isAttacked
              ? Icon(
                  isHit ? Icons.close : Icons.circle,
                  color: isHit ? Colors.white : Colors.black,
                  size: 8,
                )
              : Text(
                  '${String.fromCharCode(65 + x)}${y + 1}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 6,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildGameOverUI() {
    return const Center(
      child: Text(
        'Game Over',
        style: TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSkillsPanel() {
    if (currentPhase != GamePhase.battle) {
      return _buildPhaseActionPanel();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Ship-Based Skills',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildSkillsGrid(),
        ],
      ),
    );
  }

  Widget _buildPhaseActionPanel() {
    String actionText = '';
    VoidCallback? onPressed;

    switch (currentPhase) {
      case GamePhase.placement:
        final allShipsPlaced = playerFleet.length == 5;
        actionText = allShipsPlaced ? 'Continue to Mine Deployment' : 'Place All Ships First';
        onPressed = allShipsPlaced ? () {
          setState(() {
            currentPhase = GamePhase.mineDeployment;
          });
        } : null;
        break;
      case GamePhase.mineDeployment:
        actionText = 'Start Battle';
        onPressed = () {
          setState(() {
            currentPhase = GamePhase.battle;
          });
        };
        break;
      case GamePhase.battle:
        return Container();
      case GamePhase.gameOver:
        actionText = 'Play Again';
        onPressed = _initializeGame;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: onPressed != null ? Colors.green : Colors.grey,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            actionText,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSkillsGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.8,
      ),
      itemCount: BattleshipSkill.values.length,
      itemBuilder: (context, index) {
        final skill = BattleshipSkill.values[index];
        return _buildSkillButton(skill);
      },
    );
  }

  Widget _buildSkillButton(BattleshipSkill skill) {
    final hasRequiredShip = playerFleet.any((ship) => ship.type == skill.requiredShip && !ship.isSunk);
    final canAfford = playerEnergy >= skill.energyCost;
    final isOnCooldown = skillCooldowns[skill] != null && skillCooldowns[skill]! > 0;
    final isAvailable = hasRequiredShip && canAfford && !isOnCooldown && currentTurn == 'player';

    return GestureDetector(
      onTap: isAvailable ? () => _onSkillSelected(skill) : null,
      child: Container(
        decoration: BoxDecoration(
          color: isAvailable 
              ? Colors.blue.withOpacity(0.3)
              : Colors.grey.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selectedSkill == skill 
                ? Colors.yellow
                : isAvailable 
                    ? Colors.blue
                    : Colors.grey,
            width: selectedSkill == skill ? 3 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                skill.icon,
                style: TextStyle(
                  fontSize: 20,
                  color: isAvailable ? Colors.white : Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                skill.displayName,
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  color: isAvailable ? Colors.white : Colors.grey,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                '⚡${skill.energyCost}',
                style: TextStyle(
                  fontSize: 8,
                  color: canAfford ? Colors.yellow : Colors.red,
                ),
              ),
              if (isOnCooldown)
                Text(
                  '${skillCooldowns[skill]}',
                  style: const TextStyle(
                    fontSize: 8,
                    color: Colors.red,
                  ),
                ),
              if (!hasRequiredShip)
                Text(
                  skill.requiredShip.icon,
                  style: const TextStyle(
                    fontSize: 8,
                    color: Colors.red,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Event Handlers
  void _onPlacementCellTapped(int x, int y) {
    if (selectedShipForPlacement == null) return;
    
    // TODO: Implement ship placement logic
    // Check if position is valid (no adjacent ships, within bounds)
    // Place ship horizontally or vertically
    print('Placing ${selectedShipForPlacement!.displayName} at $x,$y');
  }

  void _onMineDeploymentCellTapped(int x, int y) {
    if (selectedMineType == null || playerMines.length >= 3) return;
    
    final position = GridPosition(x, y);
    
    // Check if position is already occupied
    final hasShip = playerFleet.any((ship) => 
        ship.positions.any((pos) => pos.x == x && pos.y == y));
    final hasMine = playerMines.any((mine) => 
        mine.position.x == x && mine.position.y == y);
    
    if (hasShip || hasMine) return;
    
    setState(() {
      playerMines.add(Mine(
        type: selectedMineType!,
        position: position,
        isTriggered: false,
      ));
      playerEnergy -= selectedMineType!.energyCost;
    });
  }

  void _onEnemyCellAttacked(int x, int y) {
    if (currentTurn != 'player') return;
    
    // TODO: Implement attack logic
    print('Attacking enemy position $x,$y');
    
    if (selectedSkill != null) {
      _useSkill(selectedSkill!, x, y);
    } else {
      _performBasicAttack(x, y);
    }
  }

  void _onSkillSelected(BattleshipSkill skill) {
    setState(() {
      selectedSkill = selectedSkill == skill ? null : skill;
    });
  }

  void _useSkill(BattleshipSkill skill, int x, int y) {
    // TODO: Implement skill usage
    setState(() {
      playerEnergy -= skill.energyCost;
      skillCooldowns[skill] = skill.cooldown;
      selectedSkill = null;
    });
    
    print('Using ${skill.displayName} at $x,$y');
  }

  void _performBasicAttack(int x, int y) {
    // TODO: Implement basic attack
    print('Basic attack at $x,$y');
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1565C0),
        title: const Text(
          'Modern Hasbro Battleship Rules',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildRuleSection('🚢 Fleet Composition', [
                'Aircraft Carrier - 5 cells',
                'Battleship - 4 cells',
                'Cruiser - 3 cells',
                'Submarine - 3 cells',
                'Destroyer - 2 cells',
              ]),
              const SizedBox(height: 16),
              _buildRuleSection('📏 Placement Rules', [
                'Ships cannot touch (not even diagonally)',
                'Must place all 5 ships',
                'Horizontal or vertical only',
              ]),
              const SizedBox(height: 16),
              _buildRuleSection('💣 Mines System', [
                'Max 3 mines per player',
                '3 types: Standard, Magnetic, Proximity',
                'Costs energy to deploy',
              ]),
              const SizedBox(height: 16),
              _buildRuleSection('⚡ Energy System', [
                'Start with 100 energy',
                'Skills consume energy',
                'Manage wisely!',
              ]),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it!', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildRuleSection(String title, List<String> rules) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.yellow,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        ...rules.map((rule) => Padding(
          padding: const EdgeInsets.only(left: 16, bottom: 4),
          child: Text(
            '• $rule',
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        )),
      ],
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      backgroundColor: const Color(0xFF0D47A1),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(60),
                ),
                child: const Icon(
                  Icons.directions_boat,
                  size: 60,
                  color: Colors.white,
                ),
              ).animate(onPlay: (controller) => controller.repeat())
                .rotate(duration: 2000.ms)
                .then()
                .scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1))
                .then()
                .scale(begin: const Offset(1.1, 1.1), end: const Offset(1, 1)),
              
              const SizedBox(height: 32),
              
              Text(
                'Modern Hasbro Battleship',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3, end: 0),
              
              const SizedBox(height: 16),
              
              Text(
                isOnline ? 'Connecting to battle server...' : 'Preparing offline battle...',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 16,
                ),
              ).animate().fadeIn(delay: 600.ms),
              
              const SizedBox(height: 32),
              
              Container(
                width: 200,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ).animate(onPlay: (controller) => controller.repeat())
                  .scaleX(begin: 0, end: 1, duration: 1500.ms)
                  .then()
                  .scaleX(begin: 1, end: 0, duration: 1500.ms),
              ),
              
              const SizedBox(height: 24),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isOnline ? Icons.wifi : Icons.wifi_off,
                    color: isOnline ? Colors.green : Colors.orange,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isOnline ? 'Online Mode' : 'Offline Mode',
                    style: TextStyle(
                      color: isOnline ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 900.ms),
            ],
          ),
        ),
      ),
    );
  }
}

// Cell State Enum for grid
enum CellState {
  empty,
  ship,
  hit,
  miss,
  sunk,
  unknown,
}
