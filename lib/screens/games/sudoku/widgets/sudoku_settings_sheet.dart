import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/settings_provider.dart';
import '../../../../services/audio_service.dart';

/// 🎮 Sudoku Game Settings Sheet
class SudokuSettingsSheet extends StatelessWidget {
  const SudokuSettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Title
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.settings, color: Colors.purple.shade700),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Game Settings',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        'Customize your Sudoku experience',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          
          const Divider(height: 1),
          
          // Settings list
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('🔊 Audio & Feedback'),
                  _buildAudioSettings(context),
                  
                  const SizedBox(height: 24),
                  _buildSectionTitle('🎮 Gameplay'),
                  _buildGameplaySettings(context),
                  
                  const SizedBox(height: 24),
                  _buildSectionTitle('⚙️ General'),
                  _buildGeneralSettings(context),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.purple.shade700,
        ),
      ),
    );
  }

  Widget _buildAudioSettings(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) => Column(
        children: [
          _buildSettingTile(
            icon: Icons.volume_up,
            title: 'Sound Effects',
            subtitle: 'Play sounds during gameplay',
            trailing: Switch(
              value: settings.settings.sfxVolume > 0,
              onChanged: (value) {
                settings.setSFXVolume(value ? 0.8 : 0.0);
                settings.playHaptic(HapticType.light);
              },
              activeColor: Colors.purple.shade400,
            ),
          ),
          
          _buildSettingTile(
            icon: Icons.vibration,
            title: 'Haptic Feedback',
            subtitle: 'Vibrate on interactions',
            trailing: Switch(
              value: settings.settings.hapticFeedback,
              onChanged: (value) {
                settings.setHapticFeedback(value);
                if (value) settings.playHaptic(HapticType.medium);
              },
              activeColor: Colors.purple.shade400,
            ),
          ),
          
          // Volume slider
          if (settings.settings.sfxVolume > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Volume',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.purple.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${(settings.settings.sfxVolume * 100).toInt()}%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: Colors.purple.shade400,
                      inactiveTrackColor: Colors.purple.shade100,
                      thumbColor: Colors.purple.shade600,
                      overlayColor: Colors.purple.withValues(alpha: 0.2),
                      trackHeight: 4,
                    ),
                    child: Slider(
                      value: settings.settings.sfxVolume,
                      onChanged: (value) {
                        settings.setSFXVolume(value);
                        if (value > 0) {
                          settings.playHaptic(HapticType.light);
                        }
                      },
                      onChangeEnd: (value) {
                        if (value > 0) {
                          settings.playSFX(SoundEffect.tap);
                        }
                      },
                      min: 0.0,
                      max: 1.0,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGameplaySettings(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) => Column(
        children: [
          _buildSettingTile(
            icon: Icons.save,
            title: 'Auto Save',
            subtitle: 'Automatically save game progress',
            trailing: Switch(
              value: settings.settings.autoSave,
              onChanged: (value) {
                settings.setAutoSave(value);
                settings.playHaptic(HapticType.light);
              },
              activeColor: Colors.blue.shade400,
            ),
          ),
          
          _buildSettingTile(
            icon: Icons.lightbulb_outline,
            title: 'Tutorial Hints',
            subtitle: 'Show helpful hints for beginners',
            trailing: Switch(
              value: settings.settings.tutorialHints,
              onChanged: (value) {
                settings.setTutorialHints(value);
                settings.playHaptic(HapticType.light);
              },
              activeColor: Colors.blue.shade400,
            ),
          ),
          
          _buildSettingTile(
            icon: Icons.flash_on,
            title: 'Quick Actions',
            subtitle: 'Enable swipe gestures & shortcuts',
            trailing: Switch(
              value: settings.settings.quickActions,
              onChanged: (value) {
                settings.setQuickActions(value);
                settings.playHaptic(HapticType.light);
              },
              activeColor: Colors.blue.shade400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGeneralSettings(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) => Column(
        children: [
          _buildSettingTile(
            icon: Icons.animation,
            title: 'Animations',
            subtitle: 'Enable visual effects',
            trailing: Switch(
              value: settings.settings.animationsEnabled,
              onChanged: (value) {
                settings.setAnimationsEnabled(value);
                settings.playHaptic(HapticType.light);
              },
              activeColor: Colors.teal.shade400,
            ),
          ),
          
          _buildSettingTile(
            icon: Icons.stars,
            title: 'Particle Effects',
            subtitle: 'Show confetti & particles',
            trailing: Switch(
              value: settings.settings.particleEffectsEnabled,
              onChanged: (value) {
                settings.setParticleEffectsEnabled(value);
                settings.playHaptic(HapticType.light);
              },
              activeColor: Colors.teal.shade400,
            ),
          ),
          
          const Divider(height: 32),
          
          // Reset to defaults button
          _buildActionButton(
            context: context,
            icon: Icons.restore,
            label: 'Reset to Defaults',
            color: Colors.orange.shade600,
            onTap: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Reset Settings?'),
                  content: const Text('This will reset all settings to default values.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.orange,
                      ),
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              );
              
              if (confirmed == true && context.mounted) {
                await context.read<SettingsProvider>().resetToDefaults();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('✅ Settings reset to defaults')),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.purple.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.purple.shade700, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        trailing: trailing,
      ),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
