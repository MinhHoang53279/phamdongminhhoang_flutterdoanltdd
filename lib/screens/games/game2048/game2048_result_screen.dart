import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart' as animate;
import '../../../models/game2048_models.dart';
import '../../../services/game2048_service.dart';
import '../../../services/game_result_sync_service.dart';
import 'game2048_setup_screen.dart';
import 'game2048_main_screen.dart';

class Game2048ResultScreen extends StatefulWidget {
  final Game2048State gameState;
  final bool isVictory;
  final int gridSize;
  final GameDifficulty difficulty;

  const Game2048ResultScreen({
    super.key,
    required this.gameState,
    required this.isVictory,
    required this.gridSize,
    required this.difficulty,
  });

  @override
  State<Game2048ResultScreen> createState() => _Game2048ResultScreenState();
}

class _Game2048ResultScreenState extends State<Game2048ResultScreen>
    with TickerProviderStateMixin {
  late AnimationController _confettiController;
  late AnimationController _scoreController;
  bool isNewHighScore = false;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _checkHighScore();
    // ✅ NEW: Record game result for offline-first sync
    _recordGameResult();
  }
  
  /// ✅ NEW: Lưu kết quả game (offline-first)
  Future<void> _recordGameResult() async {
    try {
      await GameResultSyncService().recordGameResult(
        gameType: '2048',
        isWin: widget.isVictory,
        score: widget.gameState.score,
        timeSeconds: widget.gameState.elapsedTime.inSeconds,
        moves: widget.gameState.moveCount,
        difficulty: widget.difficulty.name,
      );
      debugPrint('✅ [2048] Game result recorded successfully');
    } catch (e) {
      debugPrint('❌ [2048] Failed to record game result: $e');
      // Không crash app
    }
  }

  void _initializeAnimations() {
    _confettiController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    _scoreController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    if (widget.isVictory) {
      _confettiController.repeat();
    }
    _scoreController.forward();
  }

  Future<void> _checkHighScore() async {
    final bestScore = await Game2048Service.instance.getBestScore(widget.gridSize);
    setState(() {
      isNewHighScore = widget.gameState.score > bestScore;
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _scoreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8EF),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: widget.isVictory
                ? [const Color(0xFFFAF8EF), const Color(0xFFE8F5E8)]
                : [const Color(0xFFFAF8EF), const Color(0xFFFDE8E8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              if (widget.isVictory) _buildConfetti(),
              _buildContent(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConfetti() {
    return AnimatedBuilder(
      animation: _confettiController,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: ConfettiPainter(_confettiController.value),
        );
      },
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 40),
          _buildHeader(),
          const SizedBox(height: 30),
          _buildGameBoard(),
          const SizedBox(height: 30),
          _buildScoreSection(),
          const SizedBox(height: 30),
          if (!widget.isVictory) _buildStatistics(),
          const SizedBox(height: 30),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Text(
          widget.isVictory ? '🎉 YOU WIN! 🎉' : 'GAME OVER',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: widget.isVictory ? Colors.green : Colors.red,
          ),
        ).animate().fadeIn().scale(),
        const SizedBox(height: 8),
        Text(
          widget.isVictory
              ? '${widget.gameState.goalTile} ACHIEVED!'
              : 'No more moves!',
          style: TextStyle(
            fontSize: 18,
            color: Colors.grey[600],
          ),
        ).animate().fadeIn(delay: 300.ms),
      ],
    );
  }

  Widget _buildGameBoard() {
    final tileSize = 60.0;
    final gridSize = widget.gridSize;
    final boardSize = (tileSize * gridSize) + ((gridSize + 1) * 8);

    return Container(
      width: boardSize,
      height: boardSize,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFBBADA0),
        borderRadius: BorderRadius.circular(10),
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: gridSize,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: gridSize * gridSize,
        itemBuilder: (context, index) {
          final row = index ~/ gridSize;
          final col = index % gridSize;
          final value = widget.gameState.board[row][col];

          return Container(
            decoration: BoxDecoration(
              color: value == 0
                  ? const Color(0xFFCDC1B4)
                  : TileStyle.getStyle(value).backgroundColor,
              borderRadius: BorderRadius.circular(6),
              border: value == widget.gameState.goalTile && widget.isVictory
                  ? Border.all(color: const Color(0xFFFFD700), width: 3)
                  : null,
            ),
            child: Center(
              child: value == 0
                  ? null
                  : Text(
                      value.toString(),
                      style: TextStyle(
                        color: TileStyle.getStyle(value).textColor,
                        fontSize: _getFontSize(value, tileSize),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ).animate()
            .scale(
              delay: (index * 30).ms,
              duration: 300.ms,
              curve: Curves.easeOutBack,
            );
        },
      ),
    ).animate().fadeIn(delay: 600.ms);
  }

  Widget _buildScoreSection() {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildScoreItem(
                '🎯 Final Score',
                widget.gameState.score,
                const Color(0xFFEDC22E),
              ),
              _buildScoreItem(
                '🏆 Best Score',
                widget.gameState.bestScore,
                const Color(0xFF8F7A66),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildScoreItem(
                '🎲 Best Tile',
                Game2048Service.instance.getHighestTile(widget.gameState.board),
                const Color(0xFFF67C5F),
              ),
              _buildScoreItem(
                '📊 Total Moves',
                widget.gameState.moveCount,
                const Color(0xFF776E65),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildScoreItem(
            '⏱️ Time Played',
            _formatTime(widget.gameState.elapsedTime),
            const Color(0xFF4ECDC4),
            isTime: true,
          ),
          if (isNewHighScore) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD700).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFFD700)),
              ),
              child: const Text(
                '🏆 NEW HIGH SCORE! 🏆',
                style: TextStyle(
                  color: Colors.orange,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ).animate().fadeIn().scale(),
          ],
        ],
      ),
    ).animate().fadeIn(delay: 900.ms);
  }

  Widget _buildScoreItem(String label, dynamic value, Color color, {bool isTime = false}) {
    return Column(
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
        AnimatedBuilder(
          animation: _scoreController,
          builder: (context, child) {
            final animatedValue = isTime
                ? value
                : (value is int ? (value * _scoreController.value).round() : value);
            return Text(
              isTime ? animatedValue.toString() : _formatNumber(animatedValue),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatistics() {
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
          const Text(
            '📈 STATISTICS',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF776E65),
            ),
          ),
          const SizedBox(height: 16),
          _buildStatisticsTable(),
        ],
      ),
    ).animate().fadeIn(delay: 1200.ms);
  }

  Widget _buildStatisticsTable() {
    final totalTiles = widget.gameState.tileStats.values.fold(0, (sum, count) => sum + count);
    
    return Column(
      children: [
        Row(
          children: [
            const Expanded(
              flex: 2,
              child: Text('Tile', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const Expanded(
              child: Text('Count', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const Expanded(
              child: Text('Percentage', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const Divider(),
        ...widget.gameState.tileStats.entries.map((entry) {
          final percentage = totalTiles > 0 ? (entry.value / totalTiles * 100) : 0.0;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(entry.key.toString()),
                ),
                Expanded(
                  child: Text(entry.value.toString()),
                ),
                Expanded(
                  child: Text('${percentage.toStringAsFixed(1)}%'),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                widget.isVictory ? '▶️ CONTINUE' : '🔄 TRY AGAIN',
                widget.isVictory ? Colors.green : const Color(0xFFEDC22E),
                _continueOrRetry,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildActionButton(
                '🔄 NEW GAME',
                const Color(0xFF8F7A66),
                _newGame,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                '📊 STATISTICS',
                const Color(0xFF776E65),
                _showStatistics,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildActionButton(
                '🏠 MAIN MENU',
                const Color(0xFFF67C5F),
                _goToMainMenu,
              ),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(delay: 1500.ms);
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
        elevation: 2,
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

  // Action Methods
  void _continueOrRetry() {
    if (widget.isVictory) {
      // Continue playing
      final newState = widget.gameState.copy();
      newState.status = GameStatus.playing;
      newState.continueAfterWin = true;
      
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => Game2048MainScreen(
            gridSize: widget.gridSize,
            difficulty: widget.difficulty,
          ),
        ),
      );
    } else {
      // Try again
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => Game2048MainScreen(
            gridSize: widget.gridSize,
            difficulty: widget.difficulty,
          ),
        ),
      );
    }
  }

  void _newGame() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const Game2048SetupScreen(),
      ),
    );
  }

  void _showStatistics() {
    // TODO: Implement statistics screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Statistics screen coming soon!')),
    );
  }

  void _goToMainMenu() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  // Utility Methods
  double _getFontSize(int value, double tileSize) {
    final baseSize = tileSize * 0.3;
    final valueLength = value.toString().length;
    
    if (valueLength <= 2) return baseSize;
    if (valueLength == 3) return baseSize * 0.8;
    if (valueLength == 4) return baseSize * 0.65;
    return baseSize * 0.5;
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }

  String _formatTime(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

// Custom painter for confetti effect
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
      paint.color = colors[i % colors.length];
      
      final x = (size.width * (i % 10) / 10) + 
                (50 * (animationValue * 2 - 1) * (i % 2 == 0 ? 1 : -1));
      final y = (size.height * animationValue) % size.height;
      
      canvas.drawCircle(
        Offset(x, y),
        3 + (i % 3),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
