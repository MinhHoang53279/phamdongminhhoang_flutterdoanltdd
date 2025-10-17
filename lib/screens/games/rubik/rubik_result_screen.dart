import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/rubik_models.dart';
import '../../../services/rubik_service.dart';
import '../../../services/game_result_sync_service.dart';
import 'widgets/rubik_cube_3d.dart';
import 'rubik_setup_screen.dart';
import 'rubik_main_screen.dart';

class RubikResultScreen extends StatefulWidget {
  final RubikGameState gameState;
  final bool isVictory;

  const RubikResultScreen({
    super.key,
    required this.gameState,
    required this.isVictory,
  });

  @override
  State<RubikResultScreen> createState() => _RubikResultScreenState();
}

class _RubikResultScreenState extends State<RubikResultScreen> with TickerProviderStateMixin {
  late AnimationController _confettiController;
  late AnimationController _cubeController;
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
        gameType: 'rubik',
        isWin: widget.isVictory,
        score: 0, // Rubik không có score
        timeSeconds: widget.gameState.elapsedTime.inSeconds,
        moves: widget.gameState.moveHistory.length, // ✅ FIX: Use moveHistory.length
        difficulty: widget.gameState.difficulty.name, // ✅ FIX: Use difficulty.name directly
      );
      debugPrint('✅ [Rubik] Game result recorded successfully');
    } catch (e) {
      debugPrint('❌ [Rubik] Failed to record game result: $e');
      // Không crash app
    }
  }

  void _initializeAnimations() {
    _confettiController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    
    _cubeController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _statsController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
  }

  Future<void> _checkNewRecord() async {
    previousBest = await RubikService.instance.getBestTime(widget.gameState.difficulty);
    
    if (previousBest == null || widget.gameState.elapsedTime < previousBest!) {
      setState(() {
        isNewRecord = true;
      });
    }
  }

  void _startCelebration() {
    _confettiController.repeat();
    _cubeController.forward();
    _statsController.forward();
    
    // Haptic feedback
    HapticFeedback.heavyImpact();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _cubeController.dispose();
    _statsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF424242),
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
                  _buildCubeDisplay(),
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
            widget.isVictory ? '🎉 CUBE SOLVED! 🎉' : '😔 KEEP TRYING! 😔',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          if (widget.isVictory) ...[
            const SizedBox(height: 8),
            const Text(
              'Congratulations! You solved the Rubik\'s Cube!',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    ).animate().scale(
      duration: 600.ms,
      curve: Curves.elasticOut,
    ).fadeIn();
  }

  Widget _buildCubeDisplay() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: AnimatedBuilder(
        animation: _cubeController,
        builder: (context, child) {
          return Transform.rotate(
            angle: _cubeController.value * 2 * 3.14159,
            child: RubikCube3D(
              cubeState: widget.gameState.cubeState,
              rotationX: widget.gameState.rotationX,
              rotationY: widget.gameState.rotationY + _cubeController.value * 2,
              zoom: 1.0 + _cubeController.value * 0.2,
              onRotationChanged: (_, __) {},
              onZoomChanged: (_) {},
              onFaceRotated: (_, __) {},
            ),
          );
        },
      ),
    ).animate().slideY(
      begin: 0.3,
      duration: 800.ms,
      curve: Curves.easeOut,
    );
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
          RubikService.instance.formatTime(widget.gameState.elapsedTime),
          const Color(0xFF42A5F5),
        ),
        _buildStatItem(
          '📝',
          'Moves',
          widget.gameState.moveHistory.length.toString(),
          const Color(0xFF66BB6A),
        ),
        _buildStatItem(
          '🎯',
          'Difficulty',
          DifficultySettings.settings[widget.gameState.difficulty]!.name,
          DifficultySettings.settings[widget.gameState.difficulty]!.color,
        ),
        _buildStatItem(
          '⭐',
          'Score',
          _calculateScore().toString(),
          const Color(0xFFFFB74D),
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
              'Previous: ${RubikService.instance.formatTime(previousBest!)}',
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
                '🆕 NEW CUBE',
                const Color(0xFF4CAF50),
                _startNewCube,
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

  int _calculateScore() {
    // Simple scoring algorithm
    int baseScore = widget.isVictory ? 1000 : 0;
    int timeBonus = math.max(0, 300 - widget.gameState.elapsedTime.inSeconds);
    int moveBonus = math.max(0, 100 - widget.gameState.moveHistory.length);
    int difficultyMultiplier = widget.gameState.difficulty.index + 1;
    
    return (baseScore + timeBonus + moveBonus) * difficultyMultiplier;
  }

  void _startNewCube() async {
    RubikGameState newGameState = await RubikService.instance.createNewGame(
      widget.gameState.difficulty
    );
    
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => RubikMainScreen(
            initialGameState: newGameState,
          ),
        ),
      );
    }
  }

  void _showStatistics() async {
    RubikStats stats = await RubikService.instance.getStats();
    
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
      MaterialPageRoute(builder: (context) => const RubikSetupScreen()),
      (route) => false,
    );
  }

  void _shareResult() {
    String shareText = widget.isVictory
        ? '🎉 I solved a Rubik\'s Cube in ${RubikService.instance.formatTime(widget.gameState.elapsedTime)} with ${widget.gameState.moveHistory.length} moves! 🎲'
        : '🎲 I\'m practicing with Rubik\'s Cube! Join me in this amazing puzzle game! 🧩';
    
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
