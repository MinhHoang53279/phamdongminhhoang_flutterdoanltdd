import 'package:flutter/material.dart';
import '../../../../models/game2048_models.dart';
import 'game2048_tile.dart';

class Game2048Grid extends StatefulWidget {
  final int gridSize;
  final List<List<int>> board;
  final Function(Direction) onMove;
  final bool isAnimating;

  const Game2048Grid({
    super.key,
    required this.gridSize,
    required this.board,
    required this.onMove,
    required this.isAnimating,
  });

  @override
  State<Game2048Grid> createState() => _Game2048GridState();
}

class _Game2048GridState extends State<Game2048Grid> {
  late double gridSize;
  late double tileSize;
  late double gap;

  @override
  void initState() {
    super.initState();
    _calculateSizes();
  }

  void _calculateSizes() {
    // Calculate responsive sizes based on screen and grid size
    switch (widget.gridSize) {
      case 4:
        gridSize = 320;
        tileSize = 70;
        gap = 8;
        break;
      case 5:
        gridSize = 350;
        tileSize = 60;
        gap = 8;
        break;
      case 6:
        gridSize = 360;
        tileSize = 50;
        gap = 8;
        break;
      default:
        gridSize = 320;
        tileSize = 70;
        gap = 8;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: gridSize,
      height: gridSize,
      padding: EdgeInsets.all(gap),
      decoration: BoxDecoration(
        color: const Color(0xFFBBADA0),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Stack(
        children: [
          // Background grid (empty cells)
          _buildBackgroundGrid(),
          // Tile grid (actual tiles)
          _buildTileGrid(),
        ],
      ),
    );
  }

  Widget _buildBackgroundGrid() {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.gridSize,
        crossAxisSpacing: gap,
        mainAxisSpacing: gap,
      ),
      itemCount: widget.gridSize * widget.gridSize,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFFCDC1B4),
            borderRadius: BorderRadius.circular(6),
          ),
        );
      },
    );
  }

  Widget _buildTileGrid() {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.gridSize,
        crossAxisSpacing: gap,
        mainAxisSpacing: gap,
      ),
      itemCount: widget.gridSize * widget.gridSize,
      itemBuilder: (context, index) {
        final row = index ~/ widget.gridSize;
        final col = index % widget.gridSize;
        final value = widget.board[row][col];

        if (value == 0) {
          return const SizedBox.shrink();
        }

        return Game2048Tile(
          value: value,
          size: tileSize,
          isNew: false, // TODO: Track new tiles for animation
          isMerged: false, // TODO: Track merged tiles for animation
        );
      },
    );
  }
}

// Gesture detector wrapper for swipe handling
class SwipeDetector extends StatelessWidget {
  final Widget child;
  final Function(Direction) onSwipe;

  const SwipeDetector({
    super.key,
    required this.child,
    required this.onSwipe,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanEnd: (details) {
        final velocity = details.velocity.pixelsPerSecond;
        const minVelocity = 500.0;

        if (velocity.dx.abs() > velocity.dy.abs()) {
          // Horizontal swipe
          if (velocity.dx > minVelocity) {
            onSwipe(Direction.right);
          } else if (velocity.dx < -minVelocity) {
            onSwipe(Direction.left);
          }
        } else {
          // Vertical swipe
          if (velocity.dy > minVelocity) {
            onSwipe(Direction.down);
          } else if (velocity.dy < -minVelocity) {
            onSwipe(Direction.up);
          }
        }
      },
      child: child,
    );
  }
}

// Animated grid for smooth transitions
class AnimatedGame2048Grid extends StatefulWidget {
  final int gridSize;
  final List<List<int>> board;
  final List<TileAnimation> animations;

  const AnimatedGame2048Grid({
    super.key,
    required this.gridSize,
    required this.board,
    required this.animations,
  });

  @override
  State<AnimatedGame2048Grid> createState() => _AnimatedGame2048GridState();
}

