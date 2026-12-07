import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/event.dart';
import '../models/priority.dart';
import '../models/task.dart';

class _Reminder {
  DateTime when;
  String title;
  String body;
  _Reminder(this.when, this.title, this.body);
}

class NotificationController with WidgetsBindingObserver {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;
  static const int maxPending =
      60; // iOS keeps at most 64 pending notifications

  bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static const int _testNotificationId = 999;
  static const int _maxForegroundTimers = 60;
  static const Duration _catchUpWindow = Duration(minutes: 15);
  static const NotificationDetails _notificationDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Reminders',
      channelDescription: 'Task and event reminders',
      importance: Importance.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  final Map<int, Timer> _foregroundTimers = <int, Timer>{};
  List<Task> _lastTasks = <Task>[];
  List<Event> _lastEvents = <Event>[];
  DateTime _lastCatchUpAt = DateTime.now().subtract(_catchUpWindow);
  bool _observingLifecycle = false;

  // Queues the latest tasks/events if a reschedule is already running.
  List<Task>? _pendingRescheduleTasks;
  List<Event>? _pendingRescheduleEvents;
  bool _rescheduling = false;

  Future<void> init() async {
    if (!_supported) return;
    try {
      tzdata.initializeTimeZones();
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: androidSettings,
          iOS: iosSettings,
        ),
      );
      if (!_observingLifecycle) {
        WidgetsBinding.instance.addObserver(this);
        _observingLifecycle = true;
      }
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_onResumed());
    }
  }

  Future<void> _onResumed() async {
    if (!_ready || !_supported) return;
    await _catchUpMissedReminders();
    _rescheduleForegroundTimers();
  }

  Future<void> askPermission() async {
    if (!_ready) return;
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await android?.requestNotificationsPermission();
      // Skip exact alarm permission so we don't jump out to system settings.
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (_) {
      return;
    }
  }

  /// Sends an immediate local notification to verify permissions and channels.
  Future<bool> showTestNotification() async {
    if (!_supported || !_ready) return false;

    try {
      await askPermission();

      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        final enabled = await android.areNotificationsEnabled() ?? false;
        if (!enabled) return false;
      }

      await _plugin.show(
        id: _testNotificationId,
        title: 'SyncKo test notification',
        body: 'Local notifications are working.',
        notificationDetails: _notificationDetails,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _scheduleWithFallback({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required List<AndroidScheduleMode> modes,
  }) async {
    for (final mode in modes) {
      try {
        await _scheduleNotification(
          id: id,
          title: title,
          body: body,
          scheduledDate: scheduledDate,
          mode: mode,
        );
        return true;
      } catch (_) {
        continue;
      }
    }
    return false;
  }

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required AndroidScheduleMode mode,
  }) {
    return _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: _notificationDetails,
      androidScheduleMode: mode,
    );
  }

  void _scheduleForegroundReminder({
    required int id,
    required DateTime when,
    required String title,
    required String body,
  }) {
    if (!_ready || !_supported) return;
    final delay = when.difference(DateTime.now());
    if (delay <= Duration.zero) return;

    _foregroundTimers[id]?.cancel();
    _foregroundTimers[id] = Timer(delay, () {
      _foregroundTimers.remove(id);
      unawaited(_showFromForeground(id: id, title: title, body: body));
    });
  }

  Future<void> _showFromForeground({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: _notificationDetails,
      );
    } catch (_) {
      return;
    }
  }

  void _cancelForegroundTimers() {
    for (final timer in _foregroundTimers.values) {
      timer.cancel();
    }
    _foregroundTimers.clear();
  }

  void _rescheduleForegroundTimers() {
    _cancelForegroundTimers();
    if (!_ready || !_supported) return;

    final now = DateTime.now();
    final reminders = _buildReminders(_lastTasks, _lastEvents, now: now)
      ..sort((a, b) => a.when.compareTo(b.when));

    int armed = 0;
    for (int i = 0; i < reminders.length && armed < _maxForegroundTimers; i++) {
      final delay = reminders[i].when.difference(now);
      if (delay <= Duration.zero || delay > const Duration(days: 1)) {
        continue;
      }
      _scheduleForegroundReminder(
        id: i,
        when: reminders[i].when,
        title: reminders[i].title,
        body: reminders[i].body,
      );
      armed++;
    }
  }

  Future<void> _catchUpMissedReminders() async {
    if (_lastTasks.isEmpty && _lastEvents.isEmpty) return;

    final now = DateTime.now();
    final reminders = _buildReminders(
      _lastTasks,
      _lastEvents,
      now: now,
      includePast: true,
    )..sort((a, b) => a.when.compareTo(b.when));

    int shown = 0;
    for (int i = 0; i < reminders.length && shown < _maxForegroundTimers; i++) {
      final when = reminders[i].when;
      final age = now.difference(when);
      if (age < Duration.zero ||
          age > _catchUpWindow ||
          !when.isAfter(_lastCatchUpAt)) {
        continue;
      }
      await _showFromForeground(
        id: i,
        title: reminders[i].title,
        body: reminders[i].body,
      );
      shown++;
    }
    _lastCatchUpAt = now;
  }

  /// Replaces all pending notifications with the soonest upcoming reminders.
  Future<void> rescheduleAll(List<Task> tasks, List<Event> events) async {
    if (!_ready) return;

    _pendingRescheduleTasks = List<Task>.from(tasks);
    _pendingRescheduleEvents = List<Event>.from(events);
    if (_rescheduling) return;

    _rescheduling = true;
    try {
      while (_pendingRescheduleTasks != null) {
        final List<Task> nextTasks = _pendingRescheduleTasks!;
        final List<Event> nextEvents =
            _pendingRescheduleEvents ?? const <Event>[];
        _pendingRescheduleTasks = null;
        _pendingRescheduleEvents = null;
        await _rescheduleNow(nextTasks, nextEvents);
      }
    } finally {
      _rescheduling = false;
    }
  }

  Future<void> _rescheduleNow(List<Task> tasks, List<Event> events) async {
    _cancelForegroundTimers();
    _lastTasks = List<Task>.from(tasks);
    _lastEvents = List<Event>.from(events);

    try {
      await _plugin.cancelAllPendingNotifications();
      final list = _buildReminders(tasks, events)
        ..sort((a, b) => a.when.compareTo(b.when));
      if (list.isNotEmpty) {
        final modes = await _pickScheduleModes();

        for (int i = 0; i < list.length && i < maxPending; i++) {
          await _scheduleWithFallback(
            id: i,
            title: list[i].title,
            body: list[i].body,
            scheduledDate: tz.TZDateTime.from(list[i].when, tz.UTC),
            modes: modes,
          );
        }
      }

      _rescheduleForegroundTimers();
    } catch (_) {
      return;
    }
  }

  Future<List<AndroidScheduleMode>> _pickScheduleModes() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return const [AndroidScheduleMode.exactAllowWhileIdle];
    }

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) {
      return const [AndroidScheduleMode.inexactAllowWhileIdle];
    }

    bool? exactOk;
    try {
      exactOk = await android.canScheduleExactNotifications();
    } catch (_) {
      exactOk = false;
    }

    if (exactOk ?? false) {
      return const [
        AndroidScheduleMode.alarmClock,
        AndroidScheduleMode.exactAllowWhileIdle,
        AndroidScheduleMode.inexactAllowWhileIdle,
      ];
    }
    return const [AndroidScheduleMode.inexactAllowWhileIdle];
  }

  List<_Reminder> _buildReminders(
    List<Task> tasks,
    List<Event> events, {
    DateTime? now,
    bool includePast = false,
  }) {
    final DateTime reference = now ?? DateTime.now();
    List<_Reminder> list = [];

    for (Task t in tasks) {
      if (t.isCompleted || !t.remind) continue;
      DateTime? anchor = t.dueAt ?? t.scheduledStart;
      if (anchor == null) continue;

      for (Duration offset in reminderOffsets(t.priority)) {
        if (t.dueAt == null && offset > const Duration(days: 1)) continue;
        DateTime when = anchor.subtract(offset);
        if (!includePast && !when.isAfter(reference)) continue;
        String verb = t.dueAt != null ? 'Due' : 'Starts';
        list.add(_Reminder(when, t.title, '$verb in ${_describe(offset)}'));
      }
    }

    for (Event e in events) {
      if (!e.remind) continue;
      for (Duration offset in [
        const Duration(hours: 1),
        const Duration(minutes: 15),
      ]) {
        DateTime when = e.start.subtract(offset);
        if (!includePast && !when.isAfter(reference)) continue;
        list.add(_Reminder(when, e.title, 'Starts in ${_describe(offset)}'));
      }
    }

    return list;
  }

  String _describe(Duration d) {
    if (d.inDays >= 1) return d.inDays == 1 ? '1 day' : '${d.inDays} days';
    if (d.inHours >= 1) return d.inHours == 1 ? '1 hour' : '${d.inHours} hours';
    return '${d.inMinutes} minutes';
  }
}
