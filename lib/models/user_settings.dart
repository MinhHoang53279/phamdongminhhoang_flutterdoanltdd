import 'package:flutter/material.dart';

/// 🎮 User Settings Model - All app configurations
class UserSettings {
  // 🔊 AUDIO SETTINGS
  final double masterVolume;
  final double musicVolume;
  final double sfxVolume;
  final bool vibrationEnabled;

  // 🎨 GRAPHICS SETTINGS
  final GraphicsQuality graphicsQuality;
  final int fpsLimit;
  final bool animationsEnabled;
  final bool particleEffectsEnabled;

  // 🎮 GAMEPLAY SETTINGS
  final Difficulty difficultyPreference;
  final bool autoSave;
  final bool tutorialHints;
  final bool quickActions;
  final bool hapticFeedback;

  // 📱 DISPLAY SETTINGS
  final ThemeMode theme;
  final String language;
  final FontSize fontSize;
  final bool colorBlindMode;

  // 🔔 NOTIFICATIONS
  final bool pushNotifications;
  final bool gameInvites;
  final bool friendRequests;
  final bool leaderboardUpdates;

  // 🔒 PRIVACY SETTINGS
  final bool showOnlineStatus;
  final ProfileVisibility profileVisibility;
  final bool showActivity;

  // 📅 METADATA
  final DateTime? lastSyncedAt;

  const UserSettings({
    // Audio defaults
    this.masterVolume = 1.0,
    this.musicVolume = 0.7,
    this.sfxVolume = 0.8,
    this.vibrationEnabled = true,
    
    // Graphics defaults
    this.graphicsQuality = GraphicsQuality.high,
    this.fpsLimit = 60,
    this.animationsEnabled = true,
    this.particleEffectsEnabled = true,
    
    // Gameplay defaults
    this.difficultyPreference = Difficulty.medium,
    this.autoSave = true,
    this.tutorialHints = true,
    this.quickActions = true,
    this.hapticFeedback = true,
    
    // Display defaults
    this.theme = ThemeMode.dark,
    this.language = 'en',
    this.fontSize = FontSize.medium,
    this.colorBlindMode = false,
    
    // Notifications defaults
    this.pushNotifications = true,
    this.gameInvites = true,
    this.friendRequests = true,
    this.leaderboardUpdates = true,
    
    // Privacy defaults
    this.showOnlineStatus = true,
    this.profileVisibility = ProfileVisibility.friends,
    this.showActivity = true,
    
    // Metadata
    this.lastSyncedAt,
  });

  /// Create from JSON (from backend or local storage)
  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      // Audio
      masterVolume: (json['masterVolume'] as num?)?.toDouble() ?? 1.0,
      musicVolume: (json['musicVolume'] as num?)?.toDouble() ?? 0.7,
      sfxVolume: (json['sfxVolume'] as num?)?.toDouble() ?? 0.8,
      vibrationEnabled: json['vibrationEnabled'] as bool? ?? true,
      
      // Graphics - Parse both lowercase (from frontend) and capitalized (from backend)
      graphicsQuality: GraphicsQuality.values.firstWhere(
        (e) => e.name.toLowerCase() == (json['graphicsQuality'] as String?)?.toLowerCase(),
        orElse: () => GraphicsQuality.high,
      ),
      fpsLimit: json['fpsLimit'] as int? ?? 60,
      animationsEnabled: json['animationsEnabled'] as bool? ?? true,
      particleEffectsEnabled: json['particleEffectsEnabled'] as bool? ?? true,
      
      // Gameplay
      difficultyPreference: Difficulty.values.firstWhere(
        (e) => e.name == json['difficultyPreference'],
        orElse: () => Difficulty.medium,
      ),
      autoSave: json['autoSave'] as bool? ?? true,
      tutorialHints: json['tutorialHints'] as bool? ?? true,
      quickActions: json['quickActions'] as bool? ?? true,
      hapticFeedback: json['hapticFeedback'] as bool? ?? true,
      
      // Display
      theme: ThemeMode.values.firstWhere(
        (e) => e.name == json['theme'],
        orElse: () => ThemeMode.dark,
      ),
      language: json['language'] as String? ?? 'en',
      fontSize: FontSize.values.firstWhere(
        (e) => e.name == json['fontSize'],
        orElse: () => FontSize.medium,
      ),
      colorBlindMode: json['colorBlindMode'] as bool? ?? false,
      
      // Notifications
      pushNotifications: json['pushNotifications'] as bool? ?? true,
      gameInvites: json['gameInvites'] as bool? ?? true,
      friendRequests: json['friendRequests'] as bool? ?? true,
      leaderboardUpdates: json['leaderboardUpdates'] as bool? ?? true,
      
      // Privacy
      showOnlineStatus: json['showOnlineStatus'] as bool? ?? true,
      profileVisibility: ProfileVisibility.values.firstWhere(
        (e) => e.name == json['profileVisibility'],
        orElse: () => ProfileVisibility.friends,
      ),
      showActivity: json['showActivity'] as bool? ?? true,
      
