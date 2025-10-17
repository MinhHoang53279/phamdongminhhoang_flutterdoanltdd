import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../core/config/environment.dart';
import '../models/language_option.dart';

/// 🌍 Language Service - Handle multi-language API calls
class LanguageService {
  static final LanguageService _instance = LanguageService._internal();
  factory LanguageService() => _instance;
  LanguageService._internal();

  final String _baseUrl = Environment.apiBaseUrl;

  List<LanguageOption>? _cachedLanguages;

  /// Get supported languages from backend
  /// ✅ PUBLIC API - No authentication required
  Future<List<LanguageOption>> getSupportedLanguages() async {
    // Return cached if available
    if (_cachedLanguages != null && _cachedLanguages!.isNotEmpty) {
      debugPrint('[LanguageService] Returning cached languages');
      return _cachedLanguages!;
    }

    try {
      debugPrint('[LanguageService] Fetching supported languages from backend...');
      
      // ✅ Public endpoint - no token needed
      final response = await http.get(
        Uri.parse('$_baseUrl/api/settings/languages'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> json = jsonDecode(response.body);
        _cachedLanguages = json.map((e) => LanguageOption.fromJson(e)).toList();
        
        debugPrint('[LanguageService] ✅ Loaded ${_cachedLanguages!.length} languages');
        return _cachedLanguages!;
      } else {
        debugPrint('[LanguageService] ❌ Failed to load languages: ${response.statusCode}');
        throw Exception('Failed to load languages: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('[LanguageService] ❌ Error loading languages: $e');
      
      // Fallback to hardcoded languages if backend is unavailable
      return _getFallbackLanguages();
    }
  }

  /// Fallback languages if backend is unavailable
  List<LanguageOption> _getFallbackLanguages() {
    debugPrint('[LanguageService] Using fallback languages');
    _cachedLanguages = [
      const LanguageOption(
        code: 'en',
        name: 'English',
        nativeName: 'English',
        flag: '🇺🇸',
        isDefault: true,
      ),
      const LanguageOption(
        code: 'vi',
        name: 'Vietnamese',
        nativeName: 'Tiếng Việt',
        flag: '🇻🇳',
        isDefault: false,
      ),
      const LanguageOption(
        code: 'ja',
        name: 'Japanese',
        nativeName: '日本語',
        flag: '🇯🇵',
        isDefault: false,
      ),
      const LanguageOption(
        code: 'ko',
        name: 'Korean',
        nativeName: '한국어',
        flag: '🇰🇷',
        isDefault: false,
      ),
      const LanguageOption(
        code: 'zh',
        name: 'Chinese',
        nativeName: '中文',
        flag: '🇨🇳',
        isDefault: false,
      ),
    ];
    return _cachedLanguages!;
  }

  /// Get language option by code
  LanguageOption? getLanguageByCode(String code) {
    if (_cachedLanguages == null) return null;
    try {
      return _cachedLanguages!.firstWhere((lang) => lang.code == code);
    } catch (e) {
      return null;
    }
  }

  /// Clear cached languages (force refresh)
  void clearCache() {
    _cachedLanguages = null;
    debugPrint('[LanguageService] Cache cleared');
  }

  /// Validate language code
  bool isLanguageSupported(String code) {
    const supportedCodes = ['en', 'vi', 'ja', 'ko', 'zh'];
    return supportedCodes.contains(code);
  }

  /// Get default language
  LanguageOption getDefaultLanguage() {
    if (_cachedLanguages != null) {
      try {
        return _cachedLanguages!.firstWhere((lang) => lang.isDefault);
      } catch (e) {
        // Fallback to English
      }
    }
    return const LanguageOption(
      code: 'en',
      name: 'English',
      nativeName: 'English',
      flag: '🇺🇸',
      isDefault: true,
    );
  }
}