class _AnimatedGame2048GridState extends State<AnimatedGame2048Grid>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<Offset>> _moveAnimations;
  late List<Animation<double>> _scaleAnimations;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _controllers = [];
    _moveAnimations = [];
    _scaleAnimations = [];

    for (final animation in widget.animations) {
      final controller = AnimationController(
        duration: animation.duration,
        vsync: this,
      );

      Animation<Offset> moveAnimation;
      Animation<double> scaleAnimation;

      switch (animation.type) {
        case AnimationType.move:
          moveAnimation = Tween<Offset>(
            begin: Offset(animation.fromCol.toDouble(), animation.fromRow.toDouble()),
            end: Offset(animation.toCol.toDouble(), animation.toRow.toDouble()),
          ).animate(CurvedAnimation(
            parent: controller,
            curve: Curves.easeOut,
          ));
          scaleAnimation = Tween<double>(begin: 1.0, end: 1.0).animate(controller);
          break;

        case AnimationType.merge:
          moveAnimation = Tween<Offset>(
            begin: Offset(animation.toCol.toDouble(), animation.toRow.toDouble()),
            end: Offset(animation.toCol.toDouble(), animation.toRow.toDouble()),
          ).animate(controller);
          scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
            CurvedAnimation(parent: controller, curve: Curves.elasticOut),
          );
          break;

        case AnimationType.appear:
          moveAnimation = Tween<Offset>(
            begin: Offset(animation.toCol.toDouble(), animation.toRow.toDouble()),
            end: Offset(animation.toCol.toDouble(), animation.toRow.toDouble()),
          ).animate(controller);
          scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(parent: controller, curve: Curves.elasticOut),
          );
          break;
      }

      _controllers.add(controller);
      _moveAnimations.add(moveAnimation);
      _scaleAnimations.add(scaleAnimation);

      // Start animation with delay if specified
      Future.delayed(animation.delay, () {
        if (mounted) {
          controller.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Static grid background
        Game2048Grid(
          gridSize: widget.gridSize,
          board: widget.board,
          onMove: (_) {}, // No interaction during animation
          isAnimating: true,
        ),
        
        // Animated tiles
        ...List.generate(widget.animations.length, (index) {
          final animation = widget.animations[index];
          return AnimatedBuilder(
            animation: _controllers[index],
            builder: (context, child) {
              return Positioned(
                left: _moveAnimations[index].value.dx * (70 + 8), // tile size + gap
                top: _moveAnimations[index].value.dy * (70 + 8),
                child: Transform.scale(
                  scale: _scaleAnimations[index].value,
                  child: Game2048Tile(
                    value: animation.value,
                    size: 70,
                    isNew: animation.type == AnimationType.appear,
                    isMerged: animation.type == AnimationType.merge,
                  ),
                ),
              );
            },
          );
        }),
      ],
    );
  }
}

// Grid size selector widget
class GridSizeSelector extends StatelessWidget {
  final int currentSize;
  final Function(int) onSizeChanged;

  const GridSizeSelector({
    super.key,
    required this.currentSize,
    required this.onSizeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [4, 5, 6].map((size) {
        final isSelected = size == currentSize;
        return GestureDetector(
          onTap: () => onSizeChanged(size),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFEDC22E) : Colors.grey[300],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${size}x$size',
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// Preview grid for setup screen
class PreviewGrid extends StatelessWidget {
  final int gridSize;
  final double size;

  const PreviewGrid({
    super.key,
    required this.gridSize,
    this.size = 100,
  });

  @override
  Widget build(BuildContext context) {
    final tileSize = (size - (gridSize + 1) * 2) / gridSize;
    
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: const Color(0xFFBBADA0),
        borderRadius: BorderRadius.circular(4),
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: gridSize,
          crossAxisSpacing: 2,
          mainAxisSpacing: 2,
        ),
        itemCount: gridSize * gridSize,
        itemBuilder: (context, index) {
          // Show some sample tiles
          int value = 0;
          if (index == 0) value = 2;
          if (index == 1) value = 4;
          if (index == gridSize) value = 8;
          if (index == gridSize + 1) value = 16;

          return Container(
            decoration: BoxDecoration(
              color: value == 0 
                  ? const Color(0xFFCDC1B4)
                  : TileStyle.getStyle(value).backgroundColor,
              borderRadius: BorderRadius.circular(2),
            ),
            child: value == 0 
                ? null 
                : Center(
                    child: Text(
                      value.toString(),
                      style: TextStyle(
                        color: TileStyle.getStyle(value).textColor,
                        fontSize: tileSize * 0.3,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}
