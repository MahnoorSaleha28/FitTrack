//Displays dashboard UI (menu, result, etc.)
import 'package:bmi_calculator/data/repository/local_repository.dart';
import 'package:bmi_calculator/extension/datetime_extension.dart';
import 'package:bmi_calculator/utility/app_util.dart';
import 'package:bmi_calculator/view/common/size_transition.dart';
import 'package:bmi_calculator/view/dashboard/drawer_header_view.dart';
import 'package:bmi_calculator/view/dashboard/theme_icon_button.dart';
import 'package:bmi_calculator/view/drawer/drawer_scaffold.dart';
import 'package:bmi_calculator/view/drawer/menu_screen.dart' as m;
import 'package:bmi_calculator/view/home/home_view.dart';
import 'package:bmi_calculator/view/setting/setting_view.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bmi_calculator/view/tips/health_tips_view.dart';
import 'package:bmi_calculator/view/history/bmi_history_view.dart';
import 'package:bmi_calculator/view/auth/login_view.dart';

import '../../services/firebase_notification_handler.dart';
import '../../services/notification_service.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({Key? key}) : super(key: key);

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      LocalRepository localRepository = context.read<LocalRepository>();

      await localRepository.increaseAppOpenCount();
      if (localRepository.getFirstTime()) {
        await localRepository.saveIsFirstTime();
        await localRepository.setFirstTimeDate();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DrawerScaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        primary: true,
        title: Text(
          'BMI CALCULATOR',
          textDirection: TextDirection.ltr,
        ),
        actions: <Widget>[
          Container(
            padding: EdgeInsets.fromLTRB(0.0, 0.0, 15.0, 0.0),
            height: MediaQuery.of(context).size.height,
            child: ThemeIconButton(),
          )
        ],
      ),
      drawers: [
        m.SideDrawer(
          percentage: 0.8,
          menu: m.Menu(
            items: [
              m.MenuItem(id: 'home', title: 'Home'),
              m.MenuItem(id: 'login', title: FirebaseAuth.instance.currentUser == null ? 'Login' : 'Logout'),
              m.MenuItem(id: 'history', title: 'BMI History'),
              m.MenuItem(id: 'reminder', title: 'Schedule Reminder'),
              m.MenuItem(id: 'tips', title: 'Health Tips'),
              m.MenuItem(id: 'setting', title: 'Settings'),
            ],
          ),
          headerView: DrawerHeaderView(),
          // Removed footerView here
          animation: true,
          padding: EdgeInsets.fromLTRB(40.0, 16.0, 0.0, 10.0),
          color: Colors.black87,
          cornerRadius: 20,
          background: DecorationImage(
            image: AssetImage("Assets/Images/splash.PNG"),
            colorFilter: ColorFilter.mode(Colors.white54, BlendMode.dstOut),
            fit: BoxFit.cover,
          ),
          selectorColor: Colors.green,
          textStyle: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17.0,
            color: Colors.white70,
          ),
          selectedItemId: "home",
          onMenuItemSelected: (itemId) async {
            switch (itemId) {
              case 'home':
                break;
              case 'login':
                if (FirebaseAuth.instance.currentUser == null) {
                  Navigator.push(context, SizeRoute(page: const LoginView()));
                } else {
                  await FirebaseAuth.instance.signOut();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Logged out")),
                  );
                }
                break;
              case 'history':
                Navigator.push(context, SizeRoute(page: const BMIHistoryView()));
                break;
              case 'reminder':
                try {
                  // Load the previously saved time from local storage
                  final savedTime = await NotificationService().loadReminderTime();

                  // Use saved time if available, otherwise use current time
                  final initial = savedTime ?? TimeOfDay.now();

                  // Show the time picker to the user
                  TimeOfDay? picked = await showTimePicker(
                    context: context,
                    initialTime: initial,
                  );

                  if (picked != null) {
                    await NotificationService().requestExactAlarmPermission();
                    // Schedule daily local notification at picked time
                    await NotificationService().scheduleDailyReminder(
                      id: 1,
                      title: 'BMI Check Reminder',
                      body: 'Don\'t forget to check your BMI today!',
                      time: picked,
                    );

                    // Save picked time locally for future reference
                    await NotificationService().saveReminderTimeLocally(picked);

                    // Save picked time to Firestore for backup/user sync
                    await saveNotificationSchedule(picked);

                    // Show confirmation
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "You'll get a notification daily at ${picked.format(context)}",
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Failed to schedule reminder: $e")),
                  );
                }
                break;
              case 'tips':
                Navigator.push(context, SizeRoute(page: HealthTipsView()));
                break;
              case 'setting':
                Navigator.push(context, SizeRoute(page: SettingView()));
                break;
              default:
                break;
            }
          },
        ),
      ],
      builder: (context, id) => HomeView(),
    );
  }
}
