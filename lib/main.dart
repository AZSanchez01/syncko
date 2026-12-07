import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:workmanager/workmanager.dart';

import 'boot_reschedule.dart';
import 'controllers/app_controller.dart';
import 'views/courses_view.dart';
import 'views/global_components/app_routes.dart';
import 'views/global_components/app_theme.dart';
import 'views/month_view.dart';
import 'views/settings_view.dart';
import 'views/tasks_view.dart';
import 'views/week_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set up SQLite factory for web and desktop
  if (kIsWeb) {
    databaseFactory = createDatabaseFactoryFfiWeb(
      options: SqfliteFfiWebOptions(
        sharedWorkerUri: Uri.base.resolve('sqflite_sw.js'),
      ),
    );
  } else if (defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  await appController.start();
  await _registerBootReschedule();
  runApp(const SyncKoApp());

  // Ask for notification permission after the first frame renders.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(appController.requestNotificationsOnce());
  });
}

Future<void> _registerBootReschedule() async {
  if (kIsWeb) return;
  final isAndroid = defaultTargetPlatform == TargetPlatform.android;
  final isIOS = defaultTargetPlatform == TargetPlatform.iOS;
  if (!isAndroid && !isIOS) return;

  await Workmanager().initialize(notificationRescheduleCallback);

  if (isAndroid) {
    await Workmanager().registerPeriodicTask(
      'syncko-notification-reschedule',
      notificationRescheduleTask,
      frequency: const Duration(hours: 24),
      initialDelay: const Duration(hours: 24),
      constraints: Constraints(
        requiresCharging: false,
        requiresDeviceIdle: false,
        requiresBatteryNotLow: false,
        requiresStorageNotLow: false,
      ),
      // Keep existing schedule so relaunches don't reset the timer.
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  } else {
    // On iOS, initialDelay acts as the repeat interval; skip if already registered.
    bool scheduled = false;
    try {
      scheduled = await Workmanager().isScheduledByUniqueName(
        notificationReschedulePeriodicId,
      );
    } catch (_) {
      scheduled = false;
    }
    if (!scheduled) {
      await Workmanager().registerPeriodicTask(
        notificationReschedulePeriodicId,
        notificationRescheduleTask,
        initialDelay: const Duration(hours: 24),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      );
    }
  }
}

class SyncKoApp extends StatelessWidget {
  const SyncKoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SyncKo',
      debugShowCheckedModeBanner: false,
      theme: buildDarkTheme(),
      initialRoute: AppRoutes.week,
      routes: {
        AppRoutes.week: (_) => const WeekView(),
        AppRoutes.month: (_) => const MonthView(),
        AppRoutes.tasks: (_) => const TasksView(),
        AppRoutes.courses: (_) => const CoursesView(),
        AppRoutes.settings: (_) => const SettingsView(),
      },
    );
  }
}
