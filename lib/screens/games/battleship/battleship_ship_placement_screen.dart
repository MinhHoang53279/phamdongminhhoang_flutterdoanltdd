import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/battleship_models.dart';
import 'battleship_setup_screen.dart';
import 'battleship_battle_screen.dart';
import 'dart:math' as math;

/// Interactive Ship Placement - Drag, Rotate, Manual/Auto
class BattleshipShipPlacementScreen extends StatefulWidget {
  final GameConfig config;

  const BattleshipShipPlacementScreen({super.key, required this.config});

  @override
  State<BattleshipShipPlacementScreen> createState() => _BattleshipShipPlacementScreenState();
}

class _BattleshipShipPlacementScreenState extends State<BattleshipShipPlacementScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  
  // Grid State (10x10)
  List<List<CellState>> grid = List.generate(10, (_) => List.generate(10, (_) => CellState.empty));
  
  // Ships to place
  List<PlacementShip> shipsToPlace = [];
  List<PlacedShip> placedShips = [];
  
  // UI State
  PlacementShip? selectedShip;
  bool isHorizontal = true;
  GridPosition? hoveredCell;
  bool isAutoPlacing = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    _initializeShips();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _initializeShips() {
    shipsToPlace.clear();
    
    // Add ships based on config
    for (int i = 0; i < widget.config.carrierCount; i++) {
      shipsToPlace.add(PlacementShip(type: ShipType.carrier, id: 'carrier_$i'));
    }
    for (int i = 0; i < widget.config.battleshipCount; i++) {
      shipsToPlace.add(PlacementShip(type: ShipType.battleship, id: 'battleship_$i'));
    }
    for (int i = 0; i < widget.config.cruiserCount; i++) {
      shipsToPlace.add(PlacementShip(type: ShipType.cruiser, id: 'cruiser_$i'));
    }
    for (int i = 0; i < widget.config.submarineCount; i++) {
      shipsToPlace.add(PlacementShip(type: ShipType.submarine, id: 'submarine_$i'));
    }
    for (int i = 0; i < widget.config.destroyerCount; i++) {
      shipsToPlace.add(PlacementShip(type: ShipType.destroyer, id: 'destroyer_$i'));
    }
    
    if (shipsToPlace.isNotEmpty) {
      selectedShip = shipsToPlace.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A1828), Color(0xFF178582), Color(0xFF1E3D59)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildProgressBar(),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      _buildShipSelector(),
                      const SizedBox(height: 20),
                      _buildGrid(),
                      const SizedBox(height: 20),
                      _buildControls(),
                    ],
                  ),
                ),
              ),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const Spacer(),
          Column(
            children: [
              Text(
                'PLACE YOUR FLEET',
                style: GoogleFonts.orbitron(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                '${placedShips.length}/${shipsToPlace.length + placedShips.length} ships placed',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white70),
            onPressed: _showHelp,
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    final total = shipsToPlace.length + placedShips.length;
    final progress = total > 0 ? placedShips.length / total : 0.0;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.white.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.successColor),
            minHeight: 6,
          ),
          const SizedBox(height: 4),
          Text(
            '${(progress * 100).toInt()}% Complete',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShipSelector() {
    return Container(
      height: 120,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: shipsToPlace.length,
        itemBuilder: (context, index) {
          final ship = shipsToPlace[index];
          final isSelected = selectedShip?.id == ship.id;
          
          return GestureDetector(
            onTap: () => setState(() => selectedShip = ship),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 100,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? LinearGradient(colors: [AppTheme.primaryColor, AppTheme.accentColor])
                    : null,
                color: isSelected ? null : Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? Colors.yellow : Colors.white.withOpacity(0.3),
                  width: isSelected ? 3 : 2,
                ),
                boxShadow: isSelected
                    ? [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.5), blurRadius: 15, spreadRadius: 2)]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(ship.type.icon, style: const TextStyle(fontSize: 24)),
                  const SizedBox(height: 2),
                  Flexible(
                    child: Text(
                      ship.type.displayName,
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${ship.type.size} cells',
                    style: GoogleFonts.poppins(
                      fontSize: 8,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGrid() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1565C0),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          // Column labels (A-J)
          Row(
            children: [
              const SizedBox(width: 36), // offset for row labels
              ...List.generate(10, (col) {
                return Expanded(
                  child: Center(
                    child: Text(
                      String.fromCharCode(65 + col),
                      style: GoogleFonts.orbitron(
                        fontSize: 14,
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
          // Grid
          ...List.generate(10, (row) {
            return Row(
              children: [
                // Row label (1-10)
                SizedBox(
                  width: 36,
                  child: Center(
                    child: Text(
                      '${row + 1}',
                      style: GoogleFonts.orbitron(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                // Grid cells
                ...List.generate(10, (col) {
                  return Expanded(child: _buildCell(col, row));
                }),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCell(int x, int y) {
    final position = GridPosition(x, y);
    final isPlaced = placedShips.any((ship) => ship.positions.any((pos) => pos.x == x && pos.y == y));
    final isHovered = _canPlaceShip(x, y) && hoveredCell != null && _isInShipArea(x, y);
    final isInvalid = hoveredCell != null && hoveredCell!.x == x && hoveredCell!.y == y && !_canPlaceShip(x, y);
    
    return GestureDetector(
      onTap: () => _placeShip(x, y),
      onTapDown: (_) => setState(() => hoveredCell = position),
      onTapCancel: () => setState(() => hoveredCell = null),
      child: Container(
        margin: const EdgeInsets.all(2),
        height: 32, // Fixed height for bigger cells
        decoration: BoxDecoration(
          color: isPlaced
              ? Colors.green.withOpacity(0.7)
              : isHovered
                  ? Colors.yellow.withOpacity(0.5)
                  : isInvalid
                      ? Colors.red.withOpacity(0.5)
                      : Colors.blue.withOpacity(0.3),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isPlaced
                ? Colors.green
                : isHovered
                    ? Colors.yellow
                    : isInvalid
                        ? Colors.red
                        : Colors.white.withOpacity(0.3),
            width: isPlaced || isHovered || isInvalid ? 2.5 : 1,
          ),
        ),
        child: Center(
          child: isPlaced
              ? const Icon(
                  Icons.directions_boat,
                  color: Colors.white,
                  size: 18,
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Orientation Toggle (Big & Clear)
          GestureDetector(
            onTap: () => setState(() => isHorizontal = !isHorizontal),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryColor, AppTheme.accentColor],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                    blurRadius: 15,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isHorizontal ? Icons.swap_horiz : Icons.swap_vert,
                    color: Colors.white,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    isHorizontal ? 'HORIZONTAL ↔' : 'VERTICAL ↕',
                    style: GoogleFonts.orbitron(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'TAP TO ROTATE',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ).animate(target: 1).shimmer(duration: 2000.ms),
          ),
          const SizedBox(height: 12),
          // Clear All Button
          GestureDetector(
            onTap: _clearAll,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.errorColor, width: 2),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delete_outline, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'CLEAR ALL SHIPS',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildActionButtons() {
    final allPlaced = shipsToPlace.isEmpty;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: isAutoPlacing ? null : _autoPlaceShips,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: isAutoPlacing ? Colors.grey : AppTheme.warningColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isAutoPlacing)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    else
                      const Icon(Icons.shuffle, color: Colors.white, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'AUTO PLACE',
                      style: GoogleFonts.orbitron(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: allPlaced ? _startBattle : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: allPlaced
                      ? const LinearGradient(colors: [Color(0xFF00B4DB), Color(0xFF0083B0)])
                      : null,
                  color: allPlaced ? null : Colors.grey,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: allPlaced
                      ? [BoxShadow(color: const Color(0xFF00B4DB).withOpacity(0.5), blurRadius: 20)]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'START BATTLE',
                      style: GoogleFonts.orbitron(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ).animate(target: allPlaced ? 1 : 0).shimmer(),
          ),
        ],
      ),
    );
  }

  bool _canPlaceShip(int x, int y) {
    if (selectedShip == null) return false;
    
    final size = selectedShip!.type.size;
    
    // Check bounds
    if (isHorizontal) {
      if (x + size > 10) return false;
    } else {
      if (y + size > 10) return false;
    }
    
    // Check for overlap and adjacency
    for (int i = 0; i < size; i++) {
      final checkX = isHorizontal ? x + i : x;
      final checkY = isHorizontal ? y : y + i;
      
      // Check cell and adjacent cells
      for (int dx = -1; dx <= 1; dx++) {
        for (int dy = -1; dy <= 1; dy++) {
          final adjX = checkX + dx;
          final adjY = checkY + dy;
          
          if (adjX >= 0 && adjX < 10 && adjY >= 0 && adjY < 10) {
            if (grid[adjY][adjX] == CellState.ship) {
              return false;
            }
          }
        }
      }
    }
    
    return true;
  }

  bool _isInShipArea(int x, int y) {
    if (selectedShip == null || hoveredCell == null) return false;
    
    final size = selectedShip!.type.size;
    final startX = hoveredCell!.x;
    final startY = hoveredCell!.y;
    
    if (isHorizontal) {
      return y == startY && x >= startX && x < startX + size;
    } else {
      return x == startX && y >= startY && y < startY + size;
    }
  }

  void _placeShip(int x, int y) {
    if (selectedShip == null || !_canPlaceShip(x, y)) return;
    
    final size = selectedShip!.type.size;
    final positions = <GridPosition>[];
    
    for (int i = 0; i < size; i++) {
      final posX = isHorizontal ? x + i : x;
      final posY = isHorizontal ? y : y + i;
      positions.add(GridPosition(posX, posY));
      grid[posY][posX] = CellState.ship;
    }
    
    placedShips.add(PlacedShip(
      ship: selectedShip!,
      positions: positions,
      isHorizontal: isHorizontal,
    ));
    
    shipsToPlace.remove(selectedShip);
    
    setState(() {
      selectedShip = shipsToPlace.isNotEmpty ? shipsToPlace.first : null;
      hoveredCell = null;
    });
  }

  void _clearAll() {
    setState(() {
      grid = List.generate(10, (_) => List.generate(10, (_) => CellState.empty));
      shipsToPlace.addAll(placedShips.map((ps) => ps.ship));
      placedShips.clear();
      selectedShip = shipsToPlace.isNotEmpty ? shipsToPlace.first : null;
    });
  }

  Future<void> _autoPlaceShips() async {
    setState(() => isAutoPlacing = true);
    
    _clearAll();
    
    final random = math.Random();
    final shipsToAutoPlace = List<PlacementShip>.from(shipsToPlace);
    
    for (final ship in shipsToAutoPlace) {
      bool placed = false;
      int attempts = 0;
      
      while (!placed && attempts < 100) {
        final x = random.nextInt(10);
        final y = random.nextInt(10);
        final horizontal = random.nextBool();
        
        setState(() {
          selectedShip = ship;
          isHorizontal = horizontal;
          hoveredCell = GridPosition(x, y);
        });
        
        await Future.delayed(const Duration(milliseconds: 50));
        
        if (_canPlaceShip(x, y)) {
          _placeShip(x, y);
          placed = true;
        }
        
        attempts++;
      }
    }
    
    setState(() {
      isAutoPlacing = false;
      hoveredCell = null;
    });
  }

  void _startBattle() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BattleshipBattleScreen(
          config: widget.config,
          placedShips: placedShips,
        ),
      ),
    );
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E3D59),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'PLACEMENT HELP',
          style: GoogleFonts.orbitron(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _helpItem('📍 TAP', 'Tap any cell to place selected ship'),
              _helpItem('🔄 ROTATE', 'Change ship orientation'),
              _helpItem('🎲 AUTO', 'Randomly place all ships'),
              _helpItem('🗑️ CLEAR', 'Remove all placed ships'),
              const SizedBox(height: 12),
              Text(
                'Rules:',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF00B4DB),
                ),
              ),
              const SizedBox(height: 8),
              _helpItem('✓', 'Ships cannot touch (including diagonally)'),
              _helpItem('✓', 'Ships must be within grid bounds'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('GOT IT', style: TextStyle(color: Color(0xFF00B4DB))),
          ),
        ],
      ),
    );
  }

  Widget _helpItem(String icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }
}

// Models
class PlacementShip {
  final ShipType type;
  final String id;

  PlacementShip({required this.type, required this.id});
}

class PlacedShip {
  final PlacementShip ship;
  final List<GridPosition> positions;
  final bool isHorizontal;

  PlacedShip({
    required this.ship,
    required this.positions,
    required this.isHorizontal,
  });
}

enum CellState {
  empty,
  ship,
  hit,
  miss,
}

