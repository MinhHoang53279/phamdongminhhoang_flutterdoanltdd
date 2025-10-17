import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../models/sudoku_models.dart';

class SudokuGrid extends StatefulWidget {
  final List<List<int>> initialBoard;
  final List<List<int>> currentBoard;
  final List<List<bool>> isFixed;
  final int selectedRow;
  final int selectedCol;
  final NotesManager notesManager;
  final SudokuGameState gameState;
  final Function(int row, int col) onCellTapped;
  final AnimationController errorAnimation;
  final AnimationController hintAnimation;

  const SudokuGrid({
    super.key,
    required this.initialBoard,
    required this.currentBoard,
    required this.isFixed,
    required this.selectedRow,
    required this.selectedCol,
    required this.notesManager,
    required this.gameState,
    required this.onCellTapped,
    required this.errorAnimation,
    required this.hintAnimation,
  });

  @override
  State<SudokuGrid> createState() => _SudokuGridState();
}

class _SudokuGridState extends State<SudokuGrid> {
  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double gridSize = (screenWidth - 32).clamp(300.0, 400.0);
    double cellSize = gridSize / 9;

    return Container(
      width: gridSize,
      height: gridSize,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Grid lines
            CustomPaint(
              size: Size(gridSize, gridSize),
              painter: GridLinesPainter(),
            ),
            
            // Cells
            for (int row = 0; row < 9; row++)
              for (int col = 0; col < 9; col++)
                _buildCell(row, col, cellSize),
          ],
        ),
      ),
    );
  }

  Widget _buildCell(int row, int col, double cellSize) {
    int value = widget.currentBoard[row][col];
    bool isFixed = widget.isFixed[row][col];
    bool isSelected = row == widget.selectedRow && col == widget.selectedCol;
    bool isHighlighted = row == widget.selectedRow || col == widget.selectedCol;
    bool hasError = false; // Simplified for now
    Set<int> notes = widget.notesManager.getNotes(row, col);

    return Positioned(
      left: col * cellSize,
      top: row * cellSize,
      width: cellSize,
      height: cellSize,
      child: GestureDetector(
        onTap: () => widget.onCellTapped(row, col),
        child: AnimatedBuilder(
          animation: widget.errorAnimation,
          builder: (context, child) {
            bool isErrorAnimating = hasError && widget.errorAnimation.isAnimating;
            
            return Transform.translate(
              offset: isErrorAnimating 
                  ? Offset(5 * math.sin(widget.errorAnimation.value * 10), 0)
                  : Offset.zero,
              child: Container(
                margin: const EdgeInsets.all(0.5),
                decoration: BoxDecoration(
                  color: _getCellColor(isSelected, isHighlighted, hasError, isFixed, value != 0),
                  border: Border.all(
                    color: isSelected 
                        ? Colors.blue.shade700
                        : Colors.grey.shade300,
                    width: isSelected ? 2.5 : 0.5,
                  ),
                ),
                child: Center(
                  child: value != 0
                      ? Text(
                          value.toString(),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: isFixed ? FontWeight.bold : FontWeight.w600,
                            color: hasError 
                                ? Colors.red.shade700
                                : isFixed 
                                    ? Colors.black87
                                    : Colors.blue.shade700,
                          ),
                        )
                      : _buildNotes(notes, cellSize),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Color _getCellColor(bool isSelected, bool isHighlighted, bool hasError, bool isFixed, bool hasValue) {
    if (hasError) return Colors.red.shade50;
    if (isSelected) return Colors.blue.shade100;
    if (isHighlighted) return Colors.blue.shade50;
    if (isFixed) return Colors.grey.shade100;
    return Colors.white;
  }

  Widget _buildNotes(Set<int> notes, double cellSize) {
    if (notes.isEmpty) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.all(2),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 1,
        ),
        itemCount: 9,
        itemBuilder: (context, index) {
          int number = index + 1;
          bool hasNote = notes.contains(number);
          
          return Center(
            child: hasNote
                ? Text(
                    number.toString(),
                    style: TextStyle(
                      fontSize: (cellSize * 0.22).clamp(7.0, 11.0),
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                : null,
          );
        },
      ),
    );
  }
}

// Grid Lines Painter
class GridLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final thinPaint = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 0.5;
    
    final thickPaint = Paint()
      ..color = Colors.grey.shade700
      ..strokeWidth = 2;

    double cellSize = size.width / 9;

    // Vertical lines
    for (int i = 1; i < 9; i++) {
      double x = i * cellSize;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        i % 3 == 0 ? thickPaint : thinPaint,
      );
    }

    // Horizontal lines
    for (int i = 1; i < 9; i++) {
      double y = i * cellSize;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        i % 3 == 0 ? thickPaint : thinPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
