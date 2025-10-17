import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_settings.dart';
import 'network_service.dart';
import '../core/constants/api_constants.dart';

/// 🎮 Settings Service - Local Storage + Backend Sync
class SettingsService {
  static final SettingsService _instance = SettingsService._internal();
  factory SettingsService() => _instance;
  SettingsService._internal();

  static const String _settingsKey = 'user_settings';

  final NetworkService _networkService = NetworkService.instance; // ✅ Fixed: use singleton instance
  SharedPreferences? _prefs;
  UserSettings _currentSettings = UserSettings.defaults;

  /// Get current settings
  UserSettings get currentSettings => _currentSettings;

  /// Initialize service and load settings
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    
    // ✅ BACKEND READY: Try to load from backend first, fallback to local
    await loadSettingsFromBackend();
  }

  /// Load settings from backend (with local fallback)
  /// ✅ Backend API: GET /api/settings
  Future<UserSettings> loadSettingsFromBackend() async {
    try {
      // ✅ Check if user is logged in BEFORE calling backend
      final token = await _networkService.getAuthToken();
      
      if (token == null || token.isEmpty) {
        debugPrint('ℹ️ No token found - loading from local storage only');
        return await _loadFromLocalStorage();
      }
      
      // Try to load from backend (only if logged in)
      debugPrint('🔄 Loading settings from backend...');
      
      final response = await _networkService.get(ApiConstants.settingsGet);
      
      if (response.statusCode == 200) {
        _currentSettings = UserSettings.fromJson(response.data);
        
        // Save to local storage as cache
        await _saveToLocalStorage(_currentSettings);
        
        debugPrint('✅ Settings loaded from backend');
        return _currentSettings;
      } else if (response.statusCode == 401) {
        // ✅ FIX: Handle token expired specifically
        debugPrint('⚠️ Token expired (401) - using local settings');
        throw Exception('Unauthorized');
      } else {
        throw Exception('Backend returned ${response.statusCode}');
      }
    } catch (e) {
      // Check if it's a 401 error
      if (e.toString().contains('401') || e.toString().contains('Unauthorized')) {
        debugPrint('⚠️ Token expired - Please re-login to sync settings');
      } else {
        debugPrint('⚠️ Failed to load from backend: $e');
      }
      
      // Fallback to local storage
      return await _loadFromLocalStorage();
    }
  }
  
  /// Load settings from local storage (fallback)
  Future<UserSettings> _loadFromLocalStorage() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      
      final String? settingsJson = _prefs!.getString(_settingsKey);
      
      if (settingsJson != null) {
        final Map<String, dynamic> json = jsonDecode(settingsJson);
        _currentSettings = UserSettings.fromJson(json);
        debugPrint('✅ Settings loaded from local storage');
      } else {
        _currentSettings = UserSettings.defaults;
        debugPrint('ℹ️ Using default settings');
      }
      
      return _currentSettings;
    } catch (e) {
      debugPrint('❌ Error loading local settings: $e');
      _currentSettings = UserSettings.defaults;
      return _currentSettings;
    }
  }
  
  /// Save to local storage (cache)
  Future<void> _saveToLocalStorage(UserSettings settings) async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      final String settingsJson = jsonEncode(settings.toJson());
      await _prefs!.setString(_settingsKey, settingsJson);
    } catch (e) {
      debugPrint('⚠️ Failed to save to local storage: $e');
    }
  }

  /// Save settings to backend and local storage
  /// ✅ Backend API: PUT /api/settings
  Future<void> saveSettings(UserSettings settings) async {
    try {
      _currentSettings = settings;
      
      // Save to local storage first (instant feedback)
      await _saveToLocalStorage(settings);
      debugPrint('✅ Settings saved to local storage');
      
      // Sync to backend in background
      _syncToBackendSilently(settings);
    } catch (e) {
      debugPrint('❌ Error saving settings: $e');
      rethrow;
    }
  }
  
  /// Sync settings to backend (silent, doesn't throw)
  Future<void> _syncToBackendSilently(UserSettings settings) async {
    try {
      // ✅ Check if user is logged in BEFORE syncing
      final token = await _networkService.getAuthToken();
      
      if (token == null || token.isEmpty) {
        debugPrint('ℹ️ No token - skipping backend sync (local only)');
        return;
      }
      
      debugPrint('🔄 Syncing settings to backend...');
      
      final response = await _networkService.put(
        ApiConstants.settingsUpdate,
        data: settings.toJson(),
      );
      
      if (response.statusCode == 200) {
        debugPrint('✅ Settings synced to backend');
      } else {
        debugPrint('⚠️ Failed to sync: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('⚠️ Background sync failed: $e');
      // Don't throw - local settings still saved
    }
  }

  /// Update specific setting
  Future<void> updateSetting<T>(T value, UserSettings Function(UserSettings, T) updater) async {
    final updatedSettings = updater(_currentSettings, value);
    await saveSettings(updatedSettings);
  }

  /// Reset settings to defaults (calls backend API)
  /// ✅ Backend API: POST /api/settings/reset
  Future<void> resetToDefaults() async {
    try {
      debugPrint('🔄 Resetting settings to defaults...');
      
      // ✅ Check if user is logged in
      final token = await _networkService.getAuthToken();
      
      if (token == null || token.isEmpty) {
        debugPrint('ℹ️ No token - resetting locally only');
        _currentSettings = UserSettings.defaults;
        await _saveToLocalStorage(_currentSettings);
        debugPrint('✅ Settings reset to defaults (local only)');
        return;
      }
      
      // Call backend reset API (only if logged in)
      final response = await _networkService.post(ApiConstants.settingsReset);
      
      if (response.statusCode == 200) {
        // Backend returns default settings
        _currentSettings = UserSettings.fromJson(response.data);
        
        // Save to local storage
        await _saveToLocalStorage(_currentSettings);
        
        debugPrint('✅ Settings reset to defaults (from backend)');
      } else {
        throw Exception('Backend returned ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('⚠️ Failed to reset via backend: $e');
      
      // Fallback: reset locally
      _currentSettings = UserSettings.defaults;
      await _saveToLocalStorage(_currentSettings);
      debugPrint('✅ Settings reset to defaults (local only)');
    }
  }

  /// Export settings as JSON string (for backup)
  String exportSettings() {
    return jsonEncode(_currentSettings.toJson());
  }

  /// Import settings from JSON string (for restore)
  Future<void> importSettings(String settingsJson) async {
    try {
      final Map<String, dynamic> json = jsonDecode(settingsJson);
      final settings = UserSettings.fromJson(json);
      await saveSettings(settings);
      debugPrint('✅ Settings imported successfully');
    } catch (e) {
      debugPrint('❌ Error importing settings: $e');
      rethrow;
    }
  }

  /// Clear all settings (logout scenario)
  Future<void> clearSettings() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      await _prefs!.remove(_settingsKey);
      _currentSettings = UserSettings.defaults;
      debugPrint('🗑️ Settings cleared');
    } catch (e) {
      debugPrint('❌ Error clearing settings: $e');
    }
  }
}

