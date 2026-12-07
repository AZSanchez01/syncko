import 'dart:async';

import 'package:flutter/widgets.dart';

import '../data/sample_data.dart';
import '../models/app_settings.dart';
import '../models/course.dart';
import '../models/event.dart';
import '../models/schedule_result.dart';
import '../models/task.dart';
import 'calendar_controller.dart';
import 'course_controller.dart';
import 'event_controller.dart';
import 'notification_controller.dart';
import 'scheduler_controller.dart';
import 'settings_controller.dart';
import 'storage_controller.dart';
import 'task_controller.dart';

class AppController extends ChangeNotifier {
  final StorageController storage = StorageController();
  final SchedulerController scheduler = SchedulerController();
  final CalendarController calendar = CalendarController();
  final NotificationController notifications = NotificationController();
  final TaskController tasks = TaskController();
  final EventController events = EventController();
  final CourseController courses = CourseController();
  final SettingsController settings = SettingsController();

  String newId() => DateTime.now().microsecondsSinceEpoch.toString();

  // Pre-delete snapshot used to restore exact task slots on Undo.
  List<Task>? _undoTasks;
  int _changeSeq = 0;
  int _undoSeq = -1;

  List<Task> _snapshotTasks() =>
      tasks.items.map((t) => Task.fromMap(t.toMap())).toList();

  List<Task> _copySnapshot(List<Task> source) =>
      source.map((t) => Task.fromMap(t.toMap())).toList();

  void _clearUndo() {
    _undoTasks = null;
    _undoSeq = -1;
  }

  Future<void> start() async {
    _clearUndo();
    await storage.open();
    await storage.loadAll(tasks, events, courses, settings);
    tasks.ensureRemindersAndDueDates();
    await notifications.init();
    if (settings.value.autoRebalance) {
      _runScheduler();
    }
    await _saveAndRefresh();
  }

  void _runScheduler() {
    DateTime now = DateTime.now();
    DateTime horizon = scheduler.horizonEndFor(now, settings.value);
    List<ClassOccurrence> classes = courses.occurrencesBetween(
      now.subtract(const Duration(days: 1)),
      horizon,
    );
    ScheduleResult result = scheduler.buildSchedule(
      tasks: tasks.items,
      events: events.items,
      classes: classes,
      settings: settings.value,
      now: now,
    );
    tasks.applySchedule(result);
  }

  /// Runs the scheduler manually, even when auto-rebalance is off.
  Future<String> rebalance() async {
    _runScheduler();
    await _saveAndRefresh();
    int late = tasks.lateTasks.length;
    int placed = 0;
    for (Task t in tasks.items) {
      if (!t.isCompleted && t.autoSchedule && t.scheduledStart != null) {
        placed++;
      }
    }
    if (late == 0) {
      return 'Rebalanced $placed tasks. Everything is on track.';
    }
    return 'Rebalanced $placed tasks. $late will miss their deadline.';
  }

  Future<void> _afterChange({bool forceRebalance = false}) async {
    if (forceRebalance || settings.value.autoRebalance) _runScheduler();
    await _saveAndRefresh();
  }

  Future<void> _saveAndRefresh() async {
    _changeSeq++;
    DateTime now = DateTime.now();
    List<ClassOccurrence> classOccurrences = courses.occurrencesBetween(
      now.subtract(const Duration(days: 182)),
      now.add(const Duration(days: 182)),
    );
    calendar.refresh(
      tasks: tasks.items,
      events: events.items,
      occurrences: classOccurrences,
      slots: courses.slots,
      courses: courses.courses,
    );
    // Refresh the UI before waiting on disk writes.
    notifyListeners();
    await storage.saveTasks(tasks.items);
    await storage.flush();
    _rescheduleNotificationsAfterFrame();
  }

