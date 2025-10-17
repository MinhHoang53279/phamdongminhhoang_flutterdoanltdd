import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import '../models/user_settings.dart';

/// 🎵 Audio Service - Background Music + Sound Effects
class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  // Audio players
  final AudioPlayer _musicPlayer = AudioPlayer();
  final List<AudioPlayer> _sfxPlayers = [];
  static const int _maxSfxPlayers = 5; // Pool of SFX players for simultaneous sounds

  // State
  String? _currentMusicTrack;
  bool _isMusicPlaying = false;
  bool _isMusicPaused = false;
  
  // Volume levels (0.0 to 1.0)
  double _masterVolume = 1.0;
  double _musicVolume = 0.7;
  double _sfxVolume = 0.8;

  /// Initialize audio service
  Future<void> initialize() async {
    // Configure music player
    _musicPlayer.setReleaseMode(ReleaseMode.loop);
    
    // Create SFX player pool
    for (int i = 0; i < _maxSfxPlayers; i++) {
      final player = AudioPlayer();
      player.setReleaseMode(ReleaseMode.stop);
      _sfxPlayers.add(player);
    }
    
    _audioLog('✅ Audio service initialized');
  }

  /// Update volumes from settings
  void updateVolumes({
    double? master,
    double? music,
    double? sfx,
  }) {
    if (master != null) {
      _masterVolume = master.clamp(0.0, 1.0);
    }
    if (music != null) {
      _musicVolume = music.clamp(0.0, 1.0);
      _updateMusicVolume();
    }
    if (sfx != null) {
      _sfxVolume = sfx.clamp(0.0, 1.0);
    }
  }

  /// Apply settings
  void applySettings(UserSettings settings) {
    updateVolumes(
      master: settings.masterVolume,
      music: settings.musicVolume,
      sfx: settings.sfxVolume,
    );
  }

  void _updateMusicVolume() {
    final finalVolume = _masterVolume * _musicVolume;
    _musicPlayer.setVolume(finalVolume);
  }

  double get _finalSfxVolume => _masterVolume * _sfxVolume;

  // ==================== MUSIC ====================

  /// Play background music
  Future<void> playMusic(MusicTrack track, {bool fadeIn = true}) async {
    try {
      // Don't replay if same track is already playing
      if (_currentMusicTrack == track.filename && _isMusicPlaying && !_isMusicPaused) {
        return;
      }

      // Stop current music
      if (_isMusicPlaying) {
        await stopMusic(fadeOut: fadeIn);
      }

      // Start new music
      _currentMusicTrack = track.filename;
      
      if (fadeIn) {
        await _musicPlayer.setVolume(0.0);
      }
      
      await _musicPlayer.play(AssetSource(track.path));
      _isMusicPlaying = true;
      _isMusicPaused = false;
      
      if (fadeIn) {
        _fadeInMusic();
      } else {
        _updateMusicVolume();
      }
      
      _audioLog('🎵 Playing music: ${track.name}');
    } catch (e) {
      _audioLog('❌ Error playing music: $e');
    }
  }

  /// Pause music
  Future<void> pauseMusic() async {
    if (_isMusicPlaying && !_isMusicPaused) {
      await _musicPlayer.pause();
      _isMusicPaused = true;
      _audioLog('⏸️ Music paused');
    }
  }

  /// Resume music
  Future<void> resumeMusic() async {
    if (_isMusicPlaying && _isMusicPaused) {
      await _musicPlayer.resume();
      _isMusicPaused = false;
      _audioLog('▶️ Music resumed');
    }
  }

  /// Stop music
  Future<void> stopMusic({bool fadeOut = true}) async {
    if (!_isMusicPlaying) return;

    try {
      if (fadeOut) {
        await _fadeOutMusic();
      }
      
      await _musicPlayer.stop();
      _isMusicPlaying = false;
      _isMusicPaused = false;
      _currentMusicTrack = null;
      
      _audioLog('⏹️ Music stopped');
    } catch (e) {
      _audioLog('❌ Error stopping music: $e');
    }
  }

  Future<void> _fadeInMusic() async {
    const steps = 20;
    const duration = Duration(milliseconds: 1500);
    final stepDuration = duration.inMilliseconds ~/ steps; // ✅ Fixed: use inMilliseconds
    final finalVolume = _masterVolume * _musicVolume;
    
    for (int i = 0; i <= steps; i++) {
      await Future.delayed(Duration(milliseconds: stepDuration));
      final volume = (i / steps) * finalVolume;
      await _musicPlayer.setVolume(volume);
    }
  }

  Future<void> _fadeOutMusic() async {
    const steps = 15;
    const duration = Duration(milliseconds: 1000);
    final stepDuration = duration.inMilliseconds ~/ steps; // ✅ Fixed: use inMilliseconds
    final currentVolume = _masterVolume * _musicVolume;
    
    for (int i = steps; i >= 0; i--) {
      await Future.delayed(Duration(milliseconds: stepDuration));
      final volume = (i / steps) * currentVolume;
      await _musicPlayer.setVolume(volume);
    }
  }

  // ==================== SOUND EFFECTS ====================

  /// Play sound effect
  Future<void> playSFX(SoundEffect sfx) async {
    try {
      // Find available player or use first one
      AudioPlayer? availablePlayer;
      for (final player in _sfxPlayers) {
        final state = player.state; // ✅ Fixed: removed await (state is not a Future)
        if (state != PlayerState.playing) {
          availablePlayer = player;
          break;
        }
      }
      
      availablePlayer ??= _sfxPlayers.first;
      
      await availablePlayer.setVolume(_finalSfxVolume);
      await availablePlayer.play(AssetSource(sfx.path));
      
      _audioLog('🔊 Playing SFX: ${sfx.name}');
    } catch (e) {
      _audioLog('❌ Error playing SFX: $e');
    }
  }

  /// Play haptic feedback (vibration)
  Future<void> playHaptic(HapticType type) async {
    try {
      switch (type) {
        case HapticType.light:
          await HapticFeedback.lightImpact();
          break;
        case HapticType.medium:
          await HapticFeedback.mediumImpact();
          break;
        case HapticType.heavy:
          await HapticFeedback.heavyImpact();
          break;
        case HapticType.selection:
          await HapticFeedback.selectionClick();
          break;
      }
    } catch (e) {
      _audioLog('⚠️ Haptic feedback not available: $e');
    }
  }

  // ==================== LIFECYCLE ====================

  /// Dispose all players
  Future<void> dispose() async {
    await _musicPlayer.dispose();
    for (final player in _sfxPlayers) {
      await player.dispose();
    }
    _audioLog('🗑️ Audio service disposed');
  }

  /// Handle app lifecycle (pause music when app goes to background)
  void onAppPaused() {
    if (_isMusicPlaying && !_isMusicPaused) {
      pauseMusic();
    }
  }

  void onAppResumed() {
    if (_isMusicPlaying && _isMusicPaused) {
      resumeMusic();
    }
  }
}

