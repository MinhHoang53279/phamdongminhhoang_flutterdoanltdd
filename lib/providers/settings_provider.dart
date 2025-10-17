import 'package:flutter/material.dart';
import '../models/user_settings.dart';
import '../services/settings_service.dart';
import '../services/audio_service.dart';

/// 🎮 Settings Provider - State management for app settings
class SettingsProvider extends ChangeNotifier {
  final SettingsService _settingsService = SettingsService();
  final AudioService _audioService = AudioService();

  UserSettings _settings = UserSettings.defaults;
  bool _isLoading = false;
  bool _isSyncing = false;

  UserSettings get settings => _settings;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;

  /// Initialize provider
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Initialize services
      await _settingsService.initialize();
      await _audioService.initialize();

      // Load settings
      _settings = _settingsService.currentSettings;

      // Apply settings to audio service
      _audioService.applySettings(_settings);

      debugPrint('✅ SettingsProvider initialized');
    } catch (e) {
      debugPrint('❌ Error initializing SettingsProvider: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ==================== AUDIO SETTINGS ====================

  Future<void> setMasterVolume(double volume) async {
    _settings = _settings.copyWith(masterVolume: volume);
    _audioService.updateVolumes(master: volume);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setMusicVolume(double volume) async {
    _settings = _settings.copyWith(musicVolume: volume);
    _audioService.updateVolumes(music: volume);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setSFXVolume(double volume) async {
    _settings = _settings.copyWith(sfxVolume: volume);
    _audioService.updateVolumes(sfx: volume);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setVibrationEnabled(bool enabled) async {
    _settings = _settings.copyWith(vibrationEnabled: enabled);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  // ==================== GRAPHICS SETTINGS ====================

  Future<void> setGraphicsQuality(GraphicsQuality quality) async {
    _settings = _settings.copyWith(graphicsQuality: quality);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setFPSLimit(int fps) async {
    _settings = _settings.copyWith(fpsLimit: fps);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setAnimationsEnabled(bool enabled) async {
    _settings = _settings.copyWith(animationsEnabled: enabled);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setParticleEffectsEnabled(bool enabled) async {
    _settings = _settings.copyWith(particleEffectsEnabled: enabled);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  // ==================== GAMEPLAY SETTINGS ====================

  Future<void> setDifficultyPreference(Difficulty difficulty) async {
    _settings = _settings.copyWith(difficultyPreference: difficulty);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setAutoSave(bool enabled) async {
    _settings = _settings.copyWith(autoSave: enabled);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setTutorialHints(bool enabled) async {
    _settings = _settings.copyWith(tutorialHints: enabled);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setQuickActions(bool enabled) async {
    _settings = _settings.copyWith(quickActions: enabled);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setHapticFeedback(bool enabled) async {
    _settings = _settings.copyWith(hapticFeedback: enabled);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  // ==================== DISPLAY SETTINGS ====================

  Future<void> setTheme(ThemeMode theme) async {
    _settings = _settings.copyWith(theme: theme);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setLanguage(String language) async {
    _settings = _settings.copyWith(language: language);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  /// 🌍 Update language (for language selector)
  Future<void> updateLanguage(String languageCode) async {
    try {
      debugPrint('[SettingsProvider] Updating language to: $languageCode');
      final updatedSettings = _settings.copyWith(language: languageCode);
      await _settingsService.saveSettings(updatedSettings);
      _settings = updatedSettings;
      notifyListeners();
      debugPrint('[SettingsProvider] ✅ Language updated to: $languageCode');
    } catch (e) {
      debugPrint('[SettingsProvider] ❌ Failed to update language: $e');
      rethrow;
    }
  }

  Future<void> setFontSize(FontSize fontSize) async {
    _settings = _settings.copyWith(fontSize: fontSize);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setColorBlindMode(bool enabled) async {
    _settings = _settings.copyWith(colorBlindMode: enabled);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  // ==================== NOTIFICATIONS ====================

  Future<void> setPushNotifications(bool enabled) async {
    _settings = _settings.copyWith(pushNotifications: enabled);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setGameInvites(bool enabled) async {
    _settings = _settings.copyWith(gameInvites: enabled);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setFriendRequests(bool enabled) async {
    _settings = _settings.copyWith(friendRequests: enabled);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setLeaderboardUpdates(bool enabled) async {
    _settings = _settings.copyWith(leaderboardUpdates: enabled);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  // ==================== PRIVACY SETTINGS ====================

  Future<void> setShowOnlineStatus(bool enabled) async {
    _settings = _settings.copyWith(showOnlineStatus: enabled);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setProfileVisibility(ProfileVisibility visibility) async {
    _settings = _settings.copyWith(profileVisibility: visibility);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setShowActivity(bool enabled) async {
    _settings = _settings.copyWith(showActivity: enabled);
    await _settingsService.saveSettings(_settings);
    notifyListeners();
  }

  // ==================== SYNC & RESET ====================

  /// Manual sync: Reload settings from backend
  /// ✅ Backend API: GET /api/settings
  Future<bool> syncWithBackend() async {
    _isSyncing = true;
    notifyListeners();

    try {
      await _settingsService.loadSettingsFromBackend();
      _settings = _settingsService.currentSettings;
      _audioService.applySettings(_settings);
      debugPrint('✅ Settings synced with backend');
      return true;
    } catch (e) {
      debugPrint('❌ Failed to sync with backend: $e');
      return false;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> resetToDefaults() async {
    await _settingsService.resetToDefaults();
    _settings = _settingsService.currentSettings;
    _audioService.applySettings(_settings);
    notifyListeners();
    debugPrint('🔄 Settings reset to defaults');
  }

  // ==================== AUDIO CONTROL ====================

  Future<void> playMusic(MusicTrack track) async {
    await _audioService.playMusic(track);
  }

  Future<void> playSFX(SoundEffect sfx) async {
    await _audioService.playSFX(sfx);
  }

  Future<void> playHaptic(HapticType type) async {
    if (_settings.hapticFeedback) {
      await _audioService.playHaptic(type);
    }
  }

  Future<void> pauseMusic() async {
    await _audioService.pauseMusic();
  }

  Future<void> resumeMusic() async {
    await _audioService.resumeMusic();
  }

  Future<void> stopMusic() async {
    await _audioService.stopMusic();
  }
}

