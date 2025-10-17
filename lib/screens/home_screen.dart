import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart'; // ✅ Added for audio
import '../services/audio_service.dart'; // ✅ Added for audio
import '../widgets/gradient_background.dart';
import '../models/game_info.dart';
import 'games/sudoku/sudoku_game_screen.dart';
import 'games/battleship/battleship_screen.dart';
import 'games/rubik/rubik_game_screen.dart';
import 'games/game2048/game2048_game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _floatingController;

  final List<GameInfo> _games = [
    GameInfo(
      title: 'Sudoku',
      description: 'Classic number puzzle',
      icon: Icons.grid_3x3,
      gradient: const LinearGradient(
        colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      route: const SudokuGameScreen(),
    ),
    GameInfo(
      title: '2048',
      description: 'Merge tiles to reach 2048',
      icon: Icons.apps,
      gradient: const LinearGradient(
        colors: [Color(0xFFFF6B6B), Color(0xFFFFE66D)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      route: const Game2048GameScreen(),
    ),
    GameInfo(
      title: 'Rubik Cube',
      description: 'Solve the 3D puzzle',
      icon: Icons.view_in_ar,
      gradient: const LinearGradient(
        colors: [Color(0xFF4ECDC4), Color(0xFF44A08D)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      route: const RubikGameScreen(),
    ),
    GameInfo(
      title: 'Battleship',
      description: 'Naval combat strategy',
      icon: Icons.directions_boat,
      gradient: const LinearGradient(
        colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      route: const BattleshipScreen(),
    ),
  ];

  @override
  void initState() {
    super.initState();
    try {
      _floatingController = AnimationController(
        duration: const Duration(seconds: 3),
        vsync: this,
      )..repeat(reverse: true);

      // 🎵 Play menu music when home screen loads
      _playMenuMusic();

      print('✅ HomeScreen: Animation controller initialized');
      print('✅ HomeScreen: initState complete');
    } catch (e, stackTrace) {
      print('❌ HomeScreen initState ERROR: $e');
      print('📍 STACK TRACE: $stackTrace');
      rethrow;
    }
  }
  
  /// 🎵 Play menu background music
  void _playMenuMusic() {
    try {
      AudioService().playMusic(MusicTrack.menuTheme, fadeIn: true);
      print('🎵 Playing menu music');
    } catch (e) {
      print('❌ Error playing menu music: $e');
    }
  }
  
  @override
  void dispose() {
    _floatingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Games',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // Show notifications
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              await authProvider.logout();
              // GoRouter will automatically redirect to /login
              print('✅ Logout successful - GoRouter will redirect');
            },
          ),
        ],
      ),
      body: GradientBackground(
        child: _buildGamesScreen(),
      ),
    );
  }

  Widget _buildGamesScreen() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back!',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Consumer<AuthProvider>(
                          builder: (context, authProvider, child) {
                            return Text(
                              authProvider.currentUser?.displayName ?? 'Player',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _floatingController,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, 5 * _floatingController.value),
                        child: const Icon(
                          Icons.games,
                          color: Colors.white,
                          size: 40,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.3, end: 0),

            const SizedBox(height: 24),

            // Games Grid
            Expanded(
              child: AnimationLimiter(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: _games.length,
                  itemBuilder: (context, index) {
                    return AnimationConfiguration.staggeredGrid(
                      position: index,
                      duration: const Duration(milliseconds: 600),
                      columnCount: 2,
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: _buildGameCard(_games[index]),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameCard(GameInfo game) {
    return GestureDetector(
      onTap: () {
        // 🎵 Play button tap sound
        try {
          AudioService().playSFX(SoundEffect.tap);
          // 📳 Play haptic feedback
          final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
          settingsProvider.playHaptic(HapticType.medium);
        } catch (e) {
          print('❌ Error playing audio/haptic: $e');
        }
        
        // ✅ FIX: Use rootNavigator to hide bottom navigation bar when entering games
        Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute(builder: (_) => game.route),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: game.gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: game.gradient.colors.first.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                game.icon,
                size: 40,
                color: Colors.white,
              ),
              const Spacer(),
              Text(
                game.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                game.description,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Play Now',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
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

