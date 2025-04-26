import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

class AudioPlayerService {
  static final AudioPlayerService _instance = AudioPlayerService._internal();
  final AudioPlayer _backgroundMusicPlayer = AudioPlayer();

  bool _isMusicEnabled = true;
  double _volume = 0.5;

  // Singleton constructor
  factory AudioPlayerService() {
    return _instance;
  }

  AudioPlayerService._internal();

  // Initialize the audio player
  Future<void> initialize() async {
    // Set loop mode to repeat the background music
    await _backgroundMusicPlayer.setLoopMode(LoopMode.one);
    await _backgroundMusicPlayer.setVolume(_volume);
  }

  // Load and play background music
  Future<void> playBackgroundMusic(String assetPath) async {
    if (!_isMusicEnabled) return;

    try {
      // Stop any currently playing music
      await stopBackgroundMusic();

      // Load and play the new music
      await _backgroundMusicPlayer.setAsset(assetPath);
      await _backgroundMusicPlayer.play();
    } catch (e) {
      if (kDebugMode) {
        print('Error playing background music: $e');
      }
    }
  }

  // Pause background music
  Future<void> pauseBackgroundMusic() async {
    try {
      if (_backgroundMusicPlayer.playing) {
        await _backgroundMusicPlayer.pause();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error pausing background music: $e');
      }
    }
  }

  // Resume background music
  Future<void> resumeBackgroundMusic() async {
    if (!_isMusicEnabled) return;

    try {
      if (!_backgroundMusicPlayer.playing) {
        await _backgroundMusicPlayer.play();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error resuming background music: $e');
      }
    }
  }

  // Stop background music
  Future<void> stopBackgroundMusic() async {
    try {
      await _backgroundMusicPlayer.stop();
    } catch (e) {
      if (kDebugMode) {
        print('Error stopping background music: $e');
      }
    }
  }

  // Set music enabled/disabled
  void setMusicEnabled(bool enabled) {
    _isMusicEnabled = enabled;
    if (enabled) {
      resumeBackgroundMusic();
    } else {
      pauseBackgroundMusic();
    }
  }

  // Get music enabled status
  bool isMusicEnabled() {
    return _isMusicEnabled;
  }

  // Set volume (0.0 to 1.0)
  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    await _backgroundMusicPlayer.setVolume(_volume);
  }

  // Clean up resources
  Future<void> dispose() async {
    try {
      if (_backgroundMusicPlayer.playing) {
        await _backgroundMusicPlayer.stop();
      }
      await _backgroundMusicPlayer.dispose();
    } catch (e) {
      if (kDebugMode) {
        print('Error disposing audio player: $e');
      }
      // Continue with normal code flow even if there's an error
    }
  }
}
