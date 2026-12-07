import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/app_settings.dart';
import '../models/course.dart';
import '../models/event.dart';
import '../models/task.dart';
import 'course_controller.dart';
import 'event_controller.dart';
import 'settings_controller.dart';
import 'task_controller.dart';

class StorageController {
  Database? _db;
  bool get isReady => _db != null;

  /// Opens the SQLite database. Background isolates should pass
  /// `singleInstance: false, readOnly: true` to avoid closing the main DB.
  Future<void> open({bool singleInstance = true, bool readOnly = false}) async {
    try {
      String dbPath = join(await getDatabasesPath(), 'study_flow.db');
      if (readOnly) {
        _db = await openDatabase(
          dbPath,
          readOnly: true,
          singleInstance: singleInstance,
        );
      } else {
        _db = await openDatabase(
          dbPath,
          version: 1,
          singleInstance: singleInstance,
          onConfigure: (db) async {
            await db.execute(
              'PRAGMA foreign_keys = ON',
            ); // makes ON DELETE CASCADE work
          },
          onCreate: _createTables,
          onUpgrade: _upgradeTables,
        );
      }
    } catch (e, stackTrace) {
      debugPrint('Could not open the database: $e');
      debugPrint('Database open stack trace:\n$stackTrace');
    }
  }

  Future<void> close() async {
    await flush();
    await _db?.close();
    _db = null;
  }

  /// Flushes web IndexedDB storage so writes persist before the tab closes.
  Future<void> flush() async {
    if (!kIsWeb || _db == null) return;
    await databaseFactory.readDatabaseBytes(_db!.path);
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE courses (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        colorValue INTEGER NOT NULL
      );
    ''');
    await db.execute('''
      CREATE TABLE class_slots (
        id TEXT PRIMARY KEY,
        courseId TEXT NOT NULL,
        weekday INTEGER NOT NULL,
        startMin INTEGER NOT NULL,
        endMin INTEGER NOT NULL,
        room TEXT NOT NULL DEFAULT '',
        FOREIGN KEY (courseId) REFERENCES courses(id) ON DELETE CASCADE
      );
    ''');
    await db.execute('''
      CREATE TABLE events (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        startAt TEXT NOT NULL,
        endAt TEXT NOT NULL,
        colorValue INTEGER NOT NULL,
        location TEXT NOT NULL DEFAULT '',
        notes TEXT NOT NULL DEFAULT '',
        bufferMin INTEGER NOT NULL DEFAULT 0,
        remind INTEGER NOT NULL DEFAULT 1
      );
    ''');
    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        courseId TEXT NOT NULL DEFAULT 'other',
        priority TEXT NOT NULL,
        category TEXT NOT NULL,
        autoSchedule INTEGER NOT NULL,
        durationMin INTEGER NOT NULL,
        scheduledStart TEXT,
        scheduledEnd TEXT,
        dueAt TEXT,
        startAfter TEXT,
        isCompleted INTEGER NOT NULL DEFAULT 0,
        completedAt TEXT,
        status TEXT NOT NULL,
        statusNote TEXT NOT NULL DEFAULT '',
        remind INTEGER NOT NULL DEFAULT 1,
        notes TEXT NOT NULL DEFAULT '',
        createdAt TEXT NOT NULL
      );
    ''');
    await db.execute(
      'CREATE INDEX idx_tasks_scheduled ON tasks(scheduledStart);',
    );
    await db.execute('CREATE INDEX idx_tasks_due ON tasks(dueAt);');
    await db.execute(
      'CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL);',
    );
  }

  Future<void> _upgradeTables(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Version 1 is initial schema.
  }

  // Load
  Future<void> loadAll(
    TaskController tasks,
    EventController events,
    CourseController courses,
    SettingsController settings,
  ) async {
    if (_db == null) return;

    final courseRows = await _db!.query('courses');
    for (Map<String, Object?> row in courseRows) {
      courses.courses.add(Course.fromMap(row));
    }

    final slotRows = await _db!.query('class_slots');
    for (Map<String, Object?> row in slotRows) {
      courses.slots.add(ClassSlot.fromMap(row));
    }

    final eventRows = await _db!.query('events');
    for (Map<String, Object?> row in eventRows) {
      events.items.add(Event.fromMap(row));
    }

    final taskRows = await _db!.query('tasks');
    for (Map<String, Object?> row in taskRows) {
      try {
        tasks.items.add(Task.fromMap(row));
      } catch (e) {
        debugPrint('Skipped a bad task row: $e');
      }
    }

    final settingRows = await _db!.query('settings');
    Map<String, String> map = {};
    for (Map<String, Object?> row in settingRows) {
      map[row['key'] as String] = row['value'] as String;
    }
    if (map.isNotEmpty) {
      settings.value = AppSettings.fromMap(map);
    }
  }

  // Tasks
  Future<void> saveTasks(List<Task> list) async {
    if (_db == null || list.isEmpty) return;
    Batch batch = _db!.batch();
    for (Task t in list) {
      batch.insert(
        'tasks',
        t.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> deleteTask(String id) async {
    await _db?.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  // Events
  Future<void> saveEvent(Event e) async {
    await _db?.insert(
      'events',
      e.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteEvent(String id) async {
    await _db?.delete('events', where: 'id = ?', whereArgs: [id]);
  }

  // Courses and classes
  Future<void> saveCourse(Course c) async {
    final db = _db;
    if (db == null) return;

    // Update in place instead of REPLACE so class_slots aren't cascade-deleted.
    await db.transaction((txn) async {
      final updated = await txn.update(
        'courses',
        {'name': c.name, 'colorValue': c.colorValue},
        where: 'id = ?',
        whereArgs: [c.id],
      );

      if (updated == 0) {
        await txn.insert('courses', c.toMap());
      }
    });
  }

  Future<void> deleteCourse(String id) async {
    await _db?.delete('courses', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> saveSlot(ClassSlot s) async {
    await _db?.insert(
      'class_slots',
      s.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteSlot(String id) async {
    await _db?.delete('class_slots', where: 'id = ?', whereArgs: [id]);
  }

  // Settings
  Future<void> saveSettings(AppSettings s) async {
    if (_db == null) return;
    Batch batch = _db!.batch();
    s.toMap().forEach((key, value) {
      batch.insert('settings', {
        'key': key,
        'value': value,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
    await batch.commit(noResult: true);
  }

  Future<void> clearAll() async {
    if (_db == null) return;
    Batch batch = _db!.batch();
    for (String table in [
      'tasks',
      'events',
      'class_slots',
      'courses',
      'settings',
    ]) {
      batch.delete(table);
    }
    await batch.commit(noResult: true);
  }
}
