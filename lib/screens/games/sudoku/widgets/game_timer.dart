import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class GameTimer extends StatefulWidget {
  final Duration elapsed;
  final bool isPaused;
  final VoidCallback? onPause;
  final VoidCallback? onResume;

  const GameTimer({
    super.key,
    required this.elapsed,
    required this.isPaused,
    this.onPause,
    this.onResume,
  });

  @override
  State<GameTimer> createState() => _GameTimerState();
}

class _GameTimerState extends State<GameTimer> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    if (widget.isPaused) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(GameTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.isPaused != oldWidget.isPaused) {
      if (widget.isPaused) {
        _pulseController.repeat(reverse: true);
      } else {
        _pulseController.stop();
        _pulseController.reset();
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.isPaused ? widget.onResume : widget.onPause,
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: widget.isPaused ? _pulseAnimation.value : 1.0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: widget.isPaused 
                    ? const Color(0xFFF44336).withValues(alpha: 0.1)
                    : const Color(0xFF42A5F5).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: widget.isPaused 
                      ? const Color(0xFFF44336)
                      : const Color(0xFF42A5F5),
                  width: 2,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    widget.isPaused ? Icons.play_arrow : Icons.timer,
                    color: widget.isPaused 
                        ? const Color(0xFFF44336)
                        : const Color(0xFF42A5F5),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatTime(widget.elapsed),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: widget.isPaused 
                          ? const Color(0xFFF44336)
                          : const Color(0xFF42A5F5),
                      fontFamily: 'monospace',
                    ),
                  ),
                  if (widget.isPaused) ...[
                    const SizedBox(width: 8),
                    const Text(
                      'PAUSED',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF44336),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatTime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    
    if (duration.inHours > 0) {
      String hours = duration.inHours.toString();
      String minutes = twoDigits(duration.inMinutes.remainder(60));
      String seconds = twoDigits(duration.inSeconds.remainder(60));
      return '$hours:$minutes:$seconds';
    } else {
      String minutes = twoDigits(duration.inMinutes);
      String seconds = twoDigits(duration.inSeconds.remainder(60));
      return '$minutes:$seconds';
    }
  }
}

// Compact timer for header
class CompactTimer extends StatelessWidget {
  final Duration elapsed;
  final bool isPaused;

  const CompactTimer({
    super.key,
    required this.elapsed,
    required this.isPaused,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isPaused 
            ? const Color(0xFFF44336).withValues(alpha: 0.1)
            : const Color(0xFF42A5F5).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPaused ? Icons.pause : Icons.timer,
            color: isPaused 
                ? const Color(0xFFF44336)
                : const Color(0xFF42A5F5),
            size: 16,
          ),
          const SizedBox(width: 4),
          Text(
            _formatTime(elapsed),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isPaused 
                  ? const Color(0xFFF44336)
                  : const Color(0xFF42A5F5),
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    ).animate(
      target: isPaused ? 1 : 0,
    ).shake(
      duration: 500.ms,
      hz: 2,
    );
  }

  String _formatTime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    
    if (duration.inHours > 0) {
      String hours = duration.inHours.toString();
      String minutes = twoDigits(duration.inMinutes.remainder(60));
      String seconds = twoDigits(duration.inSeconds.remainder(60));
      return '$hours:$minutes:$seconds';
    } else {
      String minutes = twoDigits(duration.inMinutes);
      String seconds = twoDigits(duration.inSeconds.remainder(60));
      return '$minutes:$seconds';
    }
  }
}

// Stopwatch style timer with lap functionality
class StopwatchTimer extends StatefulWidget {
  final Duration elapsed;
  final bool isPaused;
  final VoidCallback? onLap;

  const StopwatchTimer({
    super.key,
    required this.elapsed,
    required this.isPaused,
    this.onLap,
  });

  @override
  State<StopwatchTimer> createState() => _StopwatchTimerState();
}

class _StopwatchTimerState extends State<StopwatchTimer> {
  final List<Duration> _laps = [];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Main timer display
        Container(
          padding: const EdgeInsets.all(20),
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
          child: Column(
            children: [
              Text(
                _formatTime(widget.elapsed),
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1565C0),
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.onLap != null)
                    ElevatedButton(
                      onPressed: widget.onLap,
                      child: const Text('Lap'),
                    ),
                ],
              ),
            ],
          ),
        ),
        
        // Lap times
        if (_laps.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            constraints: const BoxConstraints(maxHeight: 200),
            child: ListView.builder(
              itemCount: _laps.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: Text('${index + 1}'),
                  title: Text(_formatTime(_laps[index])),
                  dense: true,
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  String _formatTime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String threeDigits(int n) => n.toString().padLeft(3, '0');
    
    String minutes = twoDigits(duration.inMinutes);
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    String milliseconds = threeDigits(duration.inMilliseconds.remainder(1000));
    
    return '$minutes:$seconds.$milliseconds';
  }

  void addLap() {
    setState(() {
      _laps.add(widget.elapsed);
    });
  }
}
