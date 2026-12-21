import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:do_nothing/utils/logger.dart';
import 'package:do_nothing/utils/result.dart';

class ZenCoinsService extends ChangeNotifier {
  static const String _coinsKey = 'zen_coins';
  static const String _recordKey = 'zen_coins_record';
  static const String _lifetimeKey = 'zen_coins_lifetime';
  static const String _bestSessionKey = 'best_session_seconds';
  static const String _totalSessionsKey = 'total_sessions';
  static const String _cycleStartKey = 'habit_cycle_start_date';

  double _coins = 0.0;
  double _record = 0.0;
  double _lifetime = 0.0;
  int _bestSessionSeconds = 0;
  int _totalSessions = 0;
  DateTime _cycleStartDate = DateTime.now();
  bool _dirty = false;

  double get coins => _coins;
  double get record => _record;
  double get lifetime => _lifetime;
  int get bestSessionSeconds => _bestSessionSeconds;
  int get totalSessions => _totalSessions;
  
  int get currentCycleDay {
    final diff = DateTime.now().difference(_cycleStartDate).inDays;
    return (diff % 21) + 1;
  }

  int get daysRemaining {
    return 21 - ((DateTime.now().difference(_cycleStartDate).inDays) % 21);
  }

  Future<Result<void>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _coins = prefs.getDouble(_coinsKey) ?? 0.0;
      _record = prefs.getDouble(_recordKey) ?? 0.0;
      _lifetime = prefs.getDouble(_lifetimeKey) ?? 0.0;
      _bestSessionSeconds = prefs.getInt(_bestSessionKey) ?? 0;
      _totalSessions = prefs.getInt(_totalSessionsKey) ?? 0;

      final storedDateStr = prefs.getString(_cycleStartKey);
      final now = DateTime.now();
      if (storedDateStr != null) {
        final startDate = DateTime.tryParse(storedDateStr) ?? now;
        final daysElapsed = now.difference(startDate).inDays;
        if (daysElapsed >= 21) {
          _coins = 0.0;
          _cycleStartDate = now;
          await prefs.setString(_cycleStartKey, now.toIso8601String());
          await prefs.setDouble(_coinsKey, 0.0);
          AppLogger.i('21-day habit cycle completed/reset. Starting fresh cycle.');
        } else {
          _cycleStartDate = startDate;
        }
      } else {
        _cycleStartDate = now;
        await prefs.setString(_cycleStartKey, now.toIso8601String());
      }

      _dirty = false;
      notifyListeners();
      AppLogger.d('ZenCoins loaded: $_coins (Cycle day: $currentCycleDay)');
      return success(null);
    } catch (e, stackTrace) {
      AppLogger.e('Failed to load ZenCoins', e, stackTrace);
      return failure('Failed to load coins: $e');
    }
  }

  Future<Result<void>> addCoins(double amount, {bool persist = true}) async {
    try {
      if (amount < 0) {
        AppLogger.w('Attempted to add negative coins: $amount');
        return failure('Cannot add negative coins');
      }

      _coins += amount;
      _lifetime += amount;
      _dirty = true;

      if (_coins > _record) {
        _record = _coins;
        AppLogger.i('New record: $_record');
      }

      notifyListeners();
      if (persist) {
        await _save();
      }
      return success(null);
    } catch (e, stackTrace) {
      AppLogger.e('Failed to add coins', e, stackTrace);
      return failure('Failed to add coins: $e');
    }
  }

  /// Records a completed or ended session and returns true if it beat the best time.
  Future<bool> recordSession(Duration duration) async {
    final seconds = duration.inSeconds;
    if (seconds <= 0) {
      await persistIfDirty();
      return false;
    }

    _totalSessions++;
    final isNewBest = seconds > _bestSessionSeconds;
    if (isNewBest) {
      _bestSessionSeconds = seconds;
    }
    _dirty = true;
    notifyListeners();
    await _save();
    return isNewBest;
  }

  Future<Result<void>> persistIfDirty() async {
    if (!_dirty) return success(null);
    return _save();
  }

  Future<Result<void>> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_coinsKey, _coins);
      await prefs.setDouble(_recordKey, _record);
      await prefs.setDouble(_lifetimeKey, _lifetime);
      await prefs.setInt(_bestSessionKey, _bestSessionSeconds);
      await prefs.setInt(_totalSessionsKey, _totalSessions);
      await prefs.setString(_cycleStartKey, _cycleStartDate.toIso8601String());
      _dirty = false;
      return success(null);
    } catch (e, stackTrace) {
      AppLogger.e('Failed to save ZenCoins', e, stackTrace);
      return failure('Failed to save coins: $e');
    }
  }

  String formatDuration(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    if (mins >= 60) {
      final hrs = mins ~/ 60;
      return '${hrs}h ${mins % 60}m';
    }
    if (mins > 0) {
      return '${mins}m ${secs}s';
    }
    return '${secs}s';
  }
}
