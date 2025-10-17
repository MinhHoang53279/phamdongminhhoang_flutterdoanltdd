import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/game_models.dart';
import '../../../services/api_service.dart';
import '../../../widgets/gradient_background.dart';
import '../../../widgets/custom_button.dart';

class SudokuScreen extends StatefulWidget {
  const SudokuScreen({super.key});

  @override
  State<SudokuScreen> createState() => _SudokuScreenState();
}

class _SudokuScreenState extends State<SudokuScreen> with TickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  
  SudokuGame? _game;
  bool _isLoading = false;
  int _selectedRow = -1;
  int _selectedCol = -1;
  int _selectedNumber = 0;
  bool _showHint = false;
  Map<String, int>? _hintCell;
  
  late AnimationController _pulseController;
  late AnimationController _shakeController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startNewGame();
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    _shakeAnimation = Tween<double>(
      begin: 0.0,
      end: 10.0,
    ).animate(CurvedAnimation(
      parent: _shakeController,
      curve: Curves.elasticIn,
    ));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _startNewGame() async {
    setState(() => _isLoading = true);
    
    try {
      final response = await _apiService.createSudokuGame(2); // Medium difficulty
      setState(() {
        _game = SudokuGame.fromJson(response);
        _selectedRow = -1;
        _selectedCol = -1;
        _selectedNumber = 0;
        _showHint = false;
        _hintCell = null;
      });
    } catch (e) {
      _showError('Failed to create game: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _makeMove(int row, int col, int value) async {
    if (_game == null) return;
    
    try {
      final response = await _apiService.makeSudokuMove(
        gameId: _game!.id,
        row: row,
        col: col,
        value: value,
      );
      
      setState(() {
        _game = SudokuGame.fromJson(response);
      });
      
      // Haptic feedback
      HapticFeedback.lightImpact();
      
      // Check if game is completed
      if (_game!.isCompleted) {
        _showCompletionDialog();
      }
      
    } catch (e) {
      _shakeController.forward().then((_) => _shakeController.reset());
      _showError('Invalid move: $e');
    }
  }

  Future<void> _getHint() async {
    if (_game == null) return;
    
    try {
      final response = await _apiService.getSudokuHint(_game!.id);
      setState(() {
        _hintCell = {
          'row': response['row'],
          'col': response['col'],
          'value': response['value'],
        };
        _showHint = true;
      });
      
      // Hide hint after 3 seconds
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _showHint = false;
            _hintCell = null;
          });
        }
      });
      
    } catch (e) {
      _showError('Failed to get hint: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorColor,
      ),
    );
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          '🎉 Congratulations!',
          style: GoogleFonts.orbitron(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'You completed the Sudoku puzzle!\nErrors: ${_game!.errorCount}\nHints used: ${_game!.hintsUsed}',
          style: GoogleFonts.poppins(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _startNewGame();
            },
            child: Text(
              'New Game',
              style: GoogleFonts.poppins(color: AppTheme.accentColor),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: Text(
              'Back to Home',
              style: GoogleFonts.poppins(color: AppTheme.accentColor),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              if (_isLoading)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.accentColor,
                    ),
                  ),
                )
              else if (_game != null) ...[
                _buildGameInfo(),
                Expanded(child: _buildSudokuBoard()),
                _buildNumberPad(),
                _buildActionButtons(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          ),
          Expanded(
            child: Text(
              'Sudoku',
              style: GoogleFonts.orbitron(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          IconButton(
            onPressed: _startNewGame,
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.3);
  }

  Widget _buildGameInfo() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildInfoItem('Time', _formatTime(), Icons.timer_outlined),
          _buildInfoItem('Difficulty', 'medium', Icons.speed_outlined),
          _buildInfoItem('Level', '6/3', Icons.trending_up_outlined),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.3);
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.accentColor, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildSudokuBoard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: AspectRatio(
        aspectRatio: 1.0,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 8),
                spreadRadius: 2,
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AnimatedBuilder(
              animation: _shakeAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(_shakeAnimation.value, 0),
                  child: _buildSudokuGrid(),
                );
              },
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: 400.ms).scale(begin: const Offset(0.8, 0.8));
  }

  Widget _buildSudokuGrid() {
    return Container(
      padding: const EdgeInsets.all(8),
      child: AspectRatio(
        aspectRatio: 1.0,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.grey.shade800,
              width: 3,
            ),
          ),
          child: Column(
            children: List.generate(9, (row) {
              return Expanded(
                child: Row(
                  children: List.generate(9, (col) {
                    return Expanded(
                      child: _buildSudokuCell(row, col),
                    );
                  }),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }


  Widget _buildSudokuCell(int row, int col) {
    final value = _game!.currentBoard[row][col];
    final isInitial = _game!.initialBoard[row][col] != 0;
    final isSelected = _selectedRow == row && _selectedCol == col;
    final isHint = _showHint && 
                   _hintCell?['row'] == row && 
                   _hintCell?['col'] == col;
    final isRelated = (_selectedRow == row || _selectedCol == col) && 
                      _selectedRow != -1 && _selectedCol != -1;

    // Determine border thickness for 3x3 blocks
    final isTopBorder = row % 3 == 0 && row != 0;
    final isLeftBorder = col % 3 == 0 && col != 0;
    final isRightBorder = col % 3 == 2 && col != 8;
    final isBottomBorder = row % 3 == 2 && row != 8;

    return GestureDetector(
      onTap: () {
        if (!isInitial) {
          setState(() {
            _selectedRow = row;
            _selectedCol = col;
          });
          HapticFeedback.selectionClick();
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: _getCellBackgroundColor(isSelected, isHint, isInitial, isRelated),
          border: Border(
            top: BorderSide(
              color: isTopBorder ? Colors.grey.shade800 : Colors.grey.shade300,
              width: isTopBorder ? 2 : 1,
            ),
            left: BorderSide(
              color: isLeftBorder ? Colors.grey.shade800 : Colors.grey.shade300,
              width: isLeftBorder ? 2 : 1,
            ),
            right: BorderSide(
              color: isRightBorder ? Colors.grey.shade800 : Colors.grey.shade300,
              width: isRightBorder ? 2 : 1,
            ),
            bottom: BorderSide(
              color: isBottomBorder ? Colors.grey.shade800 : Colors.grey.shade300,
              width: isBottomBorder ? 2 : 1,
            ),
          ),
        ),
        child: Container(
          decoration: isSelected
              ? BoxDecoration(
                  border: Border.all(
                    color: AppTheme.accentColor,
                    width: 3,
                  ),
                )
              : null,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: value != 0
                  ? Text(
                      value.toString(),
                      key: ValueKey('$row-$col-$value'),
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: isInitial ? FontWeight.w800 : FontWeight.w600,
                        color: _getCellTextColor(isInitial, isHint),
                        height: 1.0,
                      ),
                      textAlign: TextAlign.center,
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }

  Color _getCellBackgroundColor(bool isSelected, bool isHint, bool isInitial, bool isRelated) {
    if (isSelected) return AppTheme.accentColor.withOpacity(0.2);
    if (isHint) return AppTheme.warningColor.withOpacity(0.2);
    if (isRelated) return Colors.blue.shade50;
    if (isInitial) return Colors.grey.shade100;
    return Colors.white;
  }

  Color _getCellTextColor(bool isInitial, bool isHint) {
    if (isHint) return AppTheme.warningColor;
    if (isInitial) return Colors.black87;
    return AppTheme.accentColor;
  }

  Widget _buildNumberPad() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'NUMBER PAD',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          // Numbers 1-5
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(5, (index) {
              final number = index + 1;
              return _buildNumberButton(number);
            }),
          ),
          const SizedBox(height: 12),
          // Numbers 6-9
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(4, (index) {
              final number = index + 6;
              return _buildNumberButton(number);
            }),
          ),
          const SizedBox(height: 16),
          // Action buttons row
          Row(
            children: [
              Expanded(
                child: _buildActionNumberButton(
                  'Erase',
                  Icons.backspace_outlined,
                  Colors.orange.shade500,
                  () {
                    if (_selectedRow != -1 && _selectedCol != -1) {
                      _makeMove(_selectedRow, _selectedCol, 0);
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionNumberButton(
                  'Notes',
                  Icons.edit_note_rounded,
                  Colors.grey.shade600,
                  () {}, // TODO: Toggle notes mode
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionNumberButton(
                  'Hint',
                  Icons.lightbulb_outline_rounded,
                  Colors.amber.shade600,
                  _getHint,
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.3);
  }

  Widget _buildNumberButton(int number) {
    final isSelected = _selectedRow != -1 && _selectedCol != -1;
    
    return GestureDetector(
      onTap: () {
        if (isSelected) {
          _makeMove(_selectedRow, _selectedCol, number);
        }
        HapticFeedback.lightImpact();
      },
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.blue.shade400,
              Colors.blue.shade600,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            number.toString(),
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.0,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }


  Widget _buildActionNumberButton(String text, IconData icon, Color color, VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              color.withOpacity(0.8),
              color,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 16,
            ),
            const SizedBox(height: 2),
            Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 1.0,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(
            '💡 Hints: 0/6',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            '📝 Notes: OFF',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            '🎯 medium',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 900.ms).slideY(begin: 0.3);
  }


  String _formatTime() {
    final now = DateTime.now();
    final duration = now.difference(_game!.startTime);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
