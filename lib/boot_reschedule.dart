import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import 'controllers/course_controller.dart';
import 'controllers/event_controller.dart';
import 'controllers/notification_controller.dart';
import 'controllers/settings_controller.dart';
import 'controllers/storage_controller.dart';
import 'controllers/task_controller.dart';

const String notificationRescheduleTask = 'rescheduleNotifications';

// Matches the BGTaskScheduler identifier in Info.plist and AppDelegate.
const String notificationReschedulePeriodicId =
    'com.example.syncko.notification-reschedule';

@pragma('vm:entry-point')
void notificationRescheduleCallback() {
  Workmanager().executeTask((task, inputData) async {
    // Android delivers the task name; iOS delivers the periodic unique name.
    if (task != notificationRescheduleTask &&
        task != notificationReschedulePeriodicId) {
      return true;
    }

    StorageController? storage;
    try {
      WidgetsFlutterBinding.ensureInitialized();
      DartPluginRegistrant.ensureInitialized();

      storage = StorageController();
    // Bail out if the DB can't be opened so we don't wipe existing reminders.
    if (!await _openWithRetry(storage)) return false;

      final tasks = TaskController();
      final events = EventController();
      final courses = CourseController();
      final settings = SettingsController();
      await storage.loadAll(tasks, events, courses, settings);
      tasks.ensureRemindersAndDueDates();

      final notifications = NotificationController();
      await notifications.init();
      await notifications.rescheduleAll(tasks.items, events.items);
      return true;
    } catch (e, st) {
      debugPrint('Background reschedule failed: $e\n$st');
      return false;
    } finally {
      try {
        await storage?.close();
      } catch (_) {}
    }
  });
}

/// Opens a separate read-only DB connection with retries so closing it
/// does not affect the foreground app's database.
Future<bool> _openWithRetry(StorageController storage) async {
  for (int attempt = 0; attempt < 3; attempt++) {
    await storage.open(singleInstance: false, readOnly: true);
    if (storage.isReady) return true;
    if (attempt < 2) {
      await Future<void>.delayed(const Duration(seconds: 1));
    }
  }
  return false;
}
