import 'package:flutter/material.dart';
import '../../../../models/game2048_models.dart';

class Game2048Tile extends StatefulWidget {
  final int value;
  final double size;
  final bool isNew;
  final bool isMerged;
  final Animation<double>? scaleAnimation;

  const Game2048Tile({
    super.key,
    required this.value,
    required this.size,
    this.isNew = false,
    this.isMerged = false,
    this.scaleAnimation,
  });

  @override
  State<Game2048Tile> createState() => _Game2048TileState();
}

class _Game2048TileState extends State<Game2048Tile>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimation();
  }

  void _initializeAnimation() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    if (widget.isNew) {
      // New tile appears with scale animation
      _scaleAnimation = Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ));
      _animationController.forward();
    } else if (widget.isMerged) {
      // Merged tile has bounce animation
      _scaleAnimation = Tween<double>(
        begin: 1.0,
        end: 1.2,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ));
      _animationController.forward().then((_) {
        _animationController.reverse();
      });
    } else {
      // Static tile
      _scaleAnimation = Tween<double>(
        begin: 1.0,
        end: 1.0,
      ).animate(_animationController);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tileStyle = TileStyle.getStyle(widget.value);
    
    return AnimatedBuilder(
      animation: widget.scaleAnimation ?? _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.scaleAnimation?.value ?? _scaleAnimation.value,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: tileStyle.backgroundColor,
              borderRadius: BorderRadius.circular(6),
              boxShadow: widget.value > 0 ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 3,
                  offset: const Offset(0, 2),
                ),
              ] : null,
            ),
            child: widget.value == 0 ? null : Center(
              child: Text(
                widget.value.toString(),
                style: TextStyle(
                  color: tileStyle.textColor,
                  fontSize: _getFontSize(widget.value, widget.size),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  double _getFontSize(int value, double tileSize) {
    // Adjust font size based on tile size and value length
    final baseSize = tileSize * 0.4;
    final valueLength = value.toString().length;
    
    if (valueLength <= 2) return baseSize;
    if (valueLength == 3) return baseSize * 0.8;
    if (valueLength == 4) return baseSize * 0.65;
    return baseSize * 0.5;
  }
}

// Animated tile for move transitions
class AnimatedTile extends StatefulWidget {
  final int value;
  final double size;
  final Offset fromPosition;
  final Offset toPosition;
  final Duration duration;
  final VoidCallback? onComplete;

  const AnimatedTile({
    super.key,
    required this.value,
    required this.size,
    required this.fromPosition,
    required this.toPosition,
    this.duration = const Duration(milliseconds: 150),
    this.onComplete,
  });

  @override
  State<AnimatedTile> createState() => _AnimatedTileState();
}

class _AnimatedTileState extends State<AnimatedTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _positionAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _positionAnimation = Tween<Offset>(
      begin: widget.fromPosition,
      end: widget.toPosition,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    _controller.forward().then((_) {
      widget.onComplete?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _positionAnimation,
      builder: (context, child) {
        return Positioned(
          left: _positionAnimation.value.dx,
          top: _positionAnimation.value.dy,
          child: Game2048Tile(
            value: widget.value,
            size: widget.size,
          ),
        );
      },
    );
  }
}

// Tile with number animation
class NumberAnimatedTile extends StatefulWidget {
  final int oldValue;
  final int newValue;
  final double size;

  const NumberAnimatedTile({
    super.key,
    required this.oldValue,
    required this.newValue,
    required this.size,
  });

  @override
  State<NumberAnimatedTile> createState() => _NumberAnimatedTileState();
}

class _NumberAnimatedTileState extends State<NumberAnimatedTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _numberAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _numberAnimation = IntTween(
      begin: widget.oldValue,
      end: widget.newValue,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _numberAnimation,
      builder: (context, child) {
        return Game2048Tile(
          value: _numberAnimation.value,
          size: widget.size,
        );
      },
    );
  }
}

// Tile with glow effect for special tiles
class GlowTile extends StatefulWidget {
  final int value;
  final double size;
  final Color glowColor;

  const GlowTile({
    super.key,
    required this.value,
    required this.size,
    required this.glowColor,
  });

  @override
  State<GlowTile> createState() => _GlowTileState();
}

class _GlowTileState extends State<GlowTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _glowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              BoxShadow(
                color: widget.glowColor.withValues(alpha: _glowAnimation.value * 0.5),
                blurRadius: 10 * _glowAnimation.value,
                spreadRadius: 2 * _glowAnimation.value,
              ),
            ],
          ),
          child: Game2048Tile(
            value: widget.value,
            size: widget.size,
          ),
        );
      },
    );
  }
}

// Tile factory for creating appropriate tile types
class TileFactory {
  static Widget createTile({
    required int value,
    required double size,
    bool isNew = false,
    bool isMerged = false,
    bool hasGlow = false,
    Animation<double>? scaleAnimation,
  }) {
    if (hasGlow && (value == 2048 || value == 4096 || value == 8192)) {
      return GlowTile(
        value: value,
        size: size,
        glowColor: _getGlowColor(value),
      );
    }

    return Game2048Tile(
      value: value,
      size: size,
      isNew: isNew,
      isMerged: isMerged,
      scaleAnimation: scaleAnimation,
    );
  }

  static Color _getGlowColor(int value) {
    switch (value) {
      case 2048:
        return const Color(0xFFEDC22E);
      case 4096:
        return Colors.orange;
      case 8192:
        return Colors.red;
      default:
        return const Color(0xFFEDC22E);
    }
  }
}

// Tile with particle effects
class ParticleTile extends StatefulWidget {
  final int value;
  final double size;
  final bool showParticles;

  const ParticleTile({
    super.key,
    required this.value,
    required this.size,
    this.showParticles = false,
  });

  @override
  State<ParticleTile> createState() => _ParticleTileState();
}

class _ParticleTileState extends State<ParticleTile>
    with TickerProviderStateMixin {
  late AnimationController _particleController;
  late List<Animation<Offset>> _particleAnimations;

  @override
  void initState() {
    super.initState();
    if (widget.showParticles) {
      _initializeParticles();
    }
  }

  void _initializeParticles() {
    _particleController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _particleAnimations = List.generate(8, (index) {
      return Tween<Offset>(
        begin: Offset.zero,
        end: Offset(
          50 * (index % 2 == 0 ? 1 : -1) * (index / 8),
          50 * (index % 3 == 0 ? 1 : -1) * (index / 8),
        ),
      ).animate(CurvedAnimation(
        parent: _particleController,
        curve: Curves.easeOut,
      ));
    });

    _particleController.forward();
  }

  @override
  void dispose() {
    if (widget.showParticles) {
      _particleController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Game2048Tile(
          value: widget.value,
          size: widget.size,
        ),
        if (widget.showParticles) ..._buildParticles(),
      ],
    );
  }

  List<Widget> _buildParticles() {
    return _particleAnimations.map((animation) {
      return AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          return Transform.translate(
            offset: animation.value,
            child: Opacity(
              opacity: 1.0 - _particleController.value,
              child: Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: Color(0xFFEDC22E),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          );
        },
      );
    }).toList();
  }
}
