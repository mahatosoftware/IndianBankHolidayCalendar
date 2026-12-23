import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Schedules local reminders for upcoming bank holidays.
class ReminderService {
  ReminderService._();
  static final ReminderService instance = ReminderService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    tz.initializeTimeZones();
    // Default to Asia/Kolkata for Indian Bank Holiday Calendar if local is UTC
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    } catch (_) {}

    const androidSettings = AndroidInitializationSettings('@mipmap/launcher_icon');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  Future<void> _requestPermissions() async {
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();

    final iosImpl = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    await iosImpl?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// Schedules a reminder 1 day before [date] at 9:00 AM (or 8:00 AM on [date]
  /// if the 1-day-before time has already passed). Returns `false` if [date] is in the past.
  Future<bool> scheduleHolidayReminder({
    required int id,
    required String title,
    required String body,
    required DateTime date,
  }) async {
    if (!_initialized) {
      await init();
    }
    await _requestPermissions();

    final now = tz.TZDateTime.now(tz.local);
    final dayBefore = tz.TZDateTime(
      tz.local,
      date.year,
      date.month,
      date.day,
      9,
      0,
    ).subtract(const Duration(days: 1));

    final morningOf = tz.TZDateTime(
      tz.local,
      date.year,
      date.month,
      date.day,
      8,
      0,
    );

    tz.TZDateTime? scheduled;
    if (dayBefore.isAfter(now)) {
      scheduled = dayBefore;
    } else if (morningOf.isAfter(now)) {
      scheduled = morningOf;
    } else {
      return false;
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'bank_holiday_reminders',
        'Bank Holiday Reminders',
        channelDescription: 'Reminders before upcoming Indian bank holidays',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      id: id & 0x7fffffff,
      title: title,
      body: body,
      scheduledDate: scheduled,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
    return true;
  }
}
