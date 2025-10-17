import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/settings_provider.dart';
import '../../models/user_settings.dart';
import '../../services/audio_service.dart';
import '../../widgets/language_selector.dart';

/// ⚙️ Settings Screen - Beautiful & Comprehensive
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.surfaceColor,
        elevation: 0,
        title: Row(
          children: [
            Icon(Icons.settings_rounded, color: AppTheme.primaryColor),
            const SizedBox(width: 12),
            Text(
              'settings.title'.tr(),
              style: GoogleFonts.orbitron(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.2, end: 0),
        actions: [
          // Sync button
          if (settingsProvider.isSyncing)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.cloud_sync_rounded),
              tooltip: 'settings.sync_cloud'.tr(),
              onPressed: () async {
                await settingsProvider.playHaptic(HapticType.medium);
                await settingsProvider.syncWithBackend();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('✅ ${'settings.sync_cloud'.tr()}'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
            ),
          // Reset button
          IconButton(
            icon: const Icon(Icons.restore_rounded),
            tooltip: 'settings.reset_settings'.tr(),
            onPressed: () => _showResetDialog(context, settingsProvider),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryColor,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: Colors.white54,
          tabs: [
            Tab(icon: const Icon(Icons.volume_up_rounded), text: 'settings.audio'.tr()),
            Tab(icon: const Icon(Icons.videogame_asset_rounded), text: 'settings.graphics'.tr()),
            Tab(icon: const Icon(Icons.tune_rounded), text: 'nav.home'.tr()),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAudioTab(settingsProvider),
          _buildGraphicsTab(settingsProvider),
          _buildGameplayTab(settingsProvider),
        ],
      ),
    );
  }

  // ==================== AUDIO TAB ====================

  Widget _buildAudioTab(SettingsProvider provider) {
    final settings = provider.settings;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader('🔊 Volume Controls'),
        _buildVolumeSlider(
          'Master Volume',
          settings.masterVolume,
          (value) => provider.setMasterVolume(value),
          Icons.volume_up_rounded,
        ),
        _buildVolumeSlider(
          'Music Volume',
          settings.musicVolume,
          (value) => provider.setMusicVolume(value),
          Icons.music_note_rounded,
        ),
        _buildVolumeSlider(
          'Sound Effects',
          settings.sfxVolume,
          (value) => provider.setSFXVolume(value),
          Icons.notifications_active_rounded,
        ),
        const SizedBox(height: 24),
        _buildSectionHeader('📳 Haptics'),
        _buildSwitchTile(
          'Vibration',
          'Feel the action with haptic feedback',
          settings.vibrationEnabled,
          (value) => provider.setVibrationEnabled(value),
          Icons.vibration_rounded,
        ),
        const SizedBox(height: 24),
        _buildSectionHeader('🎵 Test Sounds'),
        _buildTestSoundsButtons(provider),
      ],
    );
  }

  // ==================== GRAPHICS TAB ====================

  Widget _buildGraphicsTab(SettingsProvider provider) {
    final settings = provider.settings;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader('🎨 Graphics Quality'),
        _buildQualitySelector(settings, provider),
        const SizedBox(height: 24),
        _buildSectionHeader('⚡ Performance'),
        _buildDropdownTile(
          'FPS Limit',
          'Maximum frames per second',
          settings.fpsLimit.toString(),
          ['30', '60', '120'],
          (value) => provider.setFPSLimit(int.parse(value!)),
          Icons.speed_rounded,
        ),
        const SizedBox(height: 24),
        _buildSectionHeader('✨ Effects'),
        _buildSwitchTile(
          'Animations',
          'Enable smooth animations',
          settings.animationsEnabled,
          (value) => provider.setAnimationsEnabled(value),
          Icons.animation_rounded,
        ),
        _buildSwitchTile(
          'Particle Effects',
          'Enable particle effects',
          settings.particleEffectsEnabled,
          (value) => provider.setParticleEffectsEnabled(value),
          Icons.auto_awesome_rounded,
        ),
        const SizedBox(height: 24),
        _buildSectionHeader('🎨 Theme'),
        _buildThemeSelector(settings, provider),
      ],
    );
  }

  // ==================== GAMEPLAY TAB ====================

  Widget _buildGameplayTab(SettingsProvider provider) {
    final settings = provider.settings;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader('🎮 Difficulty'),
        _buildDifficultySelector(settings, provider),
        const SizedBox(height: 24),
        _buildSectionHeader('💾 Auto Features'),
        _buildSwitchTile(
          'Auto-Save',
          'Automatically save progress',
          settings.autoSave,
          (value) => provider.setAutoSave(value),
          Icons.save_rounded,
        ),
        _buildSwitchTile(
          'Tutorial Hints',
          'Show helpful hints for beginners',
          settings.tutorialHints,
          (value) => provider.setTutorialHints(value),
          Icons.lightbulb_outline_rounded,
        ),
        const SizedBox(height: 24),
        _buildSectionHeader('⚡ Controls'),
        _buildSwitchTile(
          'Quick Actions',
          'Enable quick action shortcuts',
          settings.quickActions,
          (value) => provider.setQuickActions(value),
          Icons.bolt_rounded,
        ),
        _buildSwitchTile(
          'Haptic Feedback',
          'Feel button presses',
          settings.hapticFeedback,
          (value) => provider.setHapticFeedback(value),
          Icons.touch_app_rounded,
        ),
        const SizedBox(height: 24),
        _buildSectionHeader('🌍 Language'),
        _buildLanguageSelector(context),
      ],
    );
  }

  // ==================== UI COMPONENTS ====================

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: GoogleFonts.orbitron(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppTheme.accentColor,
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.1, end: 0);
  }

  Widget _buildVolumeSlider(
    String label,
    double value,
    Function(double) onChanged,
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.primaryColor, size: 20),
              const SizedBox(width: 12),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${(value * 100).round()}%',
                  style: GoogleFonts.orbitron(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: AppTheme.primaryColor,
              inactiveTrackColor: Colors.white.withOpacity(0.1),
              thumbColor: AppTheme.primaryColor,
              overlayColor: AppTheme.primaryColor.withOpacity(0.2),
              trackHeight: 6,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            ),
            child: Slider(
              value: value,
              onChanged: (newValue) {
                onChanged(newValue);
                // Play haptic on drag
                Provider.of<SettingsProvider>(context, listen: false)
                    .playHaptic(HapticType.selection);
              },
              min: 0.0,
              max: 1.0,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.primaryColor),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.white54,
          ),
        ),
        trailing: Switch(
          value: value,
          onChanged: (newValue) {
            onChanged(newValue);
            Provider.of<SettingsProvider>(context, listen: false)
                .playHaptic(HapticType.light);
          },
          activeColor: AppTheme.primaryColor,
        ),
      ),
    ).animate().fadeIn(delay: 150.ms).slideX(begin: 0.1, end: 0);
  }

  Widget _buildDropdownTile(
    String title,
    String subtitle,
    String value,
    List<String> options,
    Function(String?) onChanged,
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryColor),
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
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
          DropdownButton<String>(
            value: value,
            dropdownColor: AppTheme.surfaceColor,
            underline: const SizedBox(),
            items: options.map((opt) {
              return DropdownMenuItem(
                value: opt,
                child: Text(
                  opt,
                  style: GoogleFonts.poppins(color: Colors.white),
                ),
              );
            }).toList(),
            onChanged: (newValue) {
              onChanged(newValue);
              Provider.of<SettingsProvider>(context, listen: false)
                  .playHaptic(HapticType.selection);
            },
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1));
  }

  Widget _buildQualitySelector(UserSettings settings, SettingsProvider provider) {
    return Row(
      children: GraphicsQuality.values.map((quality) {
        final isSelected = settings.graphicsQuality == quality;
        return Expanded(
          child: GestureDetector(
            onTap: () {
              provider.setGraphicsQuality(quality);
              provider.playHaptic(HapticType.medium);
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primaryColor : AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppTheme.primaryColor : Colors.white.withOpacity(0.1),
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    quality.displayName,
                    style: GoogleFonts.orbitron(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.black : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    quality.description,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: isSelected ? Colors.black87 : Colors.white54,
                    ),
                  ),
                ],
              ),
            ),
          ).animate(target: isSelected ? 1 : 0).scale(end: const Offset(1.05, 1.05)),
        );
      }).toList(),
    );
  }

  Widget _buildThemeSelector(UserSettings settings, SettingsProvider provider) {
    return Row(
      children: [
        _buildThemeOption(
          'Dark',
          Icons.dark_mode_rounded,
          settings.theme == ThemeMode.dark,
          () {
            provider.setTheme(ThemeMode.dark);
            provider.playHaptic(HapticType.medium);
          },
        ),
        const SizedBox(width: 12),
        _buildThemeOption(
          'Light',
          Icons.light_mode_rounded,
          settings.theme == ThemeMode.light,
          () {
            provider.setTheme(ThemeMode.light);
            provider.playHaptic(HapticType.medium);
          },
        ),
      ],
    );
  }

  Widget _buildThemeOption(String label, IconData icon, bool isSelected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryColor : AppTheme.surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppTheme.primaryColor : Colors.white.withOpacity(0.1),
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? Colors.black : Colors.white, size: 32),
              const SizedBox(height: 8),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.black : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ).animate(target: isSelected ? 1 : 0).scale(end: const Offset(1.05, 1.05)),
    );
  }

  Widget _buildDifficultySelector(UserSettings settings, SettingsProvider provider) {
    return Row(
      children: Difficulty.values.map((difficulty) {
        final isSelected = settings.difficultyPreference == difficulty;
        return Expanded(
          child: GestureDetector(
            onTap: () {
              provider.setDifficultyPreference(difficulty);
              provider.playHaptic(HapticType.medium);
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.accentColor : AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppTheme.accentColor : Colors.white.withOpacity(0.1),
                  width: 2,
                ),
              ),
              child: Text(
                difficulty.displayName,
                textAlign: TextAlign.center,
                style: GoogleFonts.orbitron(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.black : Colors.white,
                ),
              ),
            ),
          ).animate(target: isSelected ? 1 : 0).scale(end: const Offset(1.05, 1.05)),
        );
      }).toList(),
    );
  }

  Widget _buildTestSoundsButtons(SettingsProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => provider.playSFX(SoundEffect.tap),
                  icon: const Icon(Icons.touch_app, size: 20),
                  label: const Text('Tap'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.black,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => provider.playSFX(SoundEffect.success),
                  icon: const Icon(Icons.check_circle, size: 20),
                  label: const Text('Success'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.successColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => provider.playSFX(SoundEffect.error),
                  icon: const Icon(Icons.error, size: 20),
                  label: const Text('Error'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.errorColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => provider.playSFX(SoundEffect.win),
                  icon: const Icon(Icons.emoji_events, size: 20),
                  label: const Text('Win'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 🌍 Language Selector
  Widget _buildLanguageSelector(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.language, color: AppTheme.accentColor, size: 20),
              const SizedBox(width: 8),
              Text(
                'Current: ${context.locale.languageCode.toUpperCase()}',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _showLanguageDialog(context),
                icon: const Icon(Icons.change_circle, size: 18),
                label: const Text('Change'),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Select your preferred language for the app interface',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.white54,
            ),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.language, color: AppTheme.primaryColor),
            const SizedBox(width: 12),
            Text(
              'Select Language',
              style: GoogleFonts.orbitron(color: Colors.white),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: const LanguageSelector(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Close',
              style: TextStyle(color: AppTheme.primaryColor),
            ),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(BuildContext context, SettingsProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Reset Settings?',
          style: GoogleFonts.orbitron(color: Colors.white),
        ),
        content: Text(
          'This will reset all settings to default values.',
          style: GoogleFonts.poppins(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await provider.resetToDefaults();
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('✅ Settings reset to defaults')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}


