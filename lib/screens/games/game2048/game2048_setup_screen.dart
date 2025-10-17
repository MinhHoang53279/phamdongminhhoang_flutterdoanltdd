import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/api_constants.dart' show GameType;
import '../../../models/game2048_models.dart';
import '../../../services/game2048_service.dart';
import '../../../services/game_progress_service.dart';
import 'game2048_main_screen.dart';

class Game2048SetupScreen extends StatefulWidget {
  const Game2048SetupScreen({super.key});

  @override
  State<Game2048SetupScreen> createState() => _Game2048SetupScreenState();
}

class _Game2048SetupScreenState extends State<Game2048SetupScreen> {
  int selectedGridSize = 4;
  GameDifficulty selectedDifficulty = GameDifficulty.medium;
  Map<int, int> bestScores = {};
  bool isLoading = true;
  Map<String, dynamic>? activeGame; // ✅ Active game from backend

  @override
  void initState() {
    super.initState();
    _loadBestScores();
    _checkActiveGame(); // ✅ Check for active game
  }

  Future<void> _loadBestScores() async {
    final scores = await Game2048Service.instance.getAllBestScores();
    setState(() {
      bestScores = scores;
      isLoading = false;
    });
  }
  
  // ✅ Check if there's an active game
  Future<void> _checkActiveGame() async {
    try {
      final game = await GameProgressService().getActiveGameByType(GameType.game2048);
      setState(() {
        activeGame = game;
      });
      debugPrint('Active 2048 game: ${game != null ? 'Found (ID: ${game['id']})' : 'None'}');
    } catch (e) {
      debugPrint('Failed to check active game: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8EF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          '2048 Game',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF776E65),
          ),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildGridSizeSelection(),
                  const SizedBox(height: 30),
                  _buildDifficultySelection(),
                  const SizedBox(height: 30),
                  _buildGameModes(),
                  const SizedBox(height: 30),
                  _buildBestScores(),
                ],
              ),
            ),
    );
  }

  Widget _buildGridSizeSelection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.grid_3x3, color: Color(0xFF776E65)),
              const SizedBox(width: 8),
              const Text(
                'GRID SIZE SELECTION',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF776E65),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildGridSizeOption(4, 'Classic', true),
          _buildGridSizeOption(5, 'Extended', false),
          _buildGridSizeOption(6, 'Challenge', false),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.3, end: 0);
  }

  Widget _buildGridSizeOption(int size, String label, bool isDefault) {
    final isSelected = selectedGridSize == size;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedGridSize = size;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEDC22E).withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? const Color(0xFFEDC22E) : Colors.grey.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: isSelected ? const Color(0xFFEDC22E) : Colors.grey,
            ),
            const SizedBox(width: 12),
            Text(
              '${size}x$size ($label)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? const Color(0xFF776E65) : Colors.grey[600],
              ),
            ),
            if (isDefault) ...[
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDC22E),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'DEFAULT',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDifficultySelection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tune, color: Color(0xFF776E65)),
              const SizedBox(width: 8),
              const Text(
                'DIFFICULTY SELECTION',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF776E65),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...GameDifficulty.values.map((difficulty) => _buildDifficultyOption(difficulty)),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms, delay: 200.ms).slideY(begin: 0.3, end: 0);
  }

  Widget _buildDifficultyOption(GameDifficulty difficulty) {
    final isSelected = selectedDifficulty == difficulty;
    final settings = DifficultySettings.settings[difficulty]!;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedDifficulty = difficulty;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? settings.color.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? settings.color : Colors.grey.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: isSelected ? settings.color : Colors.grey,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                settings.name,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? settings.color : Colors.grey[600],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: settings.color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                settings.goalTile.toString(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: settings.color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameModes() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.games, color: Color(0xFF776E65)),
              const SizedBox(width: 8),
              const Text(
                'GAME MODES',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF776E65),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // ✅ Continue button (only if active game exists)
          if (activeGame != null) ...[
            _buildModeButton(
              '▶️ CONTINUE GAME',
              const Color(0xFF4CAF50),
              () => _continueGame(),
              isFullWidth: true,
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: _buildModeButton(
                  '🆕 NEW GAME',
                  const Color(0xFFEDC22E),
                  () => _startNewGame(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildModeButton(
                  '📊 STATISTICS',
                  const Color(0xFF776E65),
                  () => _showStatistics(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildModeButton(
                  '🏆 LEADERBOARD',
                  const Color(0xFFF67C5F),
                  () => _showLeaderboard(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildModeButton(
                  '❓ TUTORIAL',
                  const Color(0xFF8F7A66),
                  () => _showTutorial(),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms, delay: 400.ms).slideY(begin: 0.3, end: 0);
  }

  Widget _buildModeButton(String text, Color color, VoidCallback onPressed, {bool isFullWidth = false}) {
    final button = ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 2,
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
      ),
    );
    
    return isFullWidth ? button : button;
  }

  Widget _buildBestScores() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.trending_up, color: Color(0xFF776E65)),
              const SizedBox(width: 8),
              const Text(
                'YOUR BEST SCORES',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF776E65),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildScoreItem('4x4', bestScores[4] ?? 0),
              _buildScoreItem('5x5', bestScores[5] ?? 0),
              _buildScoreItem('6x6', bestScores[6] ?? 0),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: _buildScoreItem(
              'Best Tile',
              _getHighestTileFromScores(),
              isHighlight: true,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms, delay: 600.ms).slideY(begin: 0.3, end: 0);
  }

  Widget _buildScoreItem(String label, int score, {bool isHighlight = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isHighlight ? const Color(0xFFEDC22E).withValues(alpha: 0.2) : const Color(0xFFFAF8EF),
        borderRadius: BorderRadius.circular(8),
        border: isHighlight ? Border.all(color: const Color(0xFFEDC22E), width: 2) : null,
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _formatScore(score),
            style: TextStyle(
              fontSize: isHighlight ? 18 : 16,
              fontWeight: FontWeight.bold,
              color: isHighlight ? const Color(0xFFEDC22E) : const Color(0xFF776E65),
            ),
          ),
        ],
      ),
    );
  }

  String _formatScore(int score) {
    if (score >= 1000000) {
      return '${(score / 1000000).toStringAsFixed(1)}M';
    } else if (score >= 1000) {
      return '${(score / 1000).toStringAsFixed(1)}K';
    }
    return score.toString();
  }

  int _getHighestTileFromScores() {
    // This is a simplified calculation - in a real app you'd store the actual highest tile
    final maxScore = bestScores.values.fold(0, (max, score) => score > max ? score : max);
    if (maxScore >= 100000) return 4096;
    if (maxScore >= 50000) return 2048;
    if (maxScore >= 20000) return 1024;
    if (maxScore >= 5000) return 512;
    return 256;
  }

  void _startNewGame() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Game2048MainScreen(
          gridSize: selectedGridSize,
          difficulty: selectedDifficulty,
        ),
      ),
    );
  }
  
  // ✅ Continue active game
  void _continueGame() async {
    if (activeGame == null) return;
    
    try {
      final gameId = activeGame!['id'] as int;
      final savedState = activeGame!['gameState'] ?? activeGame!['state'];
      
      // Extract grid size and difficulty from saved game
      final gridSize = savedState['gridSize'] ?? selectedGridSize;
      final difficultyName = savedState['difficulty'] ?? 'medium';
      final difficulty = GameDifficulty.values.firstWhere(
        (d) => d.name == difficultyName,
        orElse: () => GameDifficulty.medium,
      );
      
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => Game2048MainScreen(
            gridSize: gridSize,
            difficulty: difficulty,
            savedGameId: gameId, // ✅ Pass game ID to load state
            savedState: savedState, // ✅ Pass saved state
          ),
        ),
      );
    } catch (e) {
      debugPrint('Failed to continue game: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load saved game')),
      );
    }
  }

  void _showStatistics() {
    // TODO: Implement statistics screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Statistics coming soon!')),
    );
  }

  void _showLeaderboard() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Check Leaderboard in the main menu!')),
    );
  }

  void _showTutorial() {
    // TODO: Implement tutorial screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tutorial coming soon!')),
    );
  }
}
