import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import 'battleship_ship_placement_screen.dart';

/// Complete Hasbro Battleship Setup - Room Creation & Configuration
class BattleshipSetupScreen extends StatefulWidget {
  const BattleshipSetupScreen({super.key});

  @override
  State<BattleshipSetupScreen> createState() => _BattleshipSetupScreenState();
}

class _BattleshipSetupScreenState extends State<BattleshipSetupScreen> with SingleTickerProviderStateMixin {
  late AnimationController _waveController;
  
  // Game Mode
  GameMode _selectedMode = GameMode.vsAI;
  BattleMode _battleMode = BattleMode.classic; // Classic or Commanders
  Commander? _selectedCommander;
  
  // Room Settings
  final TextEditingController _roomIdController = TextEditingController();
  bool _isCreatingRoom = true;
  
  // Fleet Configuration
  int _carrierCount = 1;
  int _battleshipCount = 1;
  int _cruiserCount = 1;
  int _submarineCount = 1;
  int _destroyerCount = 1;
  
  // Game Rules
  bool _allowMines = true;
  bool _allowSkills = true;
  int _timeLimit = 30; // seconds per turn
  AIDifficulty _aiDifficulty = AIDifficulty.medium;
  
  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
    _roomIdController.text = _generateRoomId();
  }

  @override
  void dispose() {
    _waveController.dispose();
    _roomIdController.dispose();
    super.dispose();
  }

  String _generateRoomId() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = math.Random();
    return List.generate(6, (index) => chars[random.nextInt(chars.length)]).join();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A1828),
              Color(0xFF178582),
              Color(0xFF1E3D59),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildTitle(),
                      const SizedBox(height: 30),
                      _buildGameModeSelection(),
                      const SizedBox(height: 25),
                      _buildBattleModeSelection(),
                      const SizedBox(height: 25),
                      if (_battleMode == BattleMode.commanders) _buildCommanderSelection(),
                      if (_battleMode == BattleMode.commanders) const SizedBox(height: 25),
                      if (_selectedMode != GameMode.vsAI) _buildRoomSection(),
                      if (_selectedMode != GameMode.vsAI) const SizedBox(height: 25),
                      _buildFleetConfiguration(),
                      const SizedBox(height: 25),
                      _buildGameRules(),
                      const SizedBox(height: 30),
                      _buildStartButton(),
                    ],
                  ),
                ),
              ),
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
          Text(
            '⚓ BATTLESHIP',
            style: GoogleFonts.orbitron(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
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

  Widget _buildTitle() {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _waveController,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, math.sin(_waveController.value * 2 * math.pi) * 5),
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade300, Colors.blue.shade600],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(Icons.directions_boat, size: 40, color: Colors.white),
              ),
            );
          },
        ).animate().scale(duration: 600.ms, delay: 200.ms),
        const SizedBox(height: 16),
        Text(
          'GAME SETUP',
          style: GoogleFonts.orbitron(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 3,
          ),
        ).animate().fadeIn(delay: 400.ms),
      ],
    );
  }

  Widget _buildBattleModeSelection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.style, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                'BATTLE MODE',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() {
                    _battleMode = BattleMode.classic;
                    _selectedCommander = null;
                  }),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: _battleMode == BattleMode.classic
                          ? LinearGradient(colors: [AppTheme.primaryColor, AppTheme.accentColor])
                          : null,
                      color: _battleMode == BattleMode.classic ? null : Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _battleMode == BattleMode.classic ? Colors.yellow : Colors.white.withOpacity(0.2),
                        width: _battleMode == BattleMode.classic ? 3 : 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.grid_on, color: Colors.white, size: 32),
                        const SizedBox(height: 8),
                        Text(
                          'CLASSIC',
                          style: GoogleFonts.orbitron(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Original Hasbro',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(fontSize: 10, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _battleMode = BattleMode.commanders),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: _battleMode == BattleMode.commanders
                          ? LinearGradient(colors: [AppTheme.primaryColor, AppTheme.accentColor])
                          : null,
                      color: _battleMode == BattleMode.commanders ? null : Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _battleMode == BattleMode.commanders ? Colors.yellow : Colors.white.withOpacity(0.2),
                        width: _battleMode == BattleMode.commanders ? 3 : 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.military_tech, color: Colors.white, size: 32),
                        const SizedBox(height: 8),
                        Text(
                          'COMMANDERS',
                          style: GoogleFonts.orbitron(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Special Abilities',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(fontSize: 10, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCommanderSelection() {
    final commanders = [
      {'name': 'Hawkins', 'ability': 'Airstrike', 'icon': '✈️', 'desc': 'Hit entire row/column'},
      {'name': 'Schmidt', 'ability': 'Torpedo', 'icon': '🚀', 'desc': 'Travel until hit'},
      {'name': 'Ferrara', 'ability': 'Bombardment', 'icon': '💥', 'desc': 'Attack 3×3 area'},
      {'name': 'Wade', 'ability': 'Volley', 'icon': '🎯', 'desc': '5 cells at once'},
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.person, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                'CHOOSE YOUR COMMANDER',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.1, // Slightly taller cards
            ),
            itemCount: commanders.length,
            itemBuilder: (context, index) {
              final cmd = commanders[index];
              final commander = Commander.values[index];
              final isSelected = _selectedCommander == commander;
              
              return GestureDetector(
                onTap: () => setState(() => _selectedCommander = commander),
                child: Container(
                  padding: const EdgeInsets.all(10), // Reduced from 12
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? LinearGradient(colors: [AppTheme.primaryColor, AppTheme.accentColor])
                        : null,
                    color: isSelected ? null : Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? Colors.yellow : Colors.white.withOpacity(0.2),
                      width: isSelected ? 3 : 2,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min, // Important!
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(cmd['icon'] as String, style: const TextStyle(fontSize: 28)), // Reduced from 32
                      const SizedBox(height: 6), // Reduced from 8
                      Text(
                        cmd['name'] as String,
                        style: GoogleFonts.orbitron(
                          fontSize: 13, // Reduced from 14
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2), // Reduced from 4
                      Text(
                        cmd['ability'] as String,
                        style: GoogleFonts.poppins(fontSize: 9, color: Colors.cyan), // Reduced from 10
                      ),
                      Flexible( // Wrap in Flexible
                        child: Text(
                          cmd['desc'] as String,
                          textAlign: TextAlign.center,
                          maxLines: 2, // Limit lines
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(fontSize: 8, color: Colors.white70), // Reduced from 9
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGameModeSelection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.gamepad, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                'GAME MODE',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildModeCard(
            GameMode.vsAI,
            Icons.smart_toy,
            'VS AI',
            'Play against computer',
          ),
          const SizedBox(height: 12),
          _buildModeCard(
            GameMode.onlinePVP,
            Icons.public,
            'ONLINE PVP',
            'Create/Join room with friends',
          ),
        ],
      ),
    );
  }

  Widget _buildModeCard(GameMode mode, IconData icon, String title, String subtitle) {
    final isSelected = _selectedMode == mode;
    return GestureDetector(
      onTap: () => setState(() => _selectedMode = mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(colors: [AppTheme.primaryColor, AppTheme.accentColor])
              : null,
          color: isSelected ? null : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.white.withOpacity(0.2),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(isSelected ? 0.2 : 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.meeting_room, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                'ROOM SETTINGS',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildRoomToggle(true, 'CREATE ROOM'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildRoomToggle(false, 'JOIN ROOM'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _isCreatingRoom ? 'Room ID (Will be generated by server)' : 'Enter Room ID',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 8),
          // ✅ FIX: Only show text field for JOIN mode
          if (_isCreatingRoom) ...[
            // CREATE MODE: Show info that room will be generated
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppTheme.primaryColor, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Room ID will be generated automatically when you start the game',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            // JOIN MODE: Show text field to enter room ID
            TextField(
              controller: _roomIdController,
              style: GoogleFonts.orbitron(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 4,
              ),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                hintText: 'ABCDEF',
                hintStyle: GoogleFonts.orbitron(
                  color: Colors.white30,
                  letterSpacing: 4,
                ),
              ),
              inputFormatters: [
                UpperCaseTextFormatter(),
                LengthLimitingTextInputFormatter(6),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRoomToggle(bool isCreate, String label) {
    final isSelected = _isCreatingRoom == isCreate;
    return GestureDetector(
      onTap: () => setState(() {
        _isCreatingRoom = isCreate;
        if (isCreate) {
          _roomIdController.text = _generateRoomId();
        } else {
          _roomIdController.clear();
        }
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildFleetConfiguration() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.directions_boat, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                'FLEET CONFIGURATION',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildShipCounter('🛩️ Carrier', '5 cells', _carrierCount, (v) => setState(() => _carrierCount = v)),
          _buildShipCounter('🚢 Battleship', '4 cells', _battleshipCount, (v) => setState(() => _battleshipCount = v)),
          _buildShipCounter('🚤 Cruiser', '3 cells', _cruiserCount, (v) => setState(() => _cruiserCount = v)),
          _buildShipCounter('🤿 Submarine', '3 cells', _submarineCount, (v) => setState(() => _submarineCount = v)),
          _buildShipCounter('⚓ Destroyer', '2 cells', _destroyerCount, (v) => setState(() => _destroyerCount = v)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.info_outline, color: Colors.white70, size: 16),
                const SizedBox(width: 8),
                Text(
                  'Total Ships: ${_getTotalShips()}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShipCounter(String name, String size, int count, Function(int) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Text(
                  size,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove, color: Colors.white, size: 18),
                  onPressed: count > 0 ? () => onChanged(count - 1) : null,
                ),
                Container(
                  width: 30,
                  alignment: Alignment.center,
                  child: Text(
                    count.toString(),
                    style: GoogleFonts.orbitron(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add, color: Colors.white, size: 18),
                  onPressed: count < 3 ? () => onChanged(count + 1) : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameRules() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.rule, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                'GAME RULES',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildToggleRule('💣 Allow Mines', _allowMines, (v) => setState(() => _allowMines = v)),
          _buildToggleRule('⚡ Allow Skills', _allowSkills, (v) => setState(() => _allowSkills = v)),
          const SizedBox(height: 16),
          Text(
            'Turn Time Limit',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [15, 30, 60, 0].map((time) {
              final isSelected = _timeLimit == time;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _timeLimit = time),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.primaryColor : Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      time == 0 ? 'None' : '${time}s',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (_selectedMode == GameMode.vsAI) ...[
            const SizedBox(height: 16),
            Text(
              'AI Difficulty',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildDifficultyChip(AIDifficulty.easy, 'Easy', AppTheme.successColor),
                _buildDifficultyChip(AIDifficulty.medium, 'Medium', AppTheme.warningColor),
                _buildDifficultyChip(AIDifficulty.hard, 'Hard', AppTheme.errorColor),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildToggleRule(String label, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.successColor,
          ),
        ],
      ),
    );
  }

  Widget _buildDifficultyChip(AIDifficulty difficulty, String label, Color color) {
    final isSelected = _aiDifficulty == difficulty;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _aiDifficulty = difficulty),
        child: Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStartButton() {
    final canStart = _getTotalShips() > 0;
    return GestureDetector(
      onTap: canStart ? _startGame : null,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: canStart
              ? const LinearGradient(colors: [Color(0xFF00B4DB), Color(0xFF0083B0)])
              : null,
          color: canStart ? null : Colors.grey,
          borderRadius: BorderRadius.circular(16),
          boxShadow: canStart
              ? [
                  BoxShadow(
                    color: const Color(0xFF00B4DB).withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 32),
            const SizedBox(width: 12),
            Text(
              'START GAME',
              style: GoogleFonts.orbitron(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 1000.ms).shimmer();
  }

  int _getTotalShips() {
    return _carrierCount + _battleshipCount + _cruiserCount + _submarineCount + _destroyerCount;
  }

  void _startGame() {
    if (_battleMode == BattleMode.commanders && _selectedCommander == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a Commander!'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    // ✅ FIX: Only pass roomId when JOINING (not creating)
    String? roomIdToPass;
    if (_selectedMode != GameMode.vsAI) {
      if (_isCreatingRoom) {
        // Create mode: Pass NULL so backend generates room ID
        roomIdToPass = null;
      } else {
        // Join mode: Pass the entered room ID
        roomIdToPass = _roomIdController.text.trim();
        if (roomIdToPass.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Please enter a Room ID to join!'),
              backgroundColor: AppTheme.errorColor,
            ),
          );
          return;
        }
      }
    }

    final config = GameConfig(
      mode: _selectedMode,
      roomId: roomIdToPass, // ✅ NULL for create, actual ID for join
      carrierCount: _carrierCount,
      battleshipCount: _battleshipCount,
      cruiserCount: _cruiserCount,
      submarineCount: _submarineCount,
      destroyerCount: _destroyerCount,
      allowMines: _allowMines,
      allowSkills: _battleMode == BattleMode.commanders, // Skills only in Commanders mode
      timeLimit: _timeLimit,
      aiDifficulty: _aiDifficulty,
      battleMode: _battleMode,
      commander: _selectedCommander,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BattleshipShipPlacementScreen(config: config),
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
          'SETUP HELP',
          style: GoogleFonts.orbitron(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _helpSection('Game Modes', [
                'VS AI: Play against computer',
                'LOCAL PVP: Hot-seat on same device',
                'ONLINE PVP: Create/join room with friends',
              ]),
              const SizedBox(height: 16),
              _helpSection('Fleet Config', [
                'Choose ship counts (0-3 each)',
                'More ships = longer game',
                'Balanced: 1 of each',
              ]),
              const SizedBox(height: 16),
              _helpSection('Rules', [
                'Mines: Deploy traps on your grid',
                'Skills: Special ship-based abilities',
                'Time Limit: Turn time constraint',
              ]),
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

  Widget _helpSection(String title, List<String> points) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF00B4DB),
          ),
        ),
        const SizedBox(height: 8),
        ...points.map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 4, left: 8),
              child: Text(
                '• $p',
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70),
              ),
            )),
      ],
    );
  }
}

// Enums
enum GameMode { vsAI, onlinePVP }
enum AIDifficulty { easy, medium, hard }
enum BattleMode { classic, commanders }

enum Commander {
  hawkins,  // Airstrike: Hit entire row/column
  schmidt,  // Torpedo: Travel until hit
  ferrara,  // Bombardment: 3×3 area
  wade,     // Volley: 5 cells at once
}

extension CommanderExtension on Commander {
  String get displayName {
    switch (this) {
      case Commander.hawkins: return 'Hawkins';
      case Commander.schmidt: return 'Schmidt';
      case Commander.ferrara: return 'Ferrara';
      case Commander.wade: return 'Wade';
    }
  }
  
  String get ability {
    switch (this) {
      case Commander.hawkins: return 'Airstrike';
      case Commander.schmidt: return 'Torpedo';
      case Commander.ferrara: return 'Bombardment';
      case Commander.wade: return 'Volley';
    }
  }
  
  String get icon {
    switch (this) {
      case Commander.hawkins: return '✈️';
      case Commander.schmidt: return '🚀';
      case Commander.ferrara: return '💥';
      case Commander.wade: return '🎯';
    }
  }
  
  int get energyCost {
    switch (this) {
      case Commander.hawkins: return 35;
      case Commander.schmidt: return 30;
      case Commander.ferrara: return 45;
      case Commander.wade: return 40;
    }
  }
}

// Config Model
class GameConfig {
  final GameMode mode;
  final String? roomId;
  final int carrierCount;
  final int battleshipCount;
  final int cruiserCount;
  final int submarineCount;
  final int destroyerCount;
  final bool allowMines;
  final bool allowSkills;
  final int timeLimit;
  final AIDifficulty aiDifficulty;
  final BattleMode battleMode;
  final Commander? commander;

  GameConfig({
    required this.mode,
    this.roomId,
    required this.carrierCount,
    required this.battleshipCount,
    required this.cruiserCount,
    required this.submarineCount,
    required this.destroyerCount,
    required this.allowMines,
    required this.allowSkills,
    required this.timeLimit,
    required this.aiDifficulty,
    required this.battleMode,
    this.commander,
  });
}

// Helper for uppercase text
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}

