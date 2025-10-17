import 'package:flutter/material.dart';

class NumberPad extends StatelessWidget {
  final Function(int) onNumberSelected;
  final VoidCallback onErase;
  final VoidCallback onNotes;
  final VoidCallback onHint;
  final bool notesMode;
  final bool isEnabled;
  final int hintsRemaining;

  const NumberPad({
    super.key,
    required this.onNumberSelected,
    required this.onErase,
    required this.onNotes,
    required this.onHint,
    required this.notesMode,
    required this.isEnabled,
    required this.hintsRemaining,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'NUMBER PAD',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          
          // Number buttons (1-5)
          Row(
            children: [
              for (int i = 1; i <= 5; i++)
                _buildNumberButton(i),
            ],
          ),
          const SizedBox(height: 10),
          
          // Number buttons (6-9)
          Row(
            children: [
              for (int i = 6; i <= 9; i++)
                _buildNumberButton(i),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 16),
          
          // Action buttons
          Row(
            children: [
              _buildActionButton(
                icon: Icons.backspace_outlined,
                label: 'Erase',
                color: Colors.orange.shade600,
                onTap: onErase,
              ),
              _buildActionButton(
                icon: Icons.edit_note,
                label: 'Notes',
                color: notesMode ? Colors.green.shade600 : Colors.grey.shade600,
                onTap: onNotes,
              ),
              _buildActionButton(
                icon: Icons.lightbulb_outline,
                label: 'Hint',
                color: Colors.amber.shade600,
                onTap: onHint,
                badge: hintsRemaining > 0 ? hintsRemaining.toString() : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumberButton(int number) {
    return Expanded(
      child: InkWell(
        onTap: isEnabled ? () => onNumberSelected(number) : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 60,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.blue.shade400,
                Colors.blue.shade600,
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withValues(alpha: 0.4),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Text(
              number.toString(),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    String? badge,
  }) {
    return Expanded(
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 70,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.4),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: Colors.white, size: 26),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              if (badge != null)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.red.shade600,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
