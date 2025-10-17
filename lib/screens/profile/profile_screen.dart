import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/api_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/audio_service.dart';
import '../../services/network_service.dart';
import '../../widgets/custom_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  // ✅ Real data from backend
  bool _isLoadingStats = true;
  bool _isLoadingAchievements = true;
  Map<String, dynamic> _stats = {};
  List<Map<String, dynamic>> _achievements = [];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    // ✅ Load data from backend
    _loadUserStats();
    _loadAchievements();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  // ✅ Load user stats from backend
  Future<void> _loadUserStats() async {
    if (!mounted) return;
    
    setState(() => _isLoadingStats = true);
    
    try {
      final networkService = NetworkService.instance;
      final response = await networkService.get(ApiConstants.userStats);
      
      if (response.statusCode == 200 && mounted) {
        setState(() {
          _stats = response.data is Map ? Map<String, dynamic>.from(response.data) : {};
          _isLoadingStats = false;
        });
        debugPrint('✅ User stats loaded: $_stats');
      }
    } catch (e) {
      debugPrint('❌ Failed to load stats: $e');
      if (mounted) {
        setState(() {
          _stats = {
            'gamesPlayed': 0,
            'wins': 0,
            'bestScore': 0,
            'rank': 0,
          };
          _isLoadingStats = false;
        });
      }
    }
  }
  
  // ✅ Load achievements from backend
  Future<void> _loadAchievements() async {
    if (!mounted) return;
    
    setState(() => _isLoadingAchievements = true);
    
    try {
      final networkService = NetworkService.instance;
      final response = await networkService.get(ApiConstants.userAchievements);
      
      if (response.statusCode == 200 && mounted) {
        setState(() {
          _achievements = response.data is List 
              ? List<Map<String, dynamic>>.from(response.data) 
              : [];
          _isLoadingAchievements = false;
        });
        debugPrint('✅ Achievements loaded: ${_achievements.length} items');
      }
    } catch (e) {
      debugPrint('❌ Failed to load achievements: $e');
      if (mounted) {
        setState(() {
          _achievements = [];
          _isLoadingAchievements = false;
        });
      }
    }
  }

  Future<void> _logout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'profile.logout'.tr(),
          style: GoogleFonts.orbitron(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'auth.logout_confirm'.tr(),
          style: GoogleFonts.poppins(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: Text(
              'common.cancel'.tr(),
              style: GoogleFonts.poppins(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () async {
              context.pop();
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              await authProvider.logout();
              // GoRouter will automatically redirect to /login
              debugPrint('✅ Logout successful - GoRouter will redirect');
            },
            child: Text(
              'profile.logout'.tr(),
              style: GoogleFonts.poppins(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildProfileCard(user),
                const SizedBox(height: 24),
                _buildStatsGrid(),
                const SizedBox(height: 24),
                _buildAchievements(),
                const SizedBox(height: 24),
                _buildSettings(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(
              Icons.person,
              color: Colors.white,
              size: 24,
            ),
          ).animate().scale(
            duration: 800.ms,
            curve: Curves.elasticOut,
          ),
          
          const SizedBox(width: 16),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'profile.title'.tr(),
                  style: GoogleFonts.orbitron(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'profile.manage_account'.tr(),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ).animate().fadeIn(delay: 200.ms).slideX(
              begin: -0.3,
              duration: 600.ms,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(user) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: AppTheme.gameCardGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                // Avatar
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      user?.displayName?.substring(0, 1).toUpperCase() ?? 
                      user?.username.substring(0, 1).toUpperCase() ?? 'U',
                      style: GoogleFonts.orbitron(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Name
                Text(
                  user?.displayName ?? user?.username ?? 'Unknown User',
                  style: GoogleFonts.orbitron(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                
                const SizedBox(height: 4),
                
                // Username
                Text(
                  '@${user?.username ?? 'unknown'}',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // Email
                Text(
                  user?.email ?? 'no-email@example.com',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.white54,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Member since
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Member since ${_formatDate(user?.createdAt)}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ).animate().fadeIn(delay: 400.ms).scale(begin: const Offset(0.8, 0.8));
  }

  Widget _buildStatsGrid() {
    // ✅ Use real data from backend
    final gamesPlayed = _isLoadingStats ? '...' : '${_stats['gamesPlayed'] ?? 0}';
    final wins = _isLoadingStats ? '...' : '${_stats['wins'] ?? 0}';
    final bestScore = _isLoadingStats ? '...' : '${_stats['bestScore'] ?? 0}';
    final rank = _isLoadingStats ? '...' : (_stats['rank'] != null && _stats['rank'] > 0 ? '#${_stats['rank']}' : 'N/A');
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Game Statistics',
                style: GoogleFonts.orbitron(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              if (_isLoadingStats) ...[
                const SizedBox(width: 12),
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
            ],
          ),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(child: _buildStatItem('Games Played', gamesPlayed, Icons.games)),
              Expanded(child: _buildStatItem('Wins', wins, Icons.emoji_events)),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(child: _buildStatItem('profile.best_score'.tr(), bestScore, Icons.star)),
              Expanded(child: _buildStatItem('profile.rank'.tr(), rank, Icons.leaderboard)),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.3);
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: AppTheme.accentColor,
          size: 24,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.orbitron(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.white70,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildAchievements() {
    // ✅ Use real data from backend with fallback
    final achievements = _achievements.isNotEmpty ? _achievements : [
      {'title': 'profile.no_achievements'.tr(), 'description': 'profile.start_playing'.tr(), 'iconName': 'info', 'unlocked': false},
    ];
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'profile.achievements'.tr(),
                style: GoogleFonts.orbitron(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              if (_isLoadingAchievements) ...[
                const SizedBox(width: 12),
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
            ],
          ),
          
          const SizedBox(height: 16),
          
          ...achievements.map((achievement) {
            final unlocked = achievement['unlocked'] == true || achievement['isUnlocked'] == true;
            final iconName = achievement['iconName'] as String? ?? 'emoji_events';
            final icon = _getIconFromName(iconName);
            
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: unlocked
                    ? AppTheme.successColor.withOpacity(0.2)
                    : Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: unlocked
                      ? AppTheme.successColor.withOpacity(0.3)
                      : Colors.white.withOpacity(0.1),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    icon,
                    color: unlocked ? AppTheme.successColor : Colors.white54,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          achievement['title'] as String? ?? 'Unknown',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: unlocked ? Colors.white : Colors.white54,
                          ),
                        ),
                        Text(
                          achievement['description'] as String? ?? '',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: unlocked ? Colors.white70 : Colors.white38,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (unlocked)
                    const Icon(
                      Icons.check_circle,
                      color: AppTheme.successColor,
                      size: 20,
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.3);
  }
  
  // ✅ Helper to map icon names from backend to Flutter icons
  IconData _getIconFromName(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'emoji_events':
      case 'trophy':
        return Icons.emoji_events;
      case 'speed':
      case 'fast':
        return Icons.speed;
      case 'star':
        return Icons.star;
      case 'school':
      case 'education':
        return Icons.school;
      case 'games':
        return Icons.games;
      case 'military_tech':
      case 'medal':
        return Icons.military_tech;
      case 'info':
        return Icons.info_outline;
      default:
        return Icons.emoji_events;
    }
  }

  Widget _buildSettings() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'nav.settings'.tr(),
            style: GoogleFonts.orbitron(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // ✅ NEW: Settings button
          _buildSettingItem(
            'profile.settings'.tr(),
            'settings.subtitle'.tr(),
            Icons.settings_rounded,
            () {
              final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
              settingsProvider.playHaptic(HapticType.medium);
              context.push('/settings');
            },
          ),
          
          _buildSettingItem(
            'profile.edit_profile'.tr(),
            'profile.update_info'.tr(),
            Icons.edit,
            () {
              // TODO: Navigate to edit profile
            },
          ),
          
          _buildSettingItem(
            'profile.notifications'.tr(),
            'profile.notification_prefs'.tr(),
            Icons.notifications,
            () {
              // TODO: Navigate to notifications settings
            },
          ),
          
          _buildSettingItem(
            'profile.privacy'.tr(),
            'profile.privacy_settings'.tr(),
            Icons.privacy_tip,
            () {
              // TODO: Navigate to privacy settings
            },
          ),
          
          const SizedBox(height: 16),
          
          CustomButton(
            text: 'profile.logout'.tr(),
            icon: Icons.logout,
            onPressed: _logout,
            backgroundColor: AppTheme.errorColor,
          ),
        ],
      ),
    ).animate().fadeIn(delay: 1000.ms).slideY(begin: 0.3);
  }

  Widget _buildSettingItem(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: AppTheme.accentColor,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white54,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Unknown';
    return '${date.day}/${date.month}/${date.year}';
  }
}
