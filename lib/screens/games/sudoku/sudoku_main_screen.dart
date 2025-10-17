import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../models/sudoku_models.dart';
import 'widgets/sudoku_grid.dart';
import 'widgets/number_pad.dart';
import 'widgets/sudoku_settings_sheet.dart';
import 'sudoku_result_screen.dart';

class SudokuMainScreen extends StatefulWidget {
  final SudokuGameState initialGameState;

  const SudokuMainScreen({
    super.key,
    required this.initialGameState,
  });

  @override
  State<SudokuMainScreen> createState() => _SudokuMainScreenState();
}

class _SudokuMainScreenState extends State<SudokuMainScreen> with TickerProviderStateMixin {
  late SudokuGameState gameState;
  Timer? _gameTimer;
  
  late AnimationController _errorAnimationController;
  late AnimationController _hintAnimationController;
  
  @override
  void initState() {
    super.initState();
    gameState = widget.initialGameState;
    
    _errorAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _hintAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _startGameTimer();
  }

  void _startGameTimer() {
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (gameState.status == GameStatus.playing && !gameState.isPaused) {
        setState(() {
          gameState = gameState.copyWith(
            elapsedTime: gameState.elapsedTime + const Duration(seconds: 1),
          );
        });
      }
    });
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _errorAnimationController.dispose();
    _hintAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.purple.shade400,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            _buildGameHeader(),
            const SizedBox(height: 16),
            Expanded(
              child: Center(
                child: SudokuGrid(
                  initialBoard: gameState.initialBoard,
                  currentBoard: gameState.currentBoard,
                  isFixed: gameState.isFixed,
                  selectedRow: gameState.selectedRow,
                  selectedCol: gameState.selectedCol,
                  notesManager: gameState.notesManager,
                  gameState: gameState,
                  onCellTapped: _onCellTapped,
                  errorAnimation: _errorAnimationController,
                  hintAnimation: _hintAnimationController,
                ),
              ),
            ),
            const SizedBox(height: 16),
            NumberPad(
              onNumberSelected: _onNumberSelected,
              onErase: _onErase,
              onNotes: _toggleNotesMode,
              onHint: _showHint,
              notesMode: gameState.notesMode,
              isEnabled: gameState.status == GameStatus.playing && !gameState.isPaused,
              hintsRemaining: gameState.maxHints - gameState.hintsUsed,
            ),
            const SizedBox(height: 16),
            _buildActionButtons(),
            const SizedBox(height: 8),
            _buildBottomStats(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 8),
          const Text(
            'SUDOKU',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 2,
            ),
          ),
          const Spacer(),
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
      ),
    );
  }

  Widget _buildGameHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildHeaderItem(Icons.timer, 'Time', _formatTime(gameState.elapsedTime)),
          _buildHeaderItem(Icons.speed, 'Difficulty', gameState.difficulty.toString().split('.').last),
          _buildHeaderItem(Icons.error_outline, 'Errors', '${gameState.errorsCount}/${gameState.maxErrors}'),
        ],
      ),
    );
  }

  Widget _buildHeaderItem(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.white70,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildActionButton(
            '↩️',
            'UNDO',
            gameState.moveHistory.canUndo && !gameState.isPaused,
            _undoMove,
            Colors.amber,
          ),
          _buildActionButton(
            '↪️',
            'REDO',
            gameState.moveHistory.canRedo && !gameState.isPaused,
            _redoMove,
            Colors.pink,
          ),
          _buildActionButton(
            '🔄',
            'RESTART',
            true,
            _restart,
            Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String emoji,
    String label,
    bool enabled,
    VoidCallback onPressed,
    Color color,
  ) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomStats() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb, color: Colors.amber, size: 20),
              const SizedBox(width: 4),
              Text(
                'Hints: ${gameState.hintsUsed}/${gameState.maxHints}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Row(
            children: [
              const Icon(Icons.edit_note, color: Colors.blue, size: 20),
              const SizedBox(width: 4),
              Text(
                'Notes: ${gameState.notesMode ? 'ON' : 'OFF'}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Row(
            children: [
              const Icon(Icons.speed, color: Colors.purple, size: 20),
              const SizedBox(width: 4),
              Text(
                gameState.difficulty.toString().split('.').last,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatTime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  void _onCellTapped(int row, int col) {
    if (gameState.isFixed[row][col] || gameState.isPaused) return;
    
    setState(() {
      gameState = gameState.copyWith(
        selectedRow: row,
        selectedCol: col,
      );
    });
  }

  void _onNumberSelected(int number) {
    if (gameState.selectedRow == -1 || gameState.selectedCol == -1) return;
    if (gameState.isFixed[gameState.selectedRow][gameState.selectedCol]) return;

    final row = gameState.selectedRow;
    final col = gameState.selectedCol;

    if (gameState.notesMode) {
    setState(() {
      gameState.notesManager.toggleNote(row, col, number);
    });
      return;
    }

    final newBoard = List<List<int>>.from(
      gameState.currentBoard.map((row) => List<int>.from(row))
    );
    newBoard[row][col] = number;

    bool hasError = _checkConflict(newBoard, row, col);

    setState(() {
      gameState = gameState.copyWith(
        currentBoard: newBoard,
        errorsCount: hasError ? gameState.errorsCount + 1 : gameState.errorsCount,
      );
    });

    if (hasError) {
      _errorAnimationController.forward(from: 0);
      HapticFeedback.heavyImpact();
    }

    if (_isComplete(newBoard)) {
      _onGameCompleted();
    }
  }

  void _onErase() {
    if (gameState.selectedRow == -1 || gameState.selectedCol == -1) return;
    if (gameState.isFixed[gameState.selectedRow][gameState.selectedCol]) return;

    final row = gameState.selectedRow;
    final col = gameState.selectedCol;

    final newBoard = List<List<int>>.from(
      gameState.currentBoard.map((row) => List<int>.from(row))
    );
    newBoard[row][col] = 0;

    setState(() {
      gameState.notesManager.clearNotes(row, col);
      gameState = gameState.copyWith(
        currentBoard: newBoard,
      );
    });
  }

  void _toggleNotesMode() {
    setState(() {
      gameState = gameState.copyWith(notesMode: !gameState.notesMode);
    });
  }

  void _showHint() {
    if (gameState.hintsUsed >= gameState.maxHints) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hints remaining!')),
      );
      return;
    }

    // Simple hint: find first empty cell and show solution
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (gameState.currentBoard[row][col] == 0 && !gameState.isFixed[row][col]) {
          setState(() {
            gameState = gameState.copyWith(
              selectedRow: row,
              selectedCol: col,
              hintsUsed: gameState.hintsUsed + 1,
            );
          });
          _hintAnimationController.forward(from: 0);
          HapticFeedback.mediumImpact();
          return;
        }
      }
    }
  }

  void _togglePause() {
    setState(() {
      gameState = gameState.copyWith(isPaused: !gameState.isPaused);
    });
  }

  void _showSettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const SudokuSettingsSheet(),
    );
  }

  void _undoMove() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Undo feature coming soon!')),
    );
  }

  void _redoMove() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Redo feature coming soon!')),
    );
  }

  void _restart() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restart Game?'),
        content: const Text('Are you sure you want to restart?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                gameState = gameState.copyWith(
                  currentBoard: List<List<int>>.from(
                    gameState.initialBoard.map((row) => List<int>.from(row))
                  ),
                  errorsCount: 0,
                  hintsUsed: 0,
                  elapsedTime: Duration.zero,
                  selectedRow: -1,
                  selectedCol: -1,
                );
              });
            },
            child: const Text('Restart'),
          ),
        ],
      ),
    );
  }

  bool _checkConflict(List<List<int>> board, int row, int col) {
    final value = board[row][col];
    if (value == 0) return false;

    // Check row
    for (int c = 0; c < 9; c++) {
      if (c != col && board[row][c] == value) return true;
    }

    // Check column
    for (int r = 0; r < 9; r++) {
      if (r != row && board[r][col] == value) return true;
    }

    // Check 3x3 box
    int boxRow = (row ~/ 3) * 3;
    int boxCol = (col ~/ 3) * 3;
    for (int r = boxRow; r < boxRow + 3; r++) {
      for (int c = boxCol; c < boxCol + 3; c++) {
        if ((r != row || c != col) && board[r][c] == value) return true;
      }
    }

    return false;
  }

  bool _isComplete(List<List<int>> board) {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (board[row][col] == 0) return false;
        if (_checkConflict(board, row, col)) return false;
      }
    }
    return true;
  }

  void _onGameCompleted() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => SudokuResultScreen(
          gameState: gameState.copyWith(status: GameStatus.completed),
          isVictory: true,
        ),
      ),
    );
  }
}

