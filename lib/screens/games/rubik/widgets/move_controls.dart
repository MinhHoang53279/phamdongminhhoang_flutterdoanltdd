import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../models/rubik_models.dart';

class MoveControls extends StatefulWidget {
  final Function(Move) onMoveExecuted;
  final bool isEnabled;

  const MoveControls({
    super.key,
    required this.onMoveExecuted,
    this.isEnabled = true,
  });

  @override
  State<MoveControls> createState() => _MoveControlsState();
}

class _MoveControlsState extends State<MoveControls> {
  RotationType selectedRotationType = RotationType.clockwise;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'MOVE CONTROLS',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          
          // Face rotation buttons
          const Text(
            'FACE ROTATIONS',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          _buildFaceButtons(),
          
          const SizedBox(height: 16),
          
          // Rotation type modifiers
          const Text(
            'MODIFIERS',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          _buildRotationTypeButtons(),
        ],
      ),
    );
  }

  Widget _buildFaceButtons() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildFaceButton(Face.front, 'F', 'Front', const Color(0xFF4CAF50)),
        _buildFaceButton(Face.back, 'B', 'Back', const Color(0xFF2196F3)),
        _buildFaceButton(Face.left, 'L', 'Left', const Color(0xFFFF9800)),
        _buildFaceButton(Face.right, 'R', 'Right', const Color(0xFFF44336)),
        _buildFaceButton(Face.up, 'U', 'Up', const Color(0xFFFFEB3B)),
        _buildFaceButton(Face.down, 'D', 'Down', const Color(0xFF9C27B0)),
      ],
    );
  }

  Widget _buildFaceButton(Face face, String notation, String label, Color color) {
    return GestureDetector(
      onTap: widget.isEnabled ? () => _executeFaceMove(face) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: widget.isEnabled ? color : Colors.grey,
          borderRadius: BorderRadius.circular(8),
          boxShadow: widget.isEnabled ? [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ] : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              notation,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 8,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRotationTypeButtons() {
    return Row(
      children: [
        Expanded(
          child: _buildRotationTypeButton(
            RotationType.clockwise,
            '🔄',
            'Clockwise',
            const Color(0xFF00BCD4),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildRotationTypeButton(
            RotationType.counterClockwise,
            '🔄\'',
            'Counter-CW',
            const Color(0xFF673AB7),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildRotationTypeButton(
            RotationType.double,
            '2️⃣',
            'Double',
            const Color(0xFFE91E63),
          ),
        ),
      ],
    );
  }

  Widget _buildRotationTypeButton(RotationType type, String emoji, String label, Color color) {
    final isSelected = selectedRotationType == type;
    
    return GestureDetector(
      onTap: widget.isEnabled ? () => _selectRotationType(type) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected 
              ? (widget.isEnabled ? color : Colors.grey)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected 
                ? (widget.isEnabled ? color : Colors.grey)
                : (widget.isEnabled ? color.withValues(alpha: 0.5) : Colors.grey),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              emoji,
              style: TextStyle(
                fontSize: 16,
                color: widget.isEnabled ? Colors.white : Colors.grey[400],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: widget.isEnabled 
                    ? (isSelected ? Colors.white : Colors.white70)
                    : Colors.grey[400],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _executeFaceMove(Face face) {
    if (!widget.isEnabled) return;
    
    final move = Move(face, selectedRotationType);
    widget.onMoveExecuted(move);
    
    // Haptic feedback
    HapticFeedback.lightImpact();
  }

  void _selectRotationType(RotationType type) {
    if (!widget.isEnabled) return;
    
    setState(() {
      selectedRotationType = type;
    });
    
    HapticFeedback.selectionClick();
  }
}

// Quick Move Buttons for common algorithms
class QuickMoveButtons extends StatelessWidget {
  final Function(List<Move>) onAlgorithmExecuted;
  final bool isEnabled;

  const QuickMoveButtons({
    super.key,
    required this.onAlgorithmExecuted,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'QUICK ALGORITHMS',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildAlgorithmButton(
                'Sexy Move',
                'R U R\' U\'',
                _sexyMove,
                const Color(0xFFE91E63),
              ),
              _buildAlgorithmButton(
                'Sledgehammer',
                'R\' F R F\'',
                _sledgehammer,
                const Color(0xFF9C27B0),
              ),
              _buildAlgorithmButton(
                'T-Perm',
                'R U R\' F\' R U R\' U\' R\' F R2 U\' R\'',
                _tPerm,
                const Color(0xFF3F51B5),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAlgorithmButton(String name, String notation, List<Move> algorithm, Color color) {
    return GestureDetector(
      onTap: isEnabled ? () => onAlgorithmExecuted(algorithm) : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isEnabled ? color : Colors.grey,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              name,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              notation,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.white70,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Move> get _sexyMove => [
    const Move(Face.right, RotationType.clockwise),
    const Move(Face.up, RotationType.clockwise),
    const Move(Face.right, RotationType.counterClockwise),
    const Move(Face.up, RotationType.counterClockwise),
  ];

  List<Move> get _sledgehammer => [
    const Move(Face.right, RotationType.counterClockwise),
    const Move(Face.front, RotationType.clockwise),
    const Move(Face.right, RotationType.clockwise),
    const Move(Face.front, RotationType.counterClockwise),
  ];

  List<Move> get _tPerm => [
    const Move(Face.right, RotationType.clockwise),
    const Move(Face.up, RotationType.clockwise),
    const Move(Face.right, RotationType.counterClockwise),
    const Move(Face.front, RotationType.counterClockwise),
    const Move(Face.right, RotationType.clockwise),
    const Move(Face.up, RotationType.clockwise),
    const Move(Face.right, RotationType.counterClockwise),
    const Move(Face.up, RotationType.counterClockwise),
    const Move(Face.right, RotationType.counterClockwise),
    const Move(Face.front, RotationType.clockwise),
    const Move(Face.right, RotationType.double),
    const Move(Face.up, RotationType.counterClockwise),
    const Move(Face.right, RotationType.counterClockwise),
  ];
}

// Keyboard shortcuts for desktop
class MoveControlsKeyboard extends StatefulWidget {
  final Function(Move) onMoveExecuted;
  final Widget child;

  const MoveControlsKeyboard({
    super.key,
    required this.onMoveExecuted,
    required this.child,
  });

  @override
  State<MoveControlsKeyboard> createState() => _MoveControlsKeyboardState();
}

class _MoveControlsKeyboardState extends State<MoveControlsKeyboard> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: widget.child,
    );
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    Move? move;
    
    switch (event.logicalKey) {
      case LogicalKeyboardKey.keyF:
        move = const Move(Face.front, RotationType.clockwise);
        break;
      case LogicalKeyboardKey.keyB:
        move = const Move(Face.back, RotationType.clockwise);
        break;
      case LogicalKeyboardKey.keyL:
        move = const Move(Face.left, RotationType.clockwise);
        break;
      case LogicalKeyboardKey.keyR:
        move = const Move(Face.right, RotationType.clockwise);
        break;
      case LogicalKeyboardKey.keyU:
        move = const Move(Face.up, RotationType.clockwise);
        break;
      case LogicalKeyboardKey.keyD:
        move = const Move(Face.down, RotationType.clockwise);
        break;
    }

    if (move != null) {
      // Check for modifiers
      if (HardwareKeyboard.instance.isShiftPressed) {
        // Shift + key = counter-clockwise
        move = Move(move.face, RotationType.counterClockwise);
      } else if (HardwareKeyboard.instance.isControlPressed) {
        // Ctrl + key = double turn
        move = Move(move.face, RotationType.double);
      }
      
      widget.onMoveExecuted(move);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }
}