  void _rescheduleNotificationsAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(notifications.rescheduleAll(tasks.items, events.items));
    });
  }

  // Tasks
  Future<void> addTask(Task task) async {
    tasks.add(task);
    await _afterChange(
      forceRebalance: task.autoSchedule && task.scheduledStart == null,
    );
  }

  Future<void> updateTask(Task task) async {
    tasks.add(task);
    await _afterChange(
      forceRebalance: task.autoSchedule && task.scheduledStart == null,
    );
  }

  /// Removes a task and returns it so the caller can show an Undo action.
  Future<Task?> deleteTask(String id) async {
    final Task? removed = tasks.findById(id);
    if (removed == null) return null;
    _undoTasks = _snapshotTasks();
    final int seqBefore = _changeSeq;
    tasks.remove(id);
    await storage.deleteTask(id);
    await _afterChange();
    _undoSeq = seqBefore + 1;
    return removed;
  }

  Future<void> restoreTask(Task task) async {
    final List<Task>? snapshot = _undoTasks;
    final bool canRestore =
        snapshot != null &&
        _undoSeq == _changeSeq &&
        snapshot.any((t) => t.id == task.id);
    if (canRestore) {
      // Restore the exact pre-delete task list without re-running the scheduler.
      tasks.items
        ..clear()
        ..addAll(_copySnapshot(snapshot));
      _clearUndo();
      await _saveAndRefresh();
      return;
    }
    _clearUndo();
    tasks.add(task);
    await _afterChange();
  }

  Future<void> toggleTaskDone(String id) async {
    if (!tasks.toggleDone(id)) return;
    await _afterChange();
  }

  /// Moves or resizes a task from the week view.
  Future<String> moveTask(String id, DateTime start, DateTime end) async {
    final String? message = tasks.move(id, start, end);
    if (message == null) return '';
    await _afterChange();
    return message;
  }

  // Events
  Future<void> addEvent(Event e) async {
    events.add(e);
    await storage.saveEvent(e);
    await _afterChange();
  }

  Future<void> updateEvent(Event e) async {
    events.add(e);
    await storage.saveEvent(e);
    await _afterChange();
  }

  Future<Event?> deleteEvent(String id) async {
    final Event? removed = events.findById(id);
    if (removed == null) return null;
    _undoTasks = _snapshotTasks();
    final int seqBefore = _changeSeq;
    events.remove(id);
    await storage.deleteEvent(id);
    await _afterChange();
    _undoSeq = seqBefore + 1;
    return removed;
  }

  Future<void> restoreEvent(Event e) async {
    final List<Task>? snapshot = _undoTasks;
    final bool canRestore = snapshot != null && _undoSeq == _changeSeq;
    if (canRestore) {
      tasks.items
        ..clear()
        ..addAll(_copySnapshot(snapshot));
      events.add(e);
      await storage.saveEvent(e);
      _clearUndo();
      await _saveAndRefresh();
      return;
    }
    _clearUndo();
    events.add(e);
    await storage.saveEvent(e);
    await _afterChange();
  }

  Future<void> moveEvent(String id, DateTime start, DateTime end) async {
    final Event? moved = events.move(id, start, end);
    if (moved == null) return;
    await storage.saveEvent(moved);
    await _afterChange();
  }

  // Courses and classes
  Future<void> saveCourse(Course c) async {
    courses.saveCourse(c);
    await storage.saveCourse(c);
    await _afterChange();
  }

  Future<void> saveClassSlot(ClassSlot s, {Course? course}) async {
    if (course != null) {
      courses.saveCourse(course);
      await storage.saveCourse(course);
    }
    courses.saveSlot(s);
    await storage.saveSlot(s);
    await _afterChange();
  }

  Future<void> deleteClassSlot(String id) async {
    courses.removeSlot(id);
    await storage.deleteSlot(id);
    await _afterChange();
  }

  Future<void> deleteCourse(String id) async {
    // Reassign tasks from the deleted course to 'other'.
    for (Task t in tasks.items) {
      if (t.courseId == id) t.courseId = 'other';
    }
    courses.removeCourse(id);
    await storage.deleteCourse(id); // cascades to class_slots
    await _afterChange();
  }

  Future<void> moveClassSlot(
    String id,
    int weekday,
    int startMin,
    int endMin,
  ) async {
    final ClassSlot? moved = courses.moveSlot(id, weekday, startMin, endMin);
    if (moved != null) await storage.saveSlot(moved);
    await _afterChange();
  }

  // Settings
  Future<void> settingsChanged() async {
    await storage.saveSettings(settings.value);
    await _afterChange();
  }

  Future<void> updateSettings(
    void Function(AppSettings settings) change,
  ) async {
    settings.update(change);
    await settingsChanged();
  }

  /// Requests notification permission once on first launch, then schedules reminders.
  Future<void> requestNotificationsOnce() async {
    if (settings.value.askedNotifications) return;
    settings.update((s) => s.askedNotifications = true);
    try {
      await storage.saveSettings(settings.value);
      await storage.flush();
      await notifications.askPermission();
      await notifications.rescheduleAll(tasks.items, events.items);
    } catch (_) {
      // Ignore permission or scheduling errors on startup.
    }
  }

  // Sample data and reset
  Future<void> loadSampleData() {
    _clearUndo();
    return loadSampleDataInto(
      storage: storage,
      tasks: tasks,
      events: events,
      courses: courses,
      settings: settings,
      refresh: _saveAndRefresh,
    );
  }

  Future<void> clearAllData() async {
    _clearUndo();
    tasks.items.clear();
    events.items.clear();
    courses.courses.clear();
    courses.slots.clear();
    settings.value = AppSettings();
    await storage.clearAll();
    await storage.saveSettings(settings.value);
    await _saveAndRefresh();
  }
}

final AppController appController = AppController();
