import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/api_constants.dart' show GameType;
import '../../../models/rubik_models.dart';
import '../../../services/rubik_service.dart';
import '../../../services/game_progress_service.dart';
import 'rubik_main_screen.dart';

class RubikSetupScreen extends StatefulWidget {
  const RubikSetupScreen({super.key});

  @override
  State<RubikSetupScreen> createState() => _RubikSetupScreenState();
}

class _RubikSetupScreenState extends State<RubikSetupScreen> {
  GameDifficulty selectedDifficulty = GameDifficulty.medium;
  Map<GameDifficulty, Duration> bestTimes = {};
  bool isLoading = false;
  Map<String, dynamic>? activeGame; // ✅ Active game from backend

  @override
  void initState() {
    super.initState();
    _loadBestTimes();
    _checkActiveGame(); // ✅ Check for active game
  }

  Future<void> _loadBestTimes() async {
    bestTimes = await RubikService.instance.getAllBestTimes();
    if (mounted) setState(() {});
  }
  
  // ✅ Check if there's an active game
  Future<void> _checkActiveGame() async {
    try {
      final game = await GameProgressService().getActiveGameByType(GameType.rubik);
      setState(() {
        activeGame = game;
      });
      debugPrint('Active Rubik game: ${game != null ? 'Found (ID: ${game['id']})' : 'None'}');
    } catch (e) {
      debugPrint('Failed to check active game: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF424242),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'RUBIK\'S CUBE',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildDifficultySelection(),
            const SizedBox(height: 20),
            _buildGameModes(),
            const SizedBox(height: 20),
            _buildBestTimes(),
            const SizedBox(height: 20),
            _buildCubePatterns(),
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
          const Row(
            children: [
              Icon(Icons.tune, color: Color(0xFF1565C0), size: 24),
              SizedBox(width: 8),
              Text(
                'DIFFICULTY SELECTION',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1565C0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...GameDifficulty.values.map((difficulty) => 
            _buildDifficultyOption(difficulty)
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.3, end: 0);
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    settings.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? settings.color : Colors.grey[600],
                    ),
                  ),
                  Text(
                    settings.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: settings.color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${settings.shuffleCount} moves',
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
          const Row(
            children: [
              Icon(Icons.games, color: Color(0xFF1565C0), size: 24),
              SizedBox(width: 8),
              Text(
                'GAME MODES',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1565C0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // ✅ Continue button (only if active game exists)
          if (activeGame != null) ...[
            _buildModeButton(
              '▶️ CONTINUE CUBE',
              const Color(0xFF4CAF50),
              _continueGame,
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: _buildModeButton(
                  '🆕 NEW CUBE',
                  const Color(0xFF66BB6A),
                  _startNewGame,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildModeButton(
                  '📊 STATISTICS',
                  const Color(0xFF2196F3),
                  _showStatistics,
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
                  const Color(0xFFFF9800),
                  _showLeaderboard,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildModeButton(
                  '❓ TUTORIAL',
                  const Color(0xFF9C27B0),
                  _showTutorial,
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms, delay: 200.ms).slideY(begin: 0.3, end: 0);
  }

  Widget _buildModeButton(String text, Color color, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        elevation: 2,
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildBestTimes() {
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
          const Row(
            children: [
              Icon(Icons.timer, color: Color(0xFF1565C0), size: 24),
              SizedBox(width: 8),
              Text(
                'YOUR BEST TIMES',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1565C0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildTimeItem('Easy', GameDifficulty.easy),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTimeItem('Medium', GameDifficulty.medium),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildTimeItem('Hard', GameDifficulty.hard),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTimeItem('Expert', GameDifficulty.expert),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms, delay: 400.ms).slideY(begin: 0.3, end: 0);
  }

  Widget _buildTimeItem(String label, GameDifficulty difficulty) {
    Duration? time = bestTimes[difficulty];
    bool isCurrentDifficulty = difficulty == selectedDifficulty;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCurrentDifficulty 
            ? DifficultySettings.settings[difficulty]!.color.withValues(alpha: 0.1)
            : const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8),
        border: isCurrentDifficulty 
            ? Border.all(color: DifficultySettings.settings[difficulty]!.color, width: 2)
            : null,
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
            time != null ? RubikService.instance.formatTime(time) : '--:--',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isCurrentDifficulty 
                  ? DifficultySettings.settings[difficulty]!.color
                  : const Color(0xFF424242),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCubePatterns() {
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
          const Row(
            children: [
              Icon(Icons.view_in_ar, color: Color(0xFF1565C0), size: 24),
              SizedBox(width: 8),
              Text(
                'CUBE PATTERNS',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1565C0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildPatternItem('🌈', 'Scrambled', Colors.orange),
              _buildPatternItem('❌', 'Cross', Colors.blue),
              _buildPatternItem('✅', 'Solved', Colors.green),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms, delay: 600.ms).slideY(begin: 0.3, end: 0);
  }

  Widget _buildPatternItem(String emoji, String label, Color color) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Center(
            child: Text(
              emoji,
              style: const TextStyle(fontSize: 24),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  // ✅ Continue active game
  void _continueGame() async {
    if (activeGame == null) return;
    
    setState(() {
      isLoading = true;
    });
    
    try {
      // Load the game from backend via service
      final gameId = activeGame!['id'] as int;
      final savedState = await GameProgressService().loadGameProgress(gameId);
      
      if (savedState != null && mounted) {
        // Create new game from saved difficulty, then we'll manually restore state
        final difficultyName = savedState['difficulty'] ?? savedState['gameState']?['difficulty'] ?? 'medium';
        final difficulty = GameDifficulty.values.firstWhere(
          (d) => d.name == difficultyName,
          orElse: () => GameDifficulty.medium,
        );
        
        // For now, create a new game with same difficulty
        // Backend should handle restoring the exact state
        final gameState = await RubikService.instance.createNewGame(difficulty);
        
        if (mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => RubikMainScreen(
                initialGameState: gameState,
              ),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Failed to continue game: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load saved game')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _startNewGame() async {
    setState(() {
      isLoading = true;
    });

    try {
      RubikGameState gameState = await RubikService.instance.createNewGame(selectedDifficulty);
      
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => RubikMainScreen(
              initialGameState: gameState,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating game: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _showStatistics() async {
    RubikStats stats = await RubikService.instance.getStats();
    
    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('📊 Statistics'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Moves: ${stats.totalMoves}'),
                Text('Total Play Time: ${stats.formatTime(stats.totalPlayTime)}'),
                const SizedBox(height: 16),
                const Text('Completion Rates:', style: TextStyle(fontWeight: FontWeight.bold)),
                ...GameDifficulty.values.map((difficulty) {
                  double rate = stats.getCompletionRate(difficulty);
                  return Text(
                    '${DifficultySettings.settings[difficulty]!.name}: ${(rate * 100).toStringAsFixed(1)}%'
                  );
                }),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  void _showLeaderboard() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Check Leaderboard in the main menu!')),
    );
  }

  void _showTutorial() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tutorial coming soon!')),
    );
  }
}
