import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../models/rubik_models.dart';
import '../../../services/rubik_service.dart';
import 'widgets/rubik_cube_3d.dart';
import 'widgets/move_controls.dart';
import 'widgets/solve_progress.dart' as progress_widget;
import 'rubik_result_screen.dart';

class RubikMainScreen extends StatefulWidget {
  final RubikGameState initialGameState;

  const RubikMainScreen({
    super.key,
    required this.initialGameState,
  });

  @override
  State<RubikMainScreen> createState() => _RubikMainScreenState();
}

class _RubikMainScreenState extends State<RubikMainScreen> with TickerProviderStateMixin {
  late RubikGameState gameState;
  Timer? _gameTimer;
  
  // Animation controllers
  late AnimationController _moveAnimationController;
  late AnimationController _solveAnimationController;
  
  bool isAnimating = false;
  Move? currentAnimatingMove;

  @override
  void initState() {
    super.initState();
    gameState = widget.initialGameState;
    _initializeAnimations();
    _startGameTimer();
  }

  void _initializeAnimations() {
    _moveAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _solveAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
  }

  void _startGameTimer() {
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (gameState.status == GameStatus.playing && !gameState.isPaused) {
        setState(() {
          gameState = RubikGameState(
            cubeState: gameState.cubeState,
            moveHistory: gameState.moveHistory,
            currentMoveIndex: gameState.currentMoveIndex,
            elapsedTime: gameState.elapsedTime + const Duration(seconds: 1),
            isPaused: gameState.isPaused,
            difficulty: gameState.difficulty,
            status: gameState.status,
            progress: gameState.progress,
            rotationX: gameState.rotationX,
            rotationY: gameState.rotationY,
            zoom: gameState.zoom,
          );
        });
      }
    });
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _moveAnimationController.dispose();
    _solveAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF424242),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildGameHeader(),
          Expanded(
            child: _buildGameArea(),
          ),
          _buildMoveControls(),
          _buildActionButtons(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: const Text(
        'RUBIK\'S CUBE',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      actions: [
        IconButton(
          icon: Icon(
            gameState.isPaused ? Icons.play_arrow : Icons.pause,
            color: Colors.white,
          ),
          onPressed: _togglePause,
        ),
        IconButton(
          icon: const Icon(Icons.settings, color: Colors.white),
          onPressed: _showSettings,
        ),
      ],
    );
  }

  Widget _buildGameHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildHeaderItem(
            '⏱️',
            'Time',
            RubikService.instance.formatTime(gameState.elapsedTime),
            const Color(0xFF42A5F5),
          ),
          _buildHeaderItem(
            '🎯',
            'Difficulty',
            DifficultySettings.settings[gameState.difficulty]!.name,
            DifficultySettings.settings[gameState.difficulty]!.color,
          ),
          _buildHeaderItem(
            '📝',
            'Moves',
            gameState.moveHistory.length.toString(),
            const Color(0xFF66BB6A),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderItem(String emoji, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameArea() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        children: [
          // 3D Cube View
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
              child: RubikCube3D(
                cubeState: gameState.cubeState,
                rotationX: gameState.rotationX,
                rotationY: gameState.rotationY,
                zoom: gameState.zoom,
                isAnimating: isAnimating,
                animatingMove: currentAnimatingMove,
                onRotationChanged: _onCubeRotationChanged,
                onZoomChanged: _onCubeZoomChanged,
                onFaceRotated: _onFaceRotated,
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Solve Progress
          progress_widget.SolveProgress(progress: gameState.progress),
          
          const SizedBox(height: 8),
          
          // Move History
          _buildMoveHistory(),
        ],
      ),
    );
  }

  Widget _buildMoveHistory() {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Text(
            '📝 ',
            style: TextStyle(fontSize: 14),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(
                gameState.moveHistory.isEmpty 
                    ? 'No moves yet...'
                    : RubikService.instance.formatMoveHistory(gameState.moveHistory),
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoveControls() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: MoveControls(
        onMoveExecuted: _executeMove,
        isEnabled: gameState.status == GameStatus.playing && !gameState.isPaused && !isAnimating,
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _buildActionButton(
              '↩️',
              'UNDO',
              gameState.currentMoveIndex >= 0 && !isAnimating,
              _undoMove,
              const Color(0xFFFF9800),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildActionButton(
              '🔄',
              'SCRAMBLE',
              !isAnimating,
              _scrambleCube,
              const Color(0xFF9C27B0),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildActionButton(
              '💡',
              'HINT',
              gameState.status == GameStatus.playing && !isAnimating,
              _showHint,
              const Color(0xFF00BCD4),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildActionButton(
              '🔄',
              'RESET',
              !isAnimating,
              _resetCube,
              const Color(0xFFF44336),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String emoji, String label, bool enabled, VoidCallback onPressed, Color color) {
    return ElevatedButton(
      onPressed: enabled ? onPressed : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: enabled ? color : Colors.grey,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        elevation: enabled ? 2 : 0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _executeMove(Move move) async {
    if (isAnimating || gameState.status != GameStatus.playing || gameState.isPaused) {
      return;
    }

    setState(() {
      isAnimating = true;
      currentAnimatingMove = move;
    });

    // Haptic feedback
    HapticFeedback.lightImpact();

    // Start animation
    await _moveAnimationController.forward();
    _moveAnimationController.reset();

    // Execute the move
    RubikGameState newGameState = RubikService.instance.executeMove(gameState, move);
    
    setState(() {
      gameState = newGameState;
      isAnimating = false;
      currentAnimatingMove = null;
    });

    // Check if solved
    if (newGameState.status == GameStatus.completed) {
      await _onCubeSolved();
    }

    // Save game state
    await RubikService.instance.saveGameState(gameState);
  }

  void _undoMove() {
    if (gameState.currentMoveIndex < 0 || isAnimating) return;

    RubikGameState newGameState = RubikService.instance.undoMove(gameState);
    setState(() {
      gameState = newGameState;
    });

    HapticFeedback.lightImpact();
  }

  void _scrambleCube() async {
    if (isAnimating) return;

    // Generate new scramble
    List<Move> scramble = RubikService.instance.generateScramble(
      DifficultySettings.settings[gameState.difficulty]!.shuffleCount
    );

    // Reset cube to solved state first
    CubeState newCubeState = CubeState();
    
    // Apply scramble
    for (Move move in scramble) {
      newCubeState.executeMove(move);
    }

    setState(() {
      gameState = RubikGameState(
        cubeState: newCubeState,
        difficulty: gameState.difficulty,
        status: GameStatus.playing,
        moveHistory: [],
        currentMoveIndex: -1,
        elapsedTime: Duration.zero,
        progress: RubikService.instance.analyzeSolveProgress(newCubeState),
        rotationX: gameState.rotationX,
        rotationY: gameState.rotationY,
        zoom: gameState.zoom,
      );
    });

    HapticFeedback.mediumImpact();
  }

  void _showHint() {
    Move? hint = RubikService.instance.getHint(gameState.cubeState);
    
    if (hint != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('💡 Try: ${hint.toString()}'),
          backgroundColor: const Color(0xFF00BCD4),
          duration: const Duration(seconds: 3),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🎉 Cube is already solved!'),
          backgroundColor: Color(0xFF4CAF50),
        ),
      );
    }
  }

  void _resetCube() {
    if (isAnimating) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Cube?'),
        content: const Text('This will reset the cube to solved state. Your progress will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                gameState = RubikService.instance.resetCube(gameState);
              });
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _togglePause() {
    setState(() {
      gameState = RubikGameState(
        cubeState: gameState.cubeState,
        moveHistory: gameState.moveHistory,
        currentMoveIndex: gameState.currentMoveIndex,
        elapsedTime: gameState.elapsedTime,
        isPaused: !gameState.isPaused,
        difficulty: gameState.difficulty,
        status: gameState.isPaused ? GameStatus.playing : GameStatus.paused,
        progress: gameState.progress,
        rotationX: gameState.rotationX,
        rotationY: gameState.rotationY,
        zoom: gameState.zoom,
      );
    });
  }

  void _showSettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings coming soon!')),
    );
  }

  void _onCubeRotationChanged(double deltaX, double deltaY) {
    RubikGameState newGameState = RubikService.instance.updateCubeRotation(
      gameState, deltaX, deltaY
    );
    setState(() {
      gameState = newGameState;
    });
  }

  void _onCubeZoomChanged(double zoomDelta) {
    RubikGameState newGameState = RubikService.instance.updateCubeZoom(
      gameState, zoomDelta
    );
    setState(() {
      gameState = newGameState;
    });
  }

  void _onFaceRotated(Face face, bool clockwise) {
    RotationType rotation = clockwise 
        ? RotationType.clockwise 
        : RotationType.counterClockwise;
    _executeMove(Move(face, rotation));
  }

  Future<void> _onCubeSolved() async {
    // Play solve animation
    await _solveAnimationController.forward();
    
    // Update statistics
    await RubikService.instance.updateStats(
      gameState.difficulty,
      true,
      gameState.moveHistory.length,
      gameState.elapsedTime,
    );

    // Show result screen
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => RubikResultScreen(
            gameState: gameState,
            isVictory: true,
          ),
        ),
      );
    }
  }
}
