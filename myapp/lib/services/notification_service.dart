// // import 'package:flutter/material.dart';
// // import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import 'package:timezone/timezone.dart' as tz;
// // import 'package:timezone/data/latest.dart' as tz;
// //
// // class NotificationService {
// //   // Singleton pattern
// //   static final NotificationService _instance = NotificationService._internal();
// //   factory NotificationService() => _instance;
// //
// //   final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
// //   FlutterLocalNotificationsPlugin();
// //
// //   NotificationService._internal();
// //
// //   // Initialize plugin and timezone
// //   Future<void> init() async {
// //     tz.initializeTimeZones(); // Required for timezone-based scheduling
// //
// //     const AndroidInitializationSettings androidInitSettings =
// //     AndroidInitializationSettings('icon'); // icon.png in mipmap folders
// //
// //     const InitializationSettings initSettings =
// //     InitializationSettings(android: androidInitSettings);
// //
// //     await flutterLocalNotificationsPlugin.initialize(initSettings);
// //   }
// //
// //   // Show an instant notification
// //   Future<void> showNotification({
// //     required int id,
// //     required String title,
// //     required String body,
// //   }) async {
// //     const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
// //       'bmi_channel_id',
// //       'BMI Notifications',
// //       channelDescription: 'Channel for BMI reminders and alerts',
// //       importance: Importance.high,
// //       priority: Priority.high,
// //       ticker: 'ticker',
// //     );
// //
// //     const NotificationDetails platformDetails = NotificationDetails(android: androidDetails);
// //
// //     await flutterLocalNotificationsPlugin.show(
// //       id,
// //       title,
// //       body,
// //       platformDetails,
// //     );
// //   }
// //
// //   // Schedule daily reminder at specific time
// //   Future<void> scheduleDailyReminder({
// //     required int id,
// //     required String title,
// //     required String body,
// //     required TimeOfDay time,
// //   }) async {
// //     final now = tz.TZDateTime.now(tz.local);
// //     var scheduledDate = tz.TZDateTime(
// //       tz.local,
// //       now.year,
// //       now.month,
// //       now.day,
// //       time.hour,
// //       time.minute,
// //     );
// //
// //     if (scheduledDate.isBefore(now)) {
// //       scheduledDate = scheduledDate.add(const Duration(days: 1));
// //     }
// //
// //     await flutterLocalNotificationsPlugin.zonedSchedule(
// //       id,
// //       title,
// //       body,
// //       scheduledDate,
// //       const NotificationDetails(
// //         android: AndroidNotificationDetails(
// //           'bmi_channel_id',
// //           'BMI Notifications',
// //           channelDescription: 'Reminder to check BMI daily',
// //           importance: Importance.high,
// //           priority: Priority.high,
// //         ),
// //       ),
// //       androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
// //       matchDateTimeComponents: DateTimeComponents.time, // for daily schedule
// //       //uiLocalNotificationDateInterpretation: tz.TZDateTime, // ✅ remove this line completely if error persists
// //     );
// //   }
// //
// //   // Cancel scheduled notification
// //   Future<void> cancelNotification(int id) async {
// //     await flutterLocalNotificationsPlugin.cancel(id);
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:timezone/data/latest.dart' as tz;
// import 'package:timezone/timezone.dart' as tz;
//
// class NotificationService {
//   static final NotificationService _instance = NotificationService._internal();
//   factory NotificationService() => _instance;
//
//   final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
//   FlutterLocalNotificationsPlugin();
//
//   NotificationService._internal();
//
//   Future<void> init() async {
//     tz.initializeTimeZones();
//
//     const androidInit = AndroidInitializationSettings('icon');
//     const initSettings = InitializationSettings(android: androidInit);
//
//     await flutterLocalNotificationsPlugin.initialize(initSettings);
//   }
//
//   Future<void> showNotification({
//     required int id,
//     required String title,
//     required String body,
//   }) async {
//     const androidDetails = AndroidNotificationDetails(
//       'bmi_channel_id',
//       'BMI Notifications',
//       channelDescription: 'BMI reminder alerts',
//       importance: Importance.high,
//       priority: Priority.high,
//     );
//
//     await flutterLocalNotificationsPlugin.show(
//       id,
//       title,
//       body,
//       const NotificationDetails(android: androidDetails),
//     );
//   }
//
//   Future<void> scheduleDailyReminder({
//     required int id,
//     required String title,
//     required String body,
//     required TimeOfDay time,
//   }) async {
//     final now = tz.TZDateTime.now(tz.local);
//     var scheduled = tz.TZDateTime(
//       tz.local,
//       now.year,
//       now.month,
//       now.day,
//       time.hour,
//       time.minute,
//     );
//
//     if (scheduled.isBefore(now)) {
//       scheduled = scheduled.add(const Duration(days: 1));
//     }
//
//     await flutterLocalNotificationsPlugin.zonedSchedule(
//       id,
//       title,
//       body,
//       scheduled,
//       const NotificationDetails(
//         android: AndroidNotificationDetails(
//           'bmi_channel_id',
//           'BMI Notifications',
//           channelDescription: 'BMI reminder alerts',
//           importance: Importance.high,
//           priority: Priority.high,
//         ),
//       ),
//       matchDateTimeComponents: DateTimeComponents.time,
//       androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
//       //uiLocalNotificationDateInterpretation: null, // Deprecated, so omit or set to null
//     );
//   }
//
//   Future<void> cancelNotification(int id) async {
//     await flutterLocalNotificationsPlugin.cancel(id);
//   }
// }
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  NotificationService._internal();

  Future<void> init() async {
    //tz.initializeTimeZones();
    const AndroidInitializationSettings androidInit =
    AndroidInitializationSettings('icon');

    const InitializationSettings initSettings =
    InitializationSettings(android: androidInit);

    await flutterLocalNotificationsPlugin.initialize(initSettings);
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'bmi_channel_id',
      'BMI Notifications',
      channelDescription: 'BMI reminder alerts',
      importance: Importance.max,
      priority: Priority.high,
    );

    await flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      const NotificationDetails(android: androidDetails),
    );
  }

  Future<void> scheduleDailyReminder({
    required int id,
    required String title,
    required String body,
    required TimeOfDay time,
  }) async {
    print("scheduleDailyReminder CALLED with: ${time.hour}:${time.minute}");
    final now = tz.TZDateTime.now(tz.local);

    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    print('Notification scheduled for (local): $scheduledDate');
    print('Scheduled TZ ID: ${tz.local.name}');

    const androidDetails = AndroidNotificationDetails(
      'bmi_channel_id',
      'BMI Notifications',
      channelDescription: 'BMI reminder alerts',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      fullScreenIntent: true,
    );

    final notificationDetails = NotificationDetails(android: androidDetails);

    // Check if app is in foreground
    final isAppInForeground = WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

    if (isAppInForeground) {
      await flutterLocalNotificationsPlugin.show(
        id,
        title,
        body,
        notificationDetails,
      );
    } else {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }

    print("Scheduling for: $scheduledDate");
    final pending = await flutterLocalNotificationsPlugin.pendingNotificationRequests();
    print("Pending notifications: ${pending.length}");
  }

  Future<void> cancelNotification(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id);
  }

  // Save reminder time locally
  Future<void> saveReminderTimeLocally(TimeOfDay time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('reminder_hour', time.hour);
    await prefs.setInt('reminder_minute', time.minute);
  }

  // Load reminder time from local storage
  Future<TimeOfDay?> loadReminderTime() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('reminder_hour') &&
        prefs.containsKey('reminder_minute')) {
      final hour = prefs.getInt('reminder_hour')!;
      final minute = prefs.getInt('reminder_minute')!;
      return TimeOfDay(hour: hour, minute: minute);
    }
    return null;
  }

  // Request exact alarm permission for Android 12+
  // Request exact alarm permission for Android 12+
  Future<bool> requestExactAlarmPermission() async {
    if (Platform.isAndroid && await _isAndroid12OrAbove()) {
      const intent = AndroidIntent(
        action: 'android.settings.REQUEST_SCHEDULE_EXACT_ALARM',
        flags: <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
      );
      await intent.launch();
      return false; // not granted yet
    }
    return true; // permission not needed
  }

  Future<bool> _isAndroid12OrAbove() async {
    try {
      final sdkInt = int.tryParse(Platform.version.split('.')[0]) ?? 0;
      return sdkInt >= 12;
    } catch (e) {
      return false;
    }
  }
}