// ==================== ENUMS & MODELS ====================

/// Music tracks available in the app
enum MusicTrack {
  menuTheme('menu_music.mp3', 'Menu Theme'),
  battleshipTheme('battleship_music.mp3', 'Battleship Theme'),
  sudokuTheme('sudoku_music.mp3', 'Sudoku Theme'),
  game2048Theme('game_2048_music.mp3', '2048 Theme'),
  rubikTheme('rubik_music.mp3', 'Rubik Theme');

  final String filename;
  final String name;
  const MusicTrack(this.filename, this.name);
  
  String get path => 'sounds/music/$filename';
}

/// Sound effects available in the app
enum SoundEffect {
  tap('button_tap.mp3', 'Tap'),
  success('achievement.mp3', 'Success'),
  error('error.mp3', 'Error'),
  win('game_win.mp3', 'Win'),
  lose('game_lose.mp3', 'Lose'),
  shipHit('ship_hit.mp3', 'Ship Hit'),
  waterSplash('water_hit.mp3', 'Water Splash'),
  explosion('explosion.mp3', 'Explosion'),
  sonarPing('countdown.mp3', 'Sonar Ping'),
  missileLaunch('power_up.mp3', 'Missile Launch'),
  puzzleMove('ship_place.mp3', 'Puzzle Move'),
  cubeRotate('ship_place.mp3', 'Cube Rotate'),
  notification('game_start.mp3', 'Notification');

  final String filename;
  final String name;
  const SoundEffect(this.filename, this.name);
  
  String get path => 'sounds/sfx/$filename';
}

/// Haptic feedback types
enum HapticType {
  light,
  medium,
  heavy,
  selection,
}

// Helper function for audio logging
void _audioLog(String message) {
  // ignore: avoid_print
  print('[AudioService] $message');
}

