import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/sudoku_models.dart';
import '../../../services/sudoku_service.dart';
import '../../../services/game_result_sync_service.dart';
import 'sudoku_setup_screen.dart';
import 'sudoku_main_screen.dart';

class SudokuResultScreen extends StatefulWidget {
  final SudokuGameState gameState;
  final bool isVictory;

  const SudokuResultScreen({
    super.key,
    required this.gameState,
    required this.isVictory,
  });

  @override
  State<SudokuResultScreen> createState() => _SudokuResultScreenState();
}

class _SudokuResultScreenState extends State<SudokuResultScreen> with TickerProviderStateMixin {
  late AnimationController _confettiController;
  late AnimationController _statsController;
  
  bool isNewRecord = false;
  Duration? previousBest;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _checkNewRecord();
    // ✅ NEW: Record game result for offline-first sync
    _recordGameResult();
    
    if (widget.isVictory) {
      _startCelebration();
    }
  }
  
  /// ✅ NEW: Lưu kết quả game (offline-first)
  Future<void> _recordGameResult() async {
    try {
      await GameResultSyncService().recordGameResult(
        gameType: 'sudoku',
        isWin: widget.isVictory,
        score: 0, // Sudoku không có score
        timeSeconds: widget.gameState.elapsedTime.inSeconds,
        errors: widget.gameState.errorsCount,
        hintsUsed: widget.gameState.hintsUsed,
        difficulty: widget.gameState.difficulty.name,
      );
      debugPrint('✅ [Sudoku] Game result recorded successfully');
    } catch (e) {
      debugPrint('❌ [Sudoku] Failed to record game result: $e');
      // Không crash app
    }
  }

  void _initializeAnimations() {
    _confettiController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    
    _statsController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
  }

  Future<void> _checkNewRecord() async {
    previousBest = await SudokuService.instance.getBestTime(widget.gameState.difficulty);
    
    if (previousBest == null || widget.gameState.elapsedTime < previousBest!) {
      setState(() {
        isNewRecord = true;
      });
    }
  }

  void _startCelebration() {
    _confettiController.repeat();
    _statsController.forward();
    
    // Haptic feedback
    HapticFeedback.heavyImpact();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _statsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Stack(
        children: [
          // Confetti animation
          if (widget.isVictory)
            CustomPaint(
              painter: ConfettiPainter(_confettiController.value),
              size: Size.infinite,
            ),
          
          // Main content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  _buildCompletedGrid(),
                  const SizedBox(height: 20),
                  _buildStatsSection(),
                  const SizedBox(height: 20),
                  if (isNewRecord) _buildNewRecordBanner(),
                  const SizedBox(height: 20),
                  _buildActionButtons(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: widget.isVictory
            ? const LinearGradient(
                colors: [Color(0xFF4CAF50), Color(0xFF8BC34A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : const LinearGradient(
                colors: [Color(0xFFF44336), Color(0xFFE57373)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (widget.isVictory ? Colors.green : Colors.red).withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            widget.isVictory ? '🎉 CONGRATULATIONS!' : '😔 KEEP TRYING!',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            widget.isVictory ? 'PUZZLE COMPLETED!' : 'Better luck next time!',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ).animate().scale(
      duration: 600.ms,
      curve: Curves.elasticOut,
    ).fadeIn();
  }

  Widget _buildCompletedGrid() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1565C0), width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: AspectRatio(
        aspectRatio: 1.0,
        child: _buildMiniGrid(),
      ),
    ).animate().slideY(
      begin: 0.3,
      duration: 800.ms,
      curve: Curves.easeOut,
    );
  }

  Widget _buildMiniGrid() {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 9,
        childAspectRatio: 1,
      ),
      itemCount: 81,
      itemBuilder: (context, index) {
        int row = index ~/ 9;
        int col = index % 9;
        int value = widget.gameState.currentBoard[row][col];
        bool isFixed = widget.gameState.isFixed[row][col];
        
        return Container(
          decoration: BoxDecoration(
            color: isFixed ? const Color(0xFFF5F5F5) : Colors.white,
            border: Border.all(
              color: _getCellBorderColor(row, col),
              width: _getCellBorderWidth(row, col),
            ),
          ),
          child: Center(
            child: Text(
              value.toString(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: isFixed ? FontWeight.bold : FontWeight.w600,
                color: isFixed ? Colors.black87 : const Color(0xFF1565C0),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getCellBorderColor(int row, int col) {
    if (row % 3 == 0 || col % 3 == 0) {
      return const Color(0xFF1565C0);
    }
    return Colors.grey.withValues(alpha: 0.3);
  }

  double _getCellBorderWidth(int row, int col) {
    if (row % 3 == 0 || col % 3 == 0) {
      return 1.5;
    }
    return 0.5;
  }

  Widget _buildStatsSection() {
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
        children: [
          const Text(
            '📊 GAME STATISTICS',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1565C0),
            ),
          ),
          const SizedBox(height: 16),
          _buildStatsGrid(),
        ],
      ),
    ).animate().slideX(
      begin: -0.3,
      duration: 1000.ms,
      curve: Curves.easeOut,
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildStatItem(
          '⏱️',
          'Time',
          SudokuService.instance.formatTime(widget.gameState.elapsedTime),
          const Color(0xFF42A5F5),
        ),
        _buildStatItem(
          '🎯',
          'Difficulty',
          DifficultySettings.settings[widget.gameState.difficulty]!.name,
          DifficultySettings.settings[widget.gameState.difficulty]!.color,
        ),
        _buildStatItem(
          '❌',
          'Errors',
          widget.gameState.errorsCount.toString(),
          widget.gameState.errorsCount > 0 ? const Color(0xFFF44336) : const Color(0xFF4CAF50),
        ),
        _buildStatItem(
          '💡',
          'Hints Used',
          widget.gameState.hintsUsed.toString(),
          const Color(0xFFFFD700),
        ),
      ],
    );
  }

  Widget _buildStatItem(String emoji, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewRecordBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            '🏆 NEW PERSONAL BEST! 🏆',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          if (previousBest != null) ...[
            const SizedBox(height: 4),
            Text(
              'Previous: ${SudokuService.instance.formatTime(previousBest!)}',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white70,
              ),
            ),
          ],
        ],
      ),
    ).animate().scale(
      duration: 800.ms,
      curve: Curves.elasticOut,
    ).shimmer(
      duration: 2000.ms,
      color: Colors.white.withValues(alpha: 0.3),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                '🆕 NEW GAME',
                const Color(0xFF4CAF50),
                _startNewGame,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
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
              child: _buildActionButton(
                '🏠 MAIN MENU',
                const Color(0xFF9C27B0),
                _goToMainMenu,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                '📤 SHARE',
                const Color(0xFFFF9800),
                _shareResult,
              ),
            ),
          ],
        ),
      ],
    ).animate().slideY(
      begin: 0.3,
      duration: 1200.ms,
      curve: Curves.easeOut,
    );
  }

  Widget _buildActionButton(String text, Color color, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 4,
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _startNewGame() async {
    SudokuGameState newGameState = await SudokuService.instance.createNewGame(
      widget.gameState.difficulty
    );
    
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => SudokuMainScreen(
            initialGameState: newGameState,
          ),
        ),
      );
    }
  }

  void _showStatistics() async {
    SudokuStats stats = await SudokuService.instance.getStats();
    
    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('📊 Your Statistics'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Moves: ${stats.totalMoves}'),
                Text('Total Play Time: ${stats.formatTime(stats.totalPlayTime)}'),
                Text('Total Hints Used: ${stats.totalHintsUsed}'),
                const SizedBox(height: 16),
                const Text('Best Times:', style: TextStyle(fontWeight: FontWeight.bold)),
                ...GameDifficulty.values.map((difficulty) {
                  Duration? time = stats.bestTimes[difficulty];
                  return Text(
                    '${DifficultySettings.settings[difficulty]!.name}: ${stats.formatTime(time)}'
                  );
                }),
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

  void _goToMainMenu() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const SudokuSetupScreen()),
      (route) => false,
    );
  }

  void _shareResult() {
    String shareText = widget.isVictory
        ? '🧩 I completed a Sudoku puzzle in ${SudokuService.instance.formatTime(widget.gameState.elapsedTime)}! Difficulty: ${DifficultySettings.settings[widget.gameState.difficulty]!.name} 🎯'
        : '🧩 I\'m practicing Sudoku! Join me in this amazing puzzle game! 🎯';
    
    // In a real app, you'd use share_plus package
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Share: $shareText'),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

// Confetti animation painter
class ConfettiPainter extends CustomPainter {
  final double animationValue;

  ConfettiPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.yellow,
      Colors.orange,
      Colors.purple,
    ];

    for (int i = 0; i < 50; i++) {
      final x = (i * 37) % size.width;
      final y = (animationValue * size.height + (i * 23) % 100) % size.height;
      
      paint.color = colors[i % colors.length];
      
      canvas.drawCircle(
        Offset(x, y),
        4 + (i % 3),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
