import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../models/rubik_models.dart';

/// Full-face wrapped Rubik's Cube - All 6 faces with 3x3 colored stickers
class EnhancedRubikCube3D extends StatefulWidget {
  final CubeState cubeState;
  final Function(Face face, bool clockwise)? onFaceRotated;
  final bool isAnimating;

  const EnhancedRubikCube3D({
    super.key,
    required this.cubeState,
    this.onFaceRotated,
    this.isAnimating = false,
  });

  @override
  State<EnhancedRubikCube3D> createState() => _EnhancedRubikCube3DState();
}

class _EnhancedRubikCube3DState extends State<EnhancedRubikCube3D> {
  double _rotationX = -35.0;
  double _rotationY = 45.0;
  double _scale = 1.5;
  double _baseScale = 1.5;
  
  Face? _selectedFace;
  Offset? _swipeStart;

  @override
  void initState() {
    super.initState();
  }

  void _handleTapDown(TapDownDetails details, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final tapPos = details.localPosition;
    final dx = tapPos.dx - center.dx;
    final dy = tapPos.dy - center.dy;
    
    if (dx.abs() > dy.abs()) {
      _selectedFace = dx > 0 ? Face.right : Face.left;
    } else {
      _selectedFace = dy > 0 ? Face.down : Face.up;
    }
    
    _swipeStart = tapPos;
    setState(() {});
  }

