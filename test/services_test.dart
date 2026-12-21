import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:do_nothing/services/background_sound_service.dart';
import 'package:do_nothing/services/motion_detector.dart';
import 'package:do_nothing/services/settings_service.dart';
import 'package:do_nothing/services/sound_detector.dart';
import 'package:do_nothing/services/zen_coins_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('MotionDetector', () {
    test('calibrates resting 3D tilted orientation without false triggers', () {
      final detector = MotionDetector();
      for (int i = 0; i < 10; i++) {
        detector.processAccelerometerSample(4.2, -3.1, 8.3);
      }
      expect(detector.isCalibrated, isTrue);
      expect(detector.isMoving, isFalse);

      detector.processAccelerometerSample(4.25, -3.05, 8.32);
      expect(detector.isMoving, isFalse);

      detector.processAccelerometerSample(6.5, -3.1, 8.3);
      expect(detector.isMoving, isTrue);

      detector.dispose();
    });

    test('gyroscope motion resets when rotation stops', () {
      final detector = MotionDetector();
      for (int i = 0; i < 10; i++) {
        detector.processAccelerometerSample(0.0, 0.0, 9.8);
      }

      detector.processGyroscopeSample(0.8, 0.0, 0.0);
      expect(detector.isMoving, isTrue);

      detector.processGyroscopeSample(0.0, 0.0, 0.0);
      expect(detector.isMoving, isFalse);

      detector.dispose();
    });
  });

  group('SoundDetector', () {
    test('handles both direct dB values and normalized sensitivity', () {
      final detector = SoundDetector();

      detector.setSensitivity(-45.0);
      expect(detector.soundThreshold, -45.0);

      detector.setSensitivity(-80.0);
      expect(detector.soundThreshold, -60.0);

      detector.setSensitivity(0.5);
      expect(detector.soundThreshold, -40.0);

      detector.dispose();
    });
  });

  group('ZenCoinsService', () {
    test('tracks coins, best session, and total sessions', () async {
      final service = ZenCoinsService();
      await service.load();

      await service.addCoins(2.5, persist: false);
      final firstBest = await service.recordSession(const Duration(seconds: 90));
      expect(firstBest, isTrue);
      expect(service.totalSessions, 1);
      expect(service.bestSessionSeconds, 90);

      final secondBest = await service.recordSession(const Duration(seconds: 60));
      expect(secondBest, isFalse);
      expect(service.totalSessions, 2);
      expect(service.bestSessionSeconds, 90);

      final reloaded = ZenCoinsService();
      await reloaded.load();
      expect(reloaded.coins, 2.5);
      expect(reloaded.bestSessionSeconds, 90);
      expect(reloaded.totalSessions, 2);

      final negResult = await service.addCoins(-1.0);
      expect(negResult.isLeft(), isTrue);
    });
  });

  group('SettingsService', () {
    test('persists sound detection toggle and selected ambient sound', () async {
      final settings = SettingsService();
      await settings.load();
      expect(settings.soundDetectionEnabled, isFalse);
      expect(settings.selectedAmbientSound, 'ocean');

      await settings.setSoundDetectionEnabled(true);
      await settings.setSelectedAmbientSound('fireplace');
      await settings.setDailyReminderEnabled(true);
      await settings.setDailyReminderTime(7, 30);

      final reloaded = SettingsService();
      await reloaded.load();
      expect(reloaded.soundDetectionEnabled, isTrue);
      expect(reloaded.selectedAmbientSound, 'fireplace');
      expect(reloaded.dailyReminderEnabled, isTrue);
      expect(reloaded.dailyReminderHour, 7);
      expect(reloaded.dailyReminderMinute, 30);
    });
  });

  group('BackgroundSoundService', () {
    test('exposes all 9 ambient sounds', () {
      expect(BackgroundSoundService.availableSounds.length, 9);
    });
  });
}
