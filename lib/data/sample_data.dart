import '../controllers/course_controller.dart';
import '../controllers/event_controller.dart';
import '../controllers/settings_controller.dart';
import '../controllers/storage_controller.dart';
import '../controllers/task_controller.dart';
import '../models/app_settings.dart';
import '../models/course.dart';
import '../models/event.dart';
import '../models/priority.dart';
import '../models/task.dart';
import '../models/task_category.dart';

/// Clears storage and loads sample courses, events, and tasks.
Future<void> loadSampleDataInto({
  required StorageController storage,
  required TaskController tasks,
  required EventController events,
  required CourseController courses,
  required SettingsController settings,
  required Future<void> Function() refresh,
}) async {
  await storage.clearAll();

  tasks.items.clear();
  events.items.clear();
  courses.courses.clear();
  courses.slots.clear();
  settings.value = AppSettings(
    autoRebalance: false,
    sampleLoaded: true,
    askedNotifications: settings.value.askedNotifications,
  );

  final now = DateTime.now();
  final monday = now.subtract(Duration(days: now.weekday - DateTime.monday));

  final appDev = Course(id: 'c_appdev', name: 'AppDev', colorValue: 0xFF6FB7D9);
  final spanish = Course(
    id: 'c_spanish',
    name: 'Spanish',
    colorValue: 0xFF7FD9C4,
  );
  final ethics = Course(id: 'c_ethics', name: 'Ethics', colorValue: 0xFF7C9CFF);
  final progLang = Course(
    id: 'c_proglang',
    name: 'Programming Languages',
    colorValue: 0xFFE57F84,
  );
  final softEng = Course(
    id: 'c_softeng',
    name: 'SoftEng',
    colorValue: 0xFFC792EA,
  );
  final ais = Course(id: 'c_ais', name: 'AIS', colorValue: 0xFFE0A96D);

  final sampleCourses = [appDev, spanish, ethics, progLang, softEng, ais];
  for (final course in sampleCourses) {
    courses.saveCourse(course);
    await storage.saveCourse(course);
  }

  final sampleSlots = <ClassSlot>[
    for (final weekday in [
      DateTime.monday,
      DateTime.wednesday,
      DateTime.friday,
    ]) ...[
      ClassSlot(
        id: 's_appdev_$weekday',
        courseId: appDev.id,
        weekday: weekday,
        startMin: 7 * 60,
        endMin: 8 * 60 + 30,
      ),
      ClassSlot(
        id: 's_spanish_$weekday',
        courseId: spanish.id,
        weekday: weekday,
        startMin: 8 * 60 + 30,
        endMin: 10 * 60,
      ),
      ClassSlot(
        id: 's_ethics_$weekday',
        courseId: ethics.id,
        weekday: weekday,
        startMin: 10 * 60,
        endMin: 11 * 60 + 30,
      ),
    ],
    for (final weekday in [DateTime.tuesday, DateTime.thursday]) ...[
      ClassSlot(
        id: 's_proglang_$weekday',
        courseId: progLang.id,
        weekday: weekday,
        startMin: 7 * 60,
        endMin: 8 * 60 + 30,
      ),
      ClassSlot(
        id: 's_softeng_$weekday',
        courseId: softEng.id,
        weekday: weekday,
        startMin: 8 * 60 + 30,
        endMin: 10 * 60,
      ),
      ClassSlot(
        id: 's_ais_$weekday',
        courseId: ais.id,
        weekday: weekday,
        startMin: 10 * 60,
        endMin: 11 * 60 + 30,
      ),
    ],
  ];
  for (final slot in sampleSlots) {
    courses.saveSlot(slot);
    await storage.saveSlot(slot);
  }

  final saturday = monday.add(const Duration(days: 5));
  final twWorkshop = Event(
    id: 'e_tw_workshop',
    title: 'TW Workshop',
    start: DateTime(saturday.year, saturday.month, saturday.day, 14, 0),
    end: DateTime(saturday.year, saturday.month, saturday.day, 18, 0),
    colorValue: 0xFF8FBF7F,
    location: 'Workshop Hall',
  );
  events.add(twWorkshop);
  await storage.saveEvent(twWorkshop);

  DateTime dueInDays(int days) {
    final date = DateTime(now.year, now.month, now.day + days);
    return DateTime(date.year, date.month, date.day, 23, 59);
  }

  final sampleDay = monday.add(const Duration(days: 4)); // Friday
  final sampleTasks = <Task>[
    Task(
      id: 't_myproject',
      title: 'MyProject',
      courseId: softEng.id,
      priority: TaskPriority.normal,
      category: TaskCategory.project,
      autoSchedule: true,
      durationMin: 180,
      scheduledStart: DateTime(
        sampleDay.year,
        sampleDay.month,
        sampleDay.day,
        13,
        0,
      ),
      scheduledEnd: DateTime(
        sampleDay.year,
        sampleDay.month,
        sampleDay.day,
        16,
        0,
      ),
      dueAt: dueInDays(5),
      createdAt: now,
      remind: true,
    ),
    Task(
      id: 't_examreading',
      title: 'ExamReading',
      courseId: ethics.id,
      priority: TaskPriority.normal,
      category: TaskCategory.exam,
      autoSchedule: true,
      durationMin: 120,
      scheduledStart: DateTime(
        sampleDay.year,
        sampleDay.month,
        sampleDay.day,
        16,
        0,
      ),
      scheduledEnd: DateTime(
        sampleDay.year,
        sampleDay.month,
        sampleDay.day,
        18,
        0,
      ),
      dueAt: dueInDays(4),
      createdAt: now,
      remind: true,
    ),
    Task(
      id: 't_myassignment',
      title: 'MyAssignment',
      courseId: appDev.id,
      priority: TaskPriority.high,
      category: TaskCategory.assignment,
      autoSchedule: true,
      durationMin: 120,
      scheduledStart: DateTime(
        sampleDay.year,
        sampleDay.month,
        sampleDay.day,
        18,
        0,
      ),
      scheduledEnd: DateTime(
        sampleDay.year,
        sampleDay.month,
        sampleDay.day,
        20,
        0,
      ),
      dueAt: dueInDays(3),
      createdAt: now,
      remind: true,
    ),
  ];

  for (final task in sampleTasks) {
    tasks.add(task);
  }
  await storage.saveTasks(tasks.items);
  await storage.saveSettings(settings.value);
  await storage.flush();
  await refresh();
}
