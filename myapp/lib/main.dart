import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import 'package:bmi_calculator/firebase_options.dart';
import 'package:bmi_calculator/services/notification_service.dart';
import 'package:bmi_calculator/view/app/app_view.dart';
import 'package:bmi_calculator/view/app/theme_provider.dart';
import 'package:bmi_calculator/view/dashboard/bmi_provider.dart';
import 'package:bmi_calculator/data/sharedpref/shared_preference_helper.dart';
import 'package:bmi_calculator/data/repository/local_repository.dart';

import 'package:timezone/data/latest.dart' as tz;


Future<void> requestNotificationPermission() async {
  if (await Permission.notification.isDenied ||
      await Permission.notification.isRestricted) {
    await Permission.notification.request();
  }
}

Future<void> getAppVersionName() async {
  try {
    PackageInfo info = await PackageInfo.fromPlatform();
    print('App version: ${info.version}');
  } catch (_) {}
}

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('Background FCM received: ${message.notification?.title}');
}

void startReminderLoop(TimeOfDay reminderTime) {
  Timer.periodic(Duration(minutes: 1), (timer) {
    final now = TimeOfDay.now();
    if (now.hour == reminderTime.hour && now.minute == reminderTime.minute) {
      NotificationService().showNotification(
        id: 1,
        title: 'BMI Reminder',
        body: 'Time to check your BMI!',
      );
    }
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  tz.initializeTimeZones();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  await NotificationService().init();
  await requestNotificationPermission();
  bool exactAlarmGranted = await NotificationService().requestExactAlarmPermission();
  if (!exactAlarmGranted) {
    print("Exact alarm permission not granted. Notifications may be delayed.");
  }
  await getAppVersionName();
  await MobileAds.instance.initialize();

  final SharedPreferences prefs = await SharedPreferences.getInstance();

  // Schedule reminder from saved time
  final savedTimeString = prefs.getString('reminder_time');
  if (savedTimeString != null) {
    final parts = savedTimeString.split(':');
    if (parts.length == 2) {
      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour != null && minute != null) {
        print("Calling scheduleDailyReminder...");

        final reminderTime = TimeOfDay(hour: hour, minute: minute);

        await NotificationService().scheduleDailyReminder(
          id: 1,
          title: 'BMI Reminder',
          body: 'Time to check your BMI!',
          time: reminderTime,
        );
        print("Reminder re-scheduled from saved time: $savedTimeString");

        // start loop-based reminder
        startReminderLoop(reminderTime);
      }
    }
  }

  runApp(
    Provider(
      create: (context) => SharedPreferencesHelper(prefs),
      child: Provider(
        create: (context) => LocalRepository(
          preferencesHelper: context.read<SharedPreferencesHelper>(),
        ),
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (context) => BmiProvider(
                sharedPreferencesHelper: context.read<SharedPreferencesHelper>(),
              ),
            ),
            ChangeNotifierProvider(
              create: (context) => ThemeProvider(
                sharedPreferencesHelper: context.read<SharedPreferencesHelper>(),
              ),
            ),
          ],
          child: const MyApp(),
        ),
      ),
    ),
  );

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('📲 Foreground FCM: ${message.notification?.title}');
    NotificationService().showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: message.notification?.title ?? 'No Title',
      body: message.notification?.body ?? 'No Body',
    );
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print('App opened via notification: ${message.notification?.title}');
  });

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
}