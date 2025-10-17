import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../models/rubik_models.dart';

class RubikCube3D extends StatefulWidget {
  final CubeState cubeState;
  final double rotationX;
  final double rotationY;
  final double zoom;
  final bool isAnimating;
  final Move? animatingMove;
  final Function(double deltaX, double deltaY) onRotationChanged;
  final Function(double zoomDelta) onZoomChanged;
  final Function(Face face, bool clockwise) onFaceRotated;

  const RubikCube3D({
    super.key,
    required this.cubeState,
    required this.rotationX,
    required this.rotationY,
    required this.zoom,
    this.isAnimating = false,
    this.animatingMove,
    required this.onRotationChanged,
    required this.onZoomChanged,
    required this.onFaceRotated,
  });

  @override
  State<RubikCube3D> createState() => _RubikCube3DState();
}

class _RubikCube3DState extends State<RubikCube3D> with TickerProviderStateMixin {
  late AnimationController _rotationAnimationController;
  late Animation<double> _rotationAnimation;
  
  Offset? _lastPanPosition;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _rotationAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: pi / 2, // 90 degrees
    ).animate(CurvedAnimation(
      parent: _rotationAnimationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didUpdateWidget(RubikCube3D oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Start rotation animation when a move is being animated
    if (widget.isAnimating && !oldWidget.isAnimating) {
      _rotationAnimationController.forward().then((_) {
        _rotationAnimationController.reset();
      });
    }
  }

  @override
  void dispose() {
    _rotationAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Handle face rotation on tap (simplified)
        _handleFaceTap();
      },
      onPanStart: (details) {
        _lastPanPosition = details.localPosition;
      },
      onPanUpdate: (details) {
        if (_lastPanPosition != null) {
          final delta = details.localPosition - _lastPanPosition!;
          widget.onRotationChanged(delta.dx * 0.01, delta.dy * 0.01);
          _lastPanPosition = details.localPosition;
        }
      },
      onPanEnd: (details) {
        _lastPanPosition = null;
      },
      child: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: CustomPaint(
          painter: RubikCubePainter(
            cubeState: widget.cubeState,
            rotationX: widget.rotationX,
            rotationY: widget.rotationY,
            zoom: widget.zoom,
            animationValue: widget.isAnimating ? _rotationAnimation.value : 0.0,
            animatingMove: widget.animatingMove,
          ),
        ),
      ),
    );
  }

  void _handleFaceTap() {
    // Simplified face detection - in a real implementation, you'd use ray casting
    // For now, just rotate the front face clockwise
    if (!widget.isAnimating) {
      widget.onFaceRotated(Face.front, true);
    }
  }
}

class RubikCubePainter extends CustomPainter {
  final CubeState cubeState;
  final double rotationX;
  final double rotationY;
  final double zoom;
  final double animationValue;
  final Move? animatingMove;

