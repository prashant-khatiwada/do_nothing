import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:do_nothing/utils/logger.dart';
import 'package:do_nothing/utils/result.dart';
import 'package:do_nothing/services/settings_service.dart';

class AmbientSound {
  final String id;
  final String name;
  final String emoji;
  final String assetPath;

  const AmbientSound({
    required this.id,
    required this.name,
    required this.emoji,
    required this.assetPath,
  });
}

class BackgroundSoundService {
  static const List<AmbientSound> availableSounds = [
    AmbientSound(
      id: 'ocean',
      name: 'Ocean',
      emoji: '🌊',
      assetPath: 'assets/sounds/ocean.m4a',
    ),
    AmbientSound(
      id: 'rain',
      name: 'Rain',
      emoji: '🌧️',
      assetPath: 'assets/sounds/rain.m4a',
    ),
    AmbientSound(
      id: 'forest',
      name: 'Forest',
      emoji: '🌲',
      assetPath: 'assets/sounds/forest.m4a',
    ),
    AmbientSound(
      id: 'fireplace',
      name: 'Fireplace',
      emoji: '🔥',
      assetPath: 'assets/sounds/fireplace.m4a',
    ),
    AmbientSound(
      id: 'wind',
      name: 'Wind',
      emoji: '🍃',
      assetPath: 'assets/sounds/wind.m4a',
    ),
    AmbientSound(
      id: 'stream',
      name: 'Stream',
      emoji: '💧',
      assetPath: 'assets/sounds/stream.m4a',
    ),
    AmbientSound(
      id: 'thunderstorm',
      name: 'Thunder',
      emoji: '⛈️',
      assetPath: 'assets/sounds/thunderstorm.m4a',
    ),
    AmbientSound(
      id: 'birds',
      name: 'Birds',
      emoji: '🐦',
      assetPath: 'assets/sounds/birds.m4a',
    ),
    AmbientSound(
      id: 'bowl',
      name: 'Bowl',
      emoji: '🔔',
      assetPath: 'assets/sounds/bowl.m4a',
    ),
  ];

  final AudioPlayer _player = AudioPlayer();
  final SettingsService _settingsService = SettingsService();

  bool _isPlaying = false;
  String? _currentSound;

  bool get isPlaying => _isPlaying;
  String? get currentSound => _currentSound;

  Future<Result<void>> start(String? soundName) async {
    try {
      if (soundName == null || soundName.isEmpty) {
        await stop();
        return success(null);
      }

      await _settingsService.load();
      final volume = _settingsService.backgroundSoundVolume;

      final sound = availableSounds.cast<AmbientSound?>().firstWhere(
        (s) => s?.id == soundName,
        orElse: () => null,
      );
      if (sound == null) {
        AppLogger.w('Sound asset not found: $soundName');
        return failure('Sound asset not found: $soundName');
      }

      _currentSound = soundName;
      _isPlaying = true;

      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(volume);

      final source = AssetSource(sound.assetPath.replaceFirst('assets/', ''));
      await _player.play(source);

      AppLogger.i('Background sound started: $soundName');
      return success(null);
    } catch (e, stackTrace) {
      AppLogger.e('Failed to start background sound', e, stackTrace);
      _isPlaying = false;
      _currentSound = null;
      return failure('Failed to start sound: $e');
    }
  }

  Future<Result<void>> stop() async {
    try {
      await _player.stop();
      await _player.release();
      _isPlaying = false;
      _currentSound = null;
      AppLogger.d('Background sound stopped and released');
      return success(null);
    } catch (e, stackTrace) {
      AppLogger.e('Failed to stop background sound', e, stackTrace);
      return failure('Failed to stop sound: $e');
    }
  }

  Future<Result<void>> setVolume(double volume) async {
    try {
      final clampedVolume = volume.clamp(0.0, 1.0);
      await _player.setVolume(clampedVolume);
      AppLogger.d('Background sound volume set to $clampedVolume');
      return success(null);
    } catch (e, stackTrace) {
      AppLogger.e('Failed to set volume', e, stackTrace);
      return failure('Failed to set volume: $e');
    }
  }

  Future<Result<void>> updateVolume() async {
    try {
      await _settingsService.load();
      final volume = _settingsService.backgroundSoundVolume;
      return await setVolume(volume);
    } catch (e, stackTrace) {
      AppLogger.e('Failed to update volume', e, stackTrace);
      return failure('Failed to update volume: $e');
    }
  }

  void dispose() {
    _player.release();
    _player.dispose();
  }
}
