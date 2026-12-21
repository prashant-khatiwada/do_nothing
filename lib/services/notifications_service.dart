import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:do_nothing/utils/logger.dart';
import 'package:do_nothing/utils/result.dart';

class NotificationsService {
  static const int _dailyReminderId = 1;
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      tz.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.local);
      } catch (_) {
        tz.setLocalLocation(tz.UTC);
      }

      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      // Do not prompt on launch; only request when user enables Daily Reminder.
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      final initialized = await _notifications.initialize(
        settings: const InitializationSettings(
          android: androidSettings,
          iOS: iosSettings,
        ),
      );

      _initialized = initialized ?? false;
    } catch (e) {
      AppLogger.w('Notifications init skipped: $e');
    }
  }

  static Future<Result<bool>> requestPermissions() async {
    try {
      if (!_initialized) {
        await initialize();
      }

      final android = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final ios = _notifications
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();

      bool granted = true;
      if (android != null) {
        granted = (await android.requestNotificationsPermission()) ?? false;
      }
      if (ios != null) {
        granted =
            (await ios.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            )) ??
            false;
      }

      return granted
          ? success(true)
          : failure('Notification permission denied. Enable it in Settings.');
    } catch (e, stackTrace) {
      AppLogger.e('Error requesting notification permission', e, stackTrace);
      return failure('Unable to request notification permission.');
    }
  }

  static Future<Result<void>> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    try {
      if (!_initialized) {
        await initialize();
      }

      await _notifications.zonedSchedule(
        id: _dailyReminderId,
        title: 'Time to do nothing',
        body: 'Take a quiet moment for stillness, breath, or meditation.',
        scheduledDate: _nextInstanceOfTime(hour, minute),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_reminder',
            'Daily Reminder',
            channelDescription: 'One gentle daily reminder to pause',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );

      AppLogger.d(
        'Daily reminder scheduled for $hour:${minute.toString().padLeft(2, '0')}',
      );
      return success(null);
    } catch (e, stackTrace) {
      AppLogger.e('Failed to schedule daily reminder', e, stackTrace);
      return failure('Could not schedule reminder.');
    }
  }

  static Future<void> cancelDailyReminder() async {
    try {
      await _notifications.cancel(id: _dailyReminderId);
    } catch (e) {
      AppLogger.w('Failed to cancel daily reminder: $e');
    }
  }

  static tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