  RubikCubePainter({
    required this.cubeState,
    required this.rotationX,
    required this.rotationY,
    required this.zoom,
    this.animationValue = 0.0,
    this.animatingMove,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final cubeSize = min(size.width, size.height) * 0.6 * zoom;
    
    // Draw cube using isometric projection
    _drawIsometricCube(canvas, center, cubeSize);
  }

  void _drawIsometricCube(Canvas canvas, Offset center, double cubeSize) {
    final cellSize = cubeSize / 3;
    
    // Draw visible faces in back-to-front order
    List<_FaceDrawData> facesToDraw = _calculateVisibleFaces(center, cellSize);
    
    for (_FaceDrawData faceData in facesToDraw) {
      _drawCubeFace(canvas, faceData);
    }
  }

  List<_FaceDrawData> _calculateVisibleFaces(Offset center, double cellSize) {
    List<_FaceDrawData> faces = [];
    
    // Calculate face positions based on rotation
    // This is a simplified 2D representation of the 3D cube
    
    // Front face (always visible for now)
    faces.add(_FaceDrawData(
      face: Face.front,
      position: center,
      size: cellSize,
      colors: cubeState.faces[Face.front.index],
      isVisible: true,
    ));
    
    // Right face
    faces.add(_FaceDrawData(
      face: Face.right,
      position: Offset(center.dx + cellSize * 1.5, center.dy - cellSize * 0.5),
      size: cellSize,
      colors: cubeState.faces[Face.right.index],
      isVisible: true,
    ));
    
    // Top face
    faces.add(_FaceDrawData(
      face: Face.up,
      position: Offset(center.dx + cellSize * 0.5, center.dy - cellSize * 1.5),
      size: cellSize,
      colors: cubeState.faces[Face.up.index],
      isVisible: true,
    ));
    
    return faces;
  }

  void _drawCubeFace(Canvas canvas, _FaceDrawData faceData) {
    if (!faceData.isVisible) return;
    
    final cellSize = faceData.size / 3;
    final startX = faceData.position.dx - faceData.size / 2;
    final startY = faceData.position.dy - faceData.size / 2;
    
    // Draw 3x3 grid of colored squares
    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 3; col++) {
        final x = startX + col * cellSize;
        final y = startY + row * cellSize;
        
        _drawCubeSticker(
          canvas,
          Offset(x, y),
          cellSize,
          faceData.colors[row][col],
          faceData.face,
        );
      }
    }
  }

  void _drawCubeSticker(Canvas canvas, Offset position, double size, CubeColor color, Face face) {
    // Draw the sticker background
    final paint = Paint()
      ..color = CubeState.getCubeColor(color)
      ..style = PaintingStyle.fill;
    
    final rect = Rect.fromLTWH(position.dx, position.dy, size, size);
    
    // Add some 3D effect based on face
    if (face == Face.right) {
      // Darken right face slightly
      paint.color = Color.lerp(paint.color, Colors.black, 0.2)!;
    } else if (face == Face.up) {
      // Lighten top face slightly
      paint.color = Color.lerp(paint.color, Colors.white, 0.1)!;
    }
    
    // Draw rounded rectangle for sticker
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      paint,
    );
    
    // Draw border
    final borderPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      borderPaint,
    );
    
    // Add highlight for animation
    if (animatingMove != null && _isFaceAnimating(face)) {
      final highlightPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.3 * animationValue)
        ..style = PaintingStyle.fill;
      
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        highlightPaint,
      );
    }
  }

  bool _isFaceAnimating(Face face) {
    return animatingMove?.face == face;
  }

  @override
  bool shouldRepaint(RubikCubePainter oldDelegate) {
    return oldDelegate.cubeState != cubeState ||
           oldDelegate.rotationX != rotationX ||
           oldDelegate.rotationY != rotationY ||
           oldDelegate.zoom != zoom ||
           oldDelegate.animationValue != animationValue ||
           oldDelegate.animatingMove != animatingMove;
  }
}

class _FaceDrawData {
  final Face face;
  final Offset position;
  final double size;
  final List<List<CubeColor>> colors;
  final bool isVisible;

  _FaceDrawData({
    required this.face,
    required this.position,
    required this.size,
    required this.colors,
    required this.isVisible,
  });
}

// Alternative simplified 2D cube representation
class SimpleCube2D extends StatelessWidget {
  final CubeState cubeState;
  final double size;

  const SimpleCube2D({
    super.key,
    required this.cubeState,
    this.size = 200,
  });

  @override
  Widget build(BuildContext context) {
    final cellSize = size / 3;
    
    return SizedBox(
      width: size * 3,
      height: size * 3,
      child: Column(
        children: [
          // Top face
          _buildFace(cubeState.faces[Face.up.index], cellSize),
          
          // Middle row: Left, Front, Right, Back
          Row(
            children: [
              _buildFace(cubeState.faces[Face.left.index], cellSize),
              _buildFace(cubeState.faces[Face.front.index], cellSize),
              _buildFace(cubeState.faces[Face.right.index], cellSize),
            ],
          ),
          
          // Bottom face
          _buildFace(cubeState.faces[Face.down.index], cellSize),
        ],
      ),
    );
  }

  Widget _buildFace(List<List<CubeColor>> face, double cellSize) {
    return SizedBox(
      width: size,
      height: size,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 2,
          mainAxisSpacing: 2,
        ),
        itemCount: 9,
        itemBuilder: (context, index) {
          final row = index ~/ 3;
          final col = index % 3;
          final color = face[row][col];
          
          return Container(
            decoration: BoxDecoration(
              color: CubeState.getCubeColor(color),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.black, width: 1),
            ),
          );
        },
      ),
    );
  }
}
