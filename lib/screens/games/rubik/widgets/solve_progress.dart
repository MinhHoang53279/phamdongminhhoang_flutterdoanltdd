import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../models/rubik_models.dart' as models;

class SolveProgress extends StatelessWidget {
  final models.SolveProgress progress;

  const SolveProgress({
    super.key,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                '🎯 Progress: ',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Expanded(
                child: _buildProgressBar(),
              ),
              Text(
                '${(progress.progressPercentage * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildProgressSteps(),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Container(
      height: 6,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(3),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress.progressPercentage,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF4CAF50),
                Color(0xFF8BC34A),
                Color(0xFFCDDC39),
                Color(0xFFFFEB3B),
              ],
              stops: [0.0, 0.33, 0.66, 1.0],
            ),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    ).animate().scaleX(
      duration: 500.ms,
      curve: Curves.easeOut,
    );
  }

  Widget _buildProgressSteps() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildProgressStep('Cross', progress.crossComplete, const Color(0xFF4CAF50)),
        _buildProgressStep('F2L', progress.f2lComplete, const Color(0xFF2196F3)),
        _buildProgressStep('OLL', progress.ollComplete, const Color(0xFFFF9800)),
        _buildProgressStep('PLL', progress.pllComplete, const Color(0xFFF44336)),
      ],
    );
  }

  Widget _buildProgressStep(String label, bool isComplete, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: isComplete ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isComplete ? color : Colors.white.withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: isComplete
              ? const Icon(
                  Icons.check,
                  size: 16,
                  color: Colors.white,
                )
              : null,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isComplete ? color : Colors.white54,
            fontWeight: isComplete ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    ).animate(
      target: isComplete ? 1 : 0,
    ).scale(
      duration: 300.ms,
      curve: Curves.elasticOut,
    );
  }
}

// Detailed progress widget with explanations
class DetailedSolveProgress extends StatelessWidget {
  final models.SolveProgress progress;
  final bool showDetails;

  const DetailedSolveProgress({
    super.key,
    required this.progress,
    this.showDetails = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.trending_up, color: Color(0xFF1565C0)),
              const SizedBox(width: 8),
              const Text(
                'SOLVE PROGRESS',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1565C0),
                ),
              ),
              const Spacer(),
              Text(
                progress.currentStage,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF424242),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildDetailedSteps(),
        ],
      ),
    );
  }

  Widget _buildDetailedSteps() {
    return Column(
      children: [
        _buildDetailedStep(
          '1. Cross',
          'Form a white cross on the bottom face',
          progress.crossComplete,
          const Color(0xFF4CAF50),
          Icons.add,
        ),
        _buildDetailedStep(
          '2. F2L',
          'Complete the first two layers',
          progress.f2lComplete,
          const Color(0xFF2196F3),
          Icons.layers,
        ),
        _buildDetailedStep(
          '3. OLL',
          'Orient the last layer (make top face uniform)',
          progress.ollComplete,
          const Color(0xFFFF9800),
          Icons.rotate_right,
        ),
        _buildDetailedStep(
          '4. PLL',
          'Permute the last layer (solve the cube)',
          progress.pllComplete,
          const Color(0xFFF44336),
          Icons.check_circle,
        ),
      ],
    );
  }

  Widget _buildDetailedStep(String title, String description, bool isComplete, Color color, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isComplete ? color.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isComplete ? color : Colors.grey.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isComplete ? color : Colors.grey,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              isComplete ? Icons.check : icon,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isComplete ? color : Colors.grey[600],
                  ),
                ),
                if (showDetails) ...[
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isComplete)
            Icon(
              Icons.check_circle,
              color: color,
              size: 20,
            ),
        ],
      ),
    ).animate(
      target: isComplete ? 1 : 0,
    ).slideX(
      begin: 0.3,
      duration: 400.ms,
      curve: Curves.easeOut,
    ).fadeIn(
      duration: 400.ms,
    );
  }
}

// Circular progress indicator for solve progress
class CircularSolveProgress extends StatelessWidget {
  final models.SolveProgress progress;
  final double size;

  const CircularSolveProgress({
    super.key,
    required this.progress,
    this.size = 80,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background circle
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: 1.0,
              strokeWidth: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(
                Colors.white.withValues(alpha: 0.1),
              ),
            ),
          ),
          
          // Progress circle
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: progress.progressPercentage,
              strokeWidth: 6,
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation<Color>(
                _getProgressColor(progress.progressPercentage),
              ),
            ),
          ),
          
          // Center text
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${(progress.progressPercentage * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                progress.currentStage,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().scale(
      duration: 500.ms,
      curve: Curves.elasticOut,
    );
  }

  Color _getProgressColor(double progress) {
    if (progress < 0.25) return const Color(0xFFF44336);
    if (progress < 0.5) return const Color(0xFFFF9800);
    if (progress < 0.75) return const Color(0xFF2196F3);
    return const Color(0xFF4CAF50);
  }
}
