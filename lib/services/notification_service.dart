import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz_data.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(initSettings);
  }

  /// Ask for the Android 13+ notification permission.
  /// Safe to call repeatedly; returns true when granted.
  static Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      return await ios.requestPermissions(
              alert: true, badge: true, sound: true) ??
          false;
    }
    return true;
  }

  /// Schedule a birthday notification
  static Future<void> scheduleBirthdayNotification({
    required String profileName,
    required DateTime birthday,
    required int daysBefore,
    required String notificationId,
  }) async {
    final now = DateTime.now();
    final thisYearBirthday = DateTime(now.year, birthday.month, birthday.day);
    DateTime targetDate;

    if (daysBefore == 0) {
      // On birthday
      targetDate = thisYearBirthday.isAfter(now)
          ? thisYearBirthday
          : DateTime(now.year + 1, birthday.month, birthday.day);
    } else {
      // Days before birthday
      targetDate = thisYearBirthday.isAfter(now)
          ? thisYearBirthday.subtract(Duration(days: daysBefore))
          : DateTime(now.year + 1, birthday.month, birthday.day)
              .subtract(Duration(days: daysBefore));
    }

    // Set notification time to 9:00 AM
    targetDate = DateTime(
      targetDate.year,
      targetDate.month,
      targetDate.day,
      9,
      0,
    );

    if (targetDate.isBefore(now)) return;

    String title;
    String body;

    if (daysBefore == 7) {
      title = 'Birthday Coming Soon! 🎂';
      body = '$profileName\'s birthday is in 7 days!';
    } else if (daysBefore == 1) {
      title = 'Birthday Tomorrow! 🎉';
      body = '$profileName\'s birthday is tomorrow!';
    } else {
      title = 'Happy Birthday! 🎈';
      body = 'Today is $profileName\'s birthday!';
    }

    await _plugin.zonedSchedule(
      notificationId.hashCode,
      title,
      body,
      tz.TZDateTime.from(targetDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'birthday_channel',
          'Birthday Reminders',
          channelDescription: 'Notifications for upcoming birthdays',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    await _plugin.cancelAll();
  }

  /// Cancel a specific notification
  static Future<void> cancelNotification(String notificationId) async {
    await _plugin.cancel(notificationId.hashCode);
  }
}