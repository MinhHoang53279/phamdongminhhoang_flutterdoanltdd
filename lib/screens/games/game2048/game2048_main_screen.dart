import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart' as animate;
import 'package:provider/provider.dart';
import '../../../models/game2048_models.dart';
import '../../../services/game2048_service.dart';
import '../../../providers/settings_provider.dart';
import '../../../services/audio_service.dart';
import 'widgets/game2048_grid.dart';
import 'game2048_result_screen.dart';
class Game2048MainScreen extends StatefulWidget {
  final int gridSize;
  final GameDifficulty difficulty;
  final int? savedGameId; // ✅ ID of saved game (if continuing)
  final Map<String, dynamic>? savedState; // ✅ Saved game state

  const Game2048MainScreen({
    super.key,
    required this.gridSize,
    required this.difficulty,
    this.savedGameId,
    this.savedState,
  });

  @override
  State<Game2048MainScreen> createState() => _Game2048MainScreenState();
}

class _Game2048MainScreenState extends State<Game2048MainScreen>
    with TickerProviderStateMixin {
  late Game2048State gameState;
  late GameHistory gameHistory;
  late Timer gameTimer;
  late AnimationController _scoreAnimationController;
  late AnimationController _tileAnimationController;
  
  int scoreIncrease = 0;
  bool isAnimating = false;

  @override
  void initState() {
    super.initState();
    _initializeGame();
    _initializeAnimations();
    _startGameTimer();
  }

  void _initializeGame() {
    // ✅ Load saved game if provided, otherwise create new
    if (widget.savedState != null) {
      try {
        gameState = Game2048State.fromJson(widget.savedState!);
        debugPrint('✅ Loaded saved game state');
      } catch (e) {
        debugPrint('❌ Failed to load saved state: $e, creating new game');
        gameState = Game2048Service.instance.createNewGame(
          widget.gridSize,
          widget.difficulty,
        );
      }
    } else {
      gameState = Game2048Service.instance.createNewGame(
        widget.gridSize,
        widget.difficulty,
      );
    }
    
    gameHistory = GameHistory();
    gameHistory.saveState(gameState);
  }

  void _initializeAnimations() {
    _scoreAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _tileAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
  }

  void _startGameTimer() {
    gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!gameState.isPaused && gameState.status == GameStatus.playing) {
        setState(() {
          gameState.elapsedTime += const Duration(seconds: 1);
        });
      }
    });
  }

  @override
  void dispose() {
    gameTimer.cancel();
    _scoreAnimationController.dispose();
    _tileAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8EF),
      appBar: _buildAppBar(),
      body: Focus(
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: GestureDetector(
          onPanEnd: _handlePanEnd,
          child: SafeArea(
            child: Column(
              children: [
                _buildScoreSection(),
                Expanded(
                  child: _buildGameArea(),
                ),
                _buildControlsSection(),
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: const Text(
        '2048',
        style: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Color(0xFF776E65),
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: Icon(
            gameState.isPaused ? Icons.play_arrow : Icons.pause,
            color: const Color(0xFF776E65),
          ),
          onPressed: _togglePause,
        ),
        IconButton(
          icon: const Icon(Icons.settings, color: Color(0xFF776E65)),
          onPressed: _showSettings,
        ),
      ],
    );
  }

  Widget _buildScoreSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildScoreBox(
              'SCORE',
              gameState.score,
              const Color(0xFFEDC22E),
              scoreIncrease > 0 ? '+$scoreIncrease' : null,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildScoreBox(
              'BEST',
              gameState.bestScore,
              const Color(0xFF8F7A66),
              null,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildScoreBox(
              'GOAL',
              gameState.goalTile,
              DifficultySettings.settings[widget.difficulty]!.color,
              null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreBox(String label, int value, Color color, String? increase) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Stack(
            alignment: Alignment.center,
            children: [
              Text(
                _formatNumber(value),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (increase != null)
                Positioned(
                  top: -20,
                  child: Text(
                    increase,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ).animate(controller: _scoreAnimationController)
                    .fadeIn()
                    .slideY(begin: 0, end: -1)
                    .then()
                    .fadeOut(),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGameArea() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Game Grid
          Expanded(
            child: Center(
              child: Game2048Grid(
                gridSize: widget.gridSize,
                board: gameState.board,
                onMove: _makeMove,
                isAnimating: isAnimating,
              ),
            ),
          ),
          
          // Victory/Game Over Message
          if (gameState.status != GameStatus.playing)
            Container(
              margin: const EdgeInsets.only(top: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: gameState.status == GameStatus.won
                    ? Colors.green.withValues(alpha: 0.1)
                    : Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: gameState.status == GameStatus.won
                      ? Colors.green
                      : Colors.red,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    gameState.status == GameStatus.won
                        ? '🎉 ${gameState.goalTile} ACHIEVED! 🎉'
                        : '💀 GAME OVER 💀',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: gameState.status == GameStatus.won
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    gameState.status == GameStatus.won
                        ? 'Continue playing to reach higher tiles!'
                        : 'No more moves available!',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn().scale(),
        ],
      ),
    );
  }

  Widget _buildControlsSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        children: [
          Text(
            '💡 Swipe to move tiles!',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }


  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Action Buttons Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildActionButton(
                '↩️ UNDO',
                gameHistory.canUndo,
                _undoMove,
              ),
              _buildActionButton(
                '↪️ REDO',
                gameHistory.canRedo,
                _redoMove,
              ),
              _buildActionButton(
                '🔄 RESTART',
                true,
                _restartGame,
              ),
              _buildActionButton(
                '💾 SAVE',
                true,
                _saveGame,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Game Stats
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('📊', 'Moves', gameState.moveCount.toString()),
                _buildStatItem('⏱️', 'Time', _formatTime(gameState.elapsedTime)),
                _buildStatItem('🎯', 'Best Tile', Game2048Service.instance.getHighestTile(gameState.board).toString()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String text, bool enabled, VoidCallback onPressed) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: GestureDetector(
        onTap: enabled ? onPressed : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF8F7A66),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String icon, String label, String value) {
    return Column(
      children: [
        Text(
          icon,
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF776E65),
          ),
        ),
      ],
    );
  }

  // Game Logic Methods
  void _makeMove(Direction direction) {
    if (isAnimating || gameState.status == GameStatus.lost) return;

    final oldScore = gameState.score;
    gameHistory.saveState(gameState);
    
    setState(() {
      isAnimating = true;
      gameState = Game2048Service.instance.makeMove(gameState, direction);
      scoreIncrease = gameState.score - oldScore;
    });

    // ✅ Audio & Haptic feedback on move
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    if (scoreIncrease > 0) {
      settings.playSFX(SoundEffect.puzzleMove);
      settings.playHaptic(HapticType.light);
      
      _scoreAnimationController.forward().then((_) {
        _scoreAnimationController.reset();
        setState(() {
          scoreIncrease = 0;
        });
      });
    } else {
      // No move was possible - error feedback
      settings.playSFX(SoundEffect.error);
      settings.playHaptic(HapticType.heavy);
    }

    // Animation delay
    Future.delayed(const Duration(milliseconds: 200), () {
      setState(() {
        isAnimating = false;
      });
      
      // Check win condition
      if (!gameState.hasWon && Game2048Service.instance.hasWon(gameState.board, gameState.goalTile)) {
        setState(() {
          gameState.hasWon = true;
          gameState.status = GameStatus.won;
        });
        _showResultScreen(true);
      }

      // Check lose condition
      if (!Game2048Service.instance.canMove(gameState.board)) {
        setState(() {
          gameState.status = GameStatus.lost;
        });
        _showResultScreen(false);
      }
    });

    _saveGame();
  }

  void _undoMove() {
    final previousState = gameHistory.undo();
    if (previousState != null) {
      setState(() {
        gameState = previousState;
      });
    }
  }

  void _redoMove() {
    final nextState = gameHistory.redo();
    if (nextState != null) {
      setState(() {
        gameState = nextState;
      });
    }
  }

  void _restartGame() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restart Game'),
        content: const Text('Are you sure you want to restart? Your current progress will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _initializeGame();
              setState(() {});
            },
            child: const Text('Restart'),
          ),
        ],
      ),
    );
  }

  void _saveGame() {
    Game2048Service.instance.saveGame(gameState);
    Game2048Service.instance.saveBestScore(widget.gridSize, gameState.score);
  }

  void _togglePause() {
    setState(() {
      gameState.isPaused = !gameState.isPaused;
      if (gameState.isPaused) {
        gameState.status = GameStatus.paused;
      } else if (gameState.status == GameStatus.paused) {
        gameState.status = GameStatus.playing;
      }
    });
  }

  void _showSettings() {
    // TODO: Implement settings dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings coming soon!')),
    );
  }

  void _showResultScreen(bool isVictory) {
    // ✅ Audio & Haptic feedback on game end
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    if (isVictory) {
      settings.playSFX(SoundEffect.win);
      settings.playHaptic(HapticType.heavy);
    } else {
      settings.playSFX(SoundEffect.lose);
      settings.playHaptic(HapticType.medium);
    }
    
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => Game2048ResultScreen(
              gameState: gameState,
              isVictory: isVictory,
              gridSize: widget.gridSize,
              difficulty: widget.difficulty,
            ),
          ),
        );
      }
    });
  }

  // Input Handlers
  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent) {
      switch (event.logicalKey) {
        case LogicalKeyboardKey.arrowUp:
          _makeMove(Direction.up);
          return KeyEventResult.handled;
        case LogicalKeyboardKey.arrowDown:
          _makeMove(Direction.down);
          return KeyEventResult.handled;
        case LogicalKeyboardKey.arrowLeft:
          _makeMove(Direction.left);
          return KeyEventResult.handled;
        case LogicalKeyboardKey.arrowRight:
          _makeMove(Direction.right);
          return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  void _handlePanEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond;
    const minVelocity = 500.0;

    if (velocity.dx.abs() > velocity.dy.abs()) {
      // Horizontal swipe
      if (velocity.dx > minVelocity) {
        _makeMove(Direction.right);
      } else if (velocity.dx < -minVelocity) {
        _makeMove(Direction.left);
      }
    } else {
      // Vertical swipe
      if (velocity.dy > minVelocity) {
        _makeMove(Direction.down);
      } else if (velocity.dy < -minVelocity) {
        _makeMove(Direction.up);
      }
    }
  }

  // Utility Methods
  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }

  String _formatTime(Duration duration) {
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
