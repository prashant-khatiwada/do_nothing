import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:do_nothing/utils/logger.dart';

class SettingsService extends ChangeNotifier {
  static const String _motionSensitivityKey = 'motion_sensitivity';
  static const String _soundDetectionEnabledKey = 'sound_detection_enabled';
  static const String _soundSensitivityKey = 'sound_sensitivity';
  static const String _hapticEnabledKey = 'haptic_enabled';
  static const String _ambientSoundKey = 'background_sound';
  static const String _ambientVolumeKey = 'background_sound_volume';
  static const String _dailyReminderEnabledKey = 'daily_reminder_enabled';
  static const String _dailyReminderHourKey = 'daily_reminder_hour';
  static const String _dailyReminderMinuteKey = 'daily_reminder_minute';

  double _motionSensitivity = 0.3;
  bool _soundDetectionEnabled = false;
  double _soundSensitivity = -45.0;
  bool _hapticEnabled = true;
  String _selectedAmbientSound = 'ocean';
  double _ambientVolume = 0.7;
  bool _dailyReminderEnabled = false;
  int _dailyReminderHour = 9;
  int _dailyReminderMinute = 0;

  double get motionSensitivity => _motionSensitivity;
  bool get soundDetectionEnabled => _soundDetectionEnabled;
  double get soundSensitivity => _soundSensitivity;
  bool get hapticEnabled => _hapticEnabled;
  String get selectedAmbientSound => _selectedAmbientSound;
  double get backgroundSoundVolume => _ambientVolume;
  bool get dailyReminderEnabled => _dailyReminderEnabled;
  int get dailyReminderHour => _dailyReminderHour;
  int get dailyReminderMinute => _dailyReminderMinute;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _motionSensitivity = (prefs.getDouble(_motionSensitivityKey) ?? 0.3)
          .clamp(0.1, 1.0);
      _soundDetectionEnabled =
          prefs.getBool(_soundDetectionEnabledKey) ?? false;
      _soundSensitivity = (prefs.getDouble(_soundSensitivityKey) ?? -45.0)
          .clamp(-60.0, -20.0);
      _hapticEnabled = prefs.getBool(_hapticEnabledKey) ?? true;
      _selectedAmbientSound = prefs.getString(_ambientSoundKey) ?? 'ocean';
      _ambientVolume = (prefs.getDouble(_ambientVolumeKey) ?? 0.7).clamp(
        0.0,
        1.0,
      );
      _dailyReminderEnabled = prefs.getBool(_dailyReminderEnabledKey) ?? false;
      _dailyReminderHour = (prefs.getInt(_dailyReminderHourKey) ?? 9).clamp(
        0,
        23,
      );
      _dailyReminderMinute = (prefs.getInt(_dailyReminderMinuteKey) ?? 0).clamp(
        0,
        59,
      );
      notifyListeners();
    } catch (e, stackTrace) {
      AppLogger.e('Failed to load settings', e, stackTrace);
    }
  }

  Future<void> setMotionSensitivity(double value) async {
    _motionSensitivity = value.clamp(0.1, 1.0);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_motionSensitivityKey, _motionSensitivity);
  }

  Future<void> setSoundDetectionEnabled(bool enabled) async {
    _soundDetectionEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundDetectionEnabledKey, _soundDetectionEnabled);
  }

  Future<void> setSoundSensitivity(double value) async {
    _soundSensitivity = value.clamp(-60.0, -20.0);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_soundSensitivityKey, _soundSensitivity);
  }

  Future<void> setHapticEnabled(bool enabled) async {
    _hapticEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hapticEnabledKey, _hapticEnabled);
  }

  Future<void> setSelectedAmbientSound(String soundId) async {
    _selectedAmbientSound = soundId;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_ambientSoundKey, soundId);
  }

  Future<void> setBackgroundSoundVolume(double volume) async {
    _ambientVolume = volume.clamp(0.0, 1.0);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_ambientVolumeKey, _ambientVolume);
  }

  Future<void> setDailyReminderEnabled(bool enabled) async {
    _dailyReminderEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dailyReminderEnabledKey, _dailyReminderEnabled);
  }

  Future<void> setDailyReminderTime(int hour, int minute) async {
    _dailyReminderHour = hour.clamp(0, 23);
    _dailyReminderMinute = minute.clamp(0, 59);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_dailyReminderHourKey, _dailyReminderHour);
    await prefs.setInt(_dailyReminderMinuteKey, _dailyReminderMinute);
  }
}