  bool _determineClockwise(Face face, Offset swipeDelta) {
    switch (face) {
      case Face.front:
        return swipeDelta.dx > 0;
      case Face.back:
        return swipeDelta.dx < 0;
      case Face.up:
        return swipeDelta.dx > 0;
      case Face.down:
        return swipeDelta.dx > 0;
      case Face.left:
        return swipeDelta.dy < 0;
      case Face.right:
        return swipeDelta.dy < 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        
        return Stack(
          children: [
            GestureDetector(
              onScaleStart: (details) {
                _baseScale = _scale;
                _swipeStart = details.focalPoint;
              },
              onScaleUpdate: (details) {
                if (!widget.isAnimating) {
                  setState(() {
                    if (details.pointerCount == 1 && _selectedFace == null) {
                      _rotationY += details.focalPointDelta.dx * 0.5;
                      _rotationX -= details.focalPointDelta.dy * 0.5;
                      _rotationX = _rotationX.clamp(-90.0, 90.0);
                    }
                    
                    if (details.pointerCount == 2) {
                      _scale = (_baseScale * details.scale).clamp(0.8, 3.0);
                    }
                    
                    if (_selectedFace != null && _swipeStart != null) {
                      final swipeDelta = details.focalPoint - _swipeStart!;
                      if (swipeDelta.distance > 40) {
                        bool clockwise = _determineClockwise(_selectedFace!, swipeDelta);
                        widget.onFaceRotated?.call(_selectedFace!, clockwise);
                        _selectedFace = null;
                        _swipeStart = null;
                      }
                    }
                  });
                }
              },
              onScaleEnd: (details) {
                _selectedFace = null;
                _swipeStart = null;
                setState(() {});
              },
              onTapDown: (details) {
                if (!widget.isAnimating) {
                  _handleTapDown(details, size);
                }
              },
              child: Container(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      Color(0xFF1a1a2e),
                      Color(0xFF0a0a14),
                    ],
                  ),
                ),
                child: CustomPaint(
                  painter: _WrappedRubikPainter(
                    cubeState: widget.cubeState,
                    rotationX: _rotationX,
                    rotationY: _rotationY,
                    scale: _scale,
                  ),
                  size: Size.infinite,
                ),
              ),
            ),
            
            if (_selectedFace != null)
              Positioned(
                top: 100,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.blue.withOpacity(0.9),
                          Colors.purple.withOpacity(0.9),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.5),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Text(
                      '${_selectedFace!.toString().split('.').last.toUpperCase()} FACE',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Wrapped Rubik Painter - Draw all 6 faces with full 3x3 sticker grid
class _WrappedRubikPainter extends CustomPainter {
  final CubeState cubeState;
  final double rotationX;
  final double rotationY;
  final double scale;

  _WrappedRubikPainter({
    required this.cubeState,
    required this.rotationX,
    required this.rotationY,
    required this.scale,
  });

  // Rubik's Cube colors - guaranteed non-null
  static Color getColor(CubeColor color) {
    switch (color) {
      case CubeColor.white:
        return const Color(0xFFFFFFFF);
      case CubeColor.yellow:
        return const Color(0xFFFFD500);
      case CubeColor.red:
        return const Color(0xFFDE0D0D);
      case CubeColor.orange:
        return const Color(0xFFFF5900);
      case CubeColor.green:
        return const Color(0xFF009B4C);
      case CubeColor.blue:
        return const Color(0xFF0046AD);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final cubeSize = math.min(size.width, size.height) * 0.3;
    
    // Calculate rotation matrices
    final rotX = rotationX * math.pi / 180;
    final rotY = rotationY * math.pi / 180;
    
    // Collect all face quads with depth
    final List<_CubeFace> faces = [];
    
    // Calculate which faces are visible
    final cosX = math.cos(rotX);
    final cosY = math.cos(rotY);
    final sinY = math.sin(rotY);
    
    // Front face (z = -1) - Full 3x3 grid
    if (-sinY * cosX < 0.15) {
      _addFullFace(
        faces,
        Face.front,
        center,
        cubeSize,
        rotX,
        rotY,
        0, 0, -cubeSize,
        0.0,
      );
    }
    
    // Back face (z = 1) - Full 3x3 grid
    if (sinY * cosX < 0.15) {
      _addFullFace(
        faces,
        Face.back,
        center,
        cubeSize,
        rotX,
        rotY,
        0, 0, cubeSize,
        180.0,
      );
    }
    
    // Top face (y = -1) - Full 3x3 grid
    if (-cosX < 0.15) {
      _addFullFace(
        faces,
        Face.up,
        center,
        cubeSize,
        rotX,
        rotY,
        0, -cubeSize, 0,
        -90.0,
      );
    }
    
    // Bottom face (y = 1) - Full 3x3 grid
    if (cosX < 0.15) {
      _addFullFace(
        faces,
        Face.down,
        center,
        cubeSize,
        rotX,
        rotY,
        0, cubeSize, 0,
        90.0,
      );
    }
    
    // Right face (x = 1) - Full 3x3 grid
    if (cosY < 0.15) {
      _addFullFace(
        faces,
        Face.right,
        center,
        cubeSize,
        rotX,
        rotY,
        cubeSize, 0, 0,
        90.0,
      );
    }
    
    // Left face (x = -1) - Full 3x3 grid
    if (-cosY < 0.15) {
      _addFullFace(
        faces,
        Face.left,
        center,
        cubeSize,
        rotX,
        rotY,
        -cubeSize, 0, 0,
        -90.0,
      );
    }
    
    // Sort by depth (back to front)
    faces.sort((a, b) => a.depth.compareTo(b.depth));
    
    // Draw all faces
    for (var face in faces) {
      _drawCubeFace(canvas, face);
    }
  }

  void _addFullFace(
    List<_CubeFace> faces,
    Face faceType,
    Offset center,
    double size,
    double rotX,
    double rotY,
    double offsetX,
    double offsetY,
    double offsetZ,
    double faceRotation,
  ) {
    final stickerSize = size / 3;
    final gap = stickerSize * 0.1;
    
    // Draw all 9 stickers (3x3 grid)
    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 3; col++) {
        // Get color from cube state
        final color = getColor(cubeState.faces[faceType.index][row][col]);
        
        // Calculate sticker position on the face
        final localX = (col - 1) * stickerSize;
        final localY = (row - 1) * stickerSize;
        
        // Transform based on face orientation
        List<Offset> corners = _calculateStickerCorners(
          center,
          localX,
          localY,
          offsetX,
          offsetY,
          offsetZ,
          stickerSize - gap,
          rotX,
          rotY,
          faceType,
        );
        
        // Calculate depth for sorting
        final depth = _calculateFaceDepth(
          offsetX,
          offsetY,
          offsetZ,
          rotX,
          rotY,
        );
        
        faces.add(_CubeFace(
          corners: corners,
          color: color,
          depth: depth,
          faceType: faceType,
        ));
      }
    }
  }

  List<Offset> _calculateStickerCorners(
    Offset center,
    double localX,
    double localY,
    double offsetX,
    double offsetY,
    double offsetZ,
    double size,
    double rotX,
    double rotY,
    Face faceType,
  ) {
    final half = size / 2;
    
    // Define 4 corners of the sticker in local face coordinates
    List<List<double>> localCorners;
    
    switch (faceType) {
      case Face.front:
        localCorners = [
          [localX - half, localY - half, 0],
          [localX + half, localY - half, 0],
          [localX + half, localY + half, 0],
          [localX - half, localY + half, 0],
        ];
        break;
      case Face.back:
        localCorners = [
          [-localX + half, localY - half, 0],
          [-localX - half, localY - half, 0],
          [-localX - half, localY + half, 0],
          [-localX + half, localY + half, 0],
        ];
        break;
      case Face.up:
        localCorners = [
          [localX - half, 0, -localY - half],
          [localX + half, 0, -localY - half],
          [localX + half, 0, -localY + half],
          [localX - half, 0, -localY + half],
        ];
        break;
      case Face.down:
        localCorners = [
          [localX - half, 0, localY - half],
          [localX + half, 0, localY - half],
          [localX + half, 0, localY + half],
          [localX - half, 0, localY + half],
        ];
        break;
      case Face.right:
        localCorners = [
          [0, localY - half, -localX - half],
          [0, localY - half, -localX + half],
          [0, localY + half, -localX + half],
          [0, localY + half, -localX - half],
        ];
        break;
      case Face.left:
        localCorners = [
          [0, localY - half, localX - half],
          [0, localY - half, localX + half],
          [0, localY + half, localX + half],
          [0, localY + half, localX - half],
        ];
        break;
    }
    
    // Transform each corner to screen space
    final List<Offset> screenCorners = [];
    
    for (var corner in localCorners) {
      var x = corner[0] + offsetX;
      var y = corner[1] + offsetY;
      var z = corner[2] + offsetZ;
      
      // Rotate around Y axis
      final x1 = x * math.cos(rotY) + z * math.sin(rotY);
      final z1 = -x * math.sin(rotY) + z * math.cos(rotY);
      
      // Rotate around X axis
      final y1 = y * math.cos(rotX) - z1 * math.sin(rotX);
      final z2 = y * math.sin(rotX) + z1 * math.cos(rotX);
      
      // Perspective projection
      final perspective = 1.0 / (1.0 + z2 * 0.0003);
      final screenX = center.dx + (x1 * scale * perspective);
      final screenY = center.dy + (y1 * scale * perspective);
      
      screenCorners.add(Offset(screenX, screenY));
    }
    
    return screenCorners;
  }

  double _calculateFaceDepth(
    double offsetX,
    double offsetY,
    double offsetZ,
    double rotX,
    double rotY,
  ) {
    // Rotate and return Z depth
    final z1 = -offsetX * math.sin(rotY) + offsetZ * math.cos(rotY);
    final z2 = offsetY * math.sin(rotX) + z1 * math.cos(rotX);
    return z2;
  }

  void _drawCubeFace(Canvas canvas, _CubeFace face) {
    // Create path
    final path = Path();
    path.moveTo(face.corners[0].dx, face.corners[0].dy);
    for (int i = 1; i < 4; i++) {
      path.lineTo(face.corners[i].dx, face.corners[i].dy);
    }
    path.close();
    
    // Shadow
    final shadowPath = Path();
    shadowPath.moveTo(face.corners[0].dx + 2, face.corners[0].dy + 2);
    for (int i = 1; i < 4; i++) {
      shadowPath.lineTo(face.corners[i].dx + 2, face.corners[i].dy + 2);
    }
    shadowPath.close();
    
    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = Colors.black.withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
    
    // Main sticker with gradient
    final rect = Rect.fromPoints(face.corners[0], face.corners[2]);
    
    // Add subtle shading based on face type
    Color finalColor = face.color;
    switch (face.faceType) {
      case Face.front:
        finalColor = Color.lerp(face.color, Colors.white, 0.05)!;
        break;
      case Face.back:
        finalColor = Color.lerp(face.color, Colors.black, 0.3)!;
        break;
      case Face.up:
        finalColor = Color.lerp(face.color, Colors.white, 0.1)!;
        break;
      case Face.down:
        finalColor = Color.lerp(face.color, Colors.black, 0.35)!;
        break;
      case Face.right:
        finalColor = Color.lerp(face.color, Colors.black, 0.15)!;
        break;
      case Face.left:
        finalColor = Color.lerp(face.color, Colors.black, 0.2)!;
        break;
    }
    
    // Draw with radial gradient
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          finalColor,
          Color.lerp(finalColor, Colors.black, 0.2)!,
        ],
        center: const Alignment(-0.3, -0.3),
        radius: 1.5,
      ).createShader(rect);
    
    canvas.drawPath(path, paint);
    
    // Glossy highlight (only on brighter faces)
    if (face.faceType == Face.front || face.faceType == Face.up || face.faceType == Face.right) {
      final centerX = face.corners.map((c) => c.dx).reduce((a, b) => a + b) / 4;
      final centerY = face.corners.map((c) => c.dy).reduce((a, b) => a + b) / 4;
      
      canvas.drawCircle(
        Offset(centerX - 5, centerY - 5),
        10,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withOpacity(0.4),
              Colors.white.withOpacity(0.0),
            ],
          ).createShader(Rect.fromCircle(
            center: Offset(centerX - 5, centerY - 5),
            radius: 10,
          )),
      );
    }
    
    // Black border
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black87
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_WrappedRubikPainter oldDelegate) {
    return oldDelegate.rotationX != rotationX ||
        oldDelegate.rotationY != rotationY ||
        oldDelegate.scale != scale ||
        oldDelegate.cubeState != cubeState;
  }
}

class _CubeFace {
  final List<Offset> corners;
  final Color color;
  final double depth;
  final Face faceType;
  
  _CubeFace({
    required this.corners,
    required this.color,
    required this.depth,
    required this.faceType,
  });
}