      // Metadata
      lastSyncedAt: json['lastSyncedAt'] != null
          ? DateTime.parse(json['lastSyncedAt'] as String)
          : null,
    );
  }

  /// Convert to JSON (for backend or local storage)
  Map<String, dynamic> toJson() {
    return {
      // Audio
      'masterVolume': masterVolume,
      'musicVolume': musicVolume,
      'sfxVolume': sfxVolume,
      'vibrationEnabled': vibrationEnabled,
      
      // Graphics - Send capitalized for backend compatibility
      'graphicsQuality': graphicsQuality.displayName,
      'fpsLimit': fpsLimit,
      'animationsEnabled': animationsEnabled,
      'particleEffectsEnabled': particleEffectsEnabled,
      
      // Gameplay
      'difficultyPreference': difficultyPreference.name,
      'autoSave': autoSave,
      'tutorialHints': tutorialHints,
      'quickActions': quickActions,
      'hapticFeedback': hapticFeedback,
      
      // Display
      'theme': theme.name,
      'language': language,
      'fontSize': fontSize.name,
      'colorBlindMode': colorBlindMode,
      
      // Notifications
      'pushNotifications': pushNotifications,
      'gameInvites': gameInvites,
      'friendRequests': friendRequests,
      'leaderboardUpdates': leaderboardUpdates,
      
      // Privacy
      'showOnlineStatus': showOnlineStatus,
      'profileVisibility': profileVisibility.name,
      'showActivity': showActivity,
      
      // Metadata
      'lastSyncedAt': lastSyncedAt?.toIso8601String(),
    };
  }

  /// Copy with modifications
  UserSettings copyWith({
    double? masterVolume,
    double? musicVolume,
    double? sfxVolume,
    bool? vibrationEnabled,
    GraphicsQuality? graphicsQuality,
    int? fpsLimit,
    bool? animationsEnabled,
    bool? particleEffectsEnabled,
    Difficulty? difficultyPreference,
    bool? autoSave,
    bool? tutorialHints,
    bool? quickActions,
    bool? hapticFeedback,
    ThemeMode? theme,
    String? language,
    FontSize? fontSize,
    bool? colorBlindMode,
    bool? pushNotifications,
    bool? gameInvites,
    bool? friendRequests,
    bool? leaderboardUpdates,
    bool? showOnlineStatus,
    ProfileVisibility? profileVisibility,
    bool? showActivity,
    DateTime? lastSyncedAt,
  }) {
    return UserSettings(
      masterVolume: masterVolume ?? this.masterVolume,
      musicVolume: musicVolume ?? this.musicVolume,
      sfxVolume: sfxVolume ?? this.sfxVolume,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      graphicsQuality: graphicsQuality ?? this.graphicsQuality,
      fpsLimit: fpsLimit ?? this.fpsLimit,
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
      particleEffectsEnabled: particleEffectsEnabled ?? this.particleEffectsEnabled,
      difficultyPreference: difficultyPreference ?? this.difficultyPreference,
      autoSave: autoSave ?? this.autoSave,
      tutorialHints: tutorialHints ?? this.tutorialHints,
      quickActions: quickActions ?? this.quickActions,
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
      theme: theme ?? this.theme,
      language: language ?? this.language,
      fontSize: fontSize ?? this.fontSize,
      colorBlindMode: colorBlindMode ?? this.colorBlindMode,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      gameInvites: gameInvites ?? this.gameInvites,
      friendRequests: friendRequests ?? this.friendRequests,
      leaderboardUpdates: leaderboardUpdates ?? this.leaderboardUpdates,
      showOnlineStatus: showOnlineStatus ?? this.showOnlineStatus,
      profileVisibility: profileVisibility ?? this.profileVisibility,
      showActivity: showActivity ?? this.showActivity,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  /// Reset to default settings
  static UserSettings get defaults => const UserSettings();
}

// 🎨 ENUMS

enum GraphicsQuality {
  low,
  medium,
  high,
  ultra;

  String get displayName {
    switch (this) {
      case GraphicsQuality.low:
        return 'Low';
      case GraphicsQuality.medium:
        return 'Medium';
      case GraphicsQuality.high:
        return 'High';
      case GraphicsQuality.ultra:
        return 'Ultra';
    }
  }

  String get description {
    switch (this) {
      case GraphicsQuality.low:
        return 'Best performance, minimal effects';
      case GraphicsQuality.medium:
        return 'Balanced quality and performance';
      case GraphicsQuality.high:
        return 'Best visuals, may affect battery';
      case GraphicsQuality.ultra:
        return 'Maximum quality, highest battery usage';
    }
  }
}

enum Difficulty {
  easy,
  medium,
  hard;

  String get displayName {
    switch (this) {
      case Difficulty.easy:
        return 'Easy';
      case Difficulty.medium:
        return 'Medium';
      case Difficulty.hard:
        return 'Hard';
    }
  }
}

enum FontSize {
  small,
  medium,
  large;

  String get displayName {
    switch (this) {
      case FontSize.small:
        return 'Small';
      case FontSize.medium:
        return 'Medium';
      case FontSize.large:
        return 'Large';
    }
  }

  double get scaleFactor {
    switch (this) {
      case FontSize.small:
        return 0.9;
      case FontSize.medium:
        return 1.0;
      case FontSize.large:
        return 1.1;
    }
  }
}

enum ProfileVisibility {
  public,
  friends,
  private;

  String get displayName {
    switch (this) {
      case ProfileVisibility.public:
        return 'Public';
      case ProfileVisibility.friends:
        return 'Friends Only';
      case ProfileVisibility.private:
        return 'Private';
    }
  }

  String get description {
    switch (this) {
      case ProfileVisibility.public:
        return 'Everyone can see your profile';
      case ProfileVisibility.friends:
        return 'Only friends can see your profile';
      case ProfileVisibility.private:
        return 'Nobody can see your profile';
    }
  }
}






