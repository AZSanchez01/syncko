import '../models/priority.dart';
import '../models/schedule_result.dart';
import '../models/task.dart';

class TaskController {
  final List<Task> items = [];

  Task? findById(String id) {
    for (Task t in items) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Ensures every task has a due date and reminders enabled.
  void ensureRemindersAndDueDates() {
    final now = DateTime.now();
    final fallback = DateTime(now.year, now.month, now.day + 1, 23, 59);
    for (final task in items) {
      task.remind = true;
      task.dueAt ??= fallback;
    }
  }

  void add(Task task) {
    int index = items.indexWhere((t) => t.id == task.id);
    if (index >= 0) {
      items[index] = task;
    } else {
      items.add(task);
    }
  }

  Task? remove(String id) {
    int index = items.indexWhere((t) => t.id == id);
    if (index >= 0) {
      return items.removeAt(index);
    }
    return null;
  }

  /// Flips completion for [id]. Returns false when the task is unknown.
  bool toggleDone(String id) {
    final Task? t = findById(id);
    if (t == null) return false;
    t.isCompleted = !t.isCompleted;
    t.completedAt = t.isCompleted ? DateTime.now() : null;
    return true;
  }

  /// Updates a task after dragging or resizing it on the calendar.
  String? move(String id, DateTime start, DateTime end) {
    final Task? t = findById(id);
    if (t == null) return null;

    final int minutes = end.difference(start).inMinutes;
    final bool onlyResized =
        t.autoSchedule && t.scheduledStart != null && start == t.scheduledStart;

    String message = '';
    if (!onlyResized) {
      if (t.autoSchedule) message = 'Task pinned to this time.';
      t.autoSchedule = false; // dragging pins it
      t.scheduledStart = start;
      t.scheduledEnd = end;
    }
    t.durationMin = minutes;
    return message;
  }

  void applySchedule(ScheduleResult result) {
    for (Task t in items) {
      if (t.isCompleted) continue;

      if (t.autoSchedule) {
        final block = result.blocks[t.id];
        if (block != null) {
          t.scheduledStart = block.start;
          t.scheduledEnd = block.end;
          t.status = result.statuses[t.id] ?? TaskStatus.onTrack;
          t.statusNote = '';
        } else {
          t.scheduledStart = null;
          t.scheduledEnd = null;
          t.status = TaskStatus.unscheduled;
          t.statusNote = result.reasons[t.id] ?? 'No free slot is long enough. Try a shorter duration or widen your scheduling hours.';
        }
      } else {
        // Fixed task retains its times but updates status
        t.status = result.statuses[t.id] ?? TaskStatus.onTrack;
      }
    }
  }

  /// Incomplete tasks, optionally filtered, sorted nearest to farthest by scheduled time,
  /// unscheduled last, then by createdAt.
  List<Task> listFor(TaskPriority? filter) {
    List<Task> filtered = [];
    for (Task t in items) {
      if (t.isCompleted) continue;
      if (filter == null || t.priority == filter) {
        filtered.add(t);
      }
    }

    filtered.sort((a, b) {
      bool aHasStart = a.scheduledStart != null;
      bool bHasStart = b.scheduledStart != null;

      if (aHasStart && bHasStart) {
        int cmp = a.scheduledStart!.compareTo(b.scheduledStart!);
        if (cmp != 0) return cmp;
      } else if (aHasStart != bHasStart) {
        return aHasStart ? -1 : 1;
      }

      int createdCmp = a.createdAt.compareTo(b.createdAt);
      if (createdCmp != 0) return createdCmp;
      return a.id.compareTo(b.id);
    });

    return filtered;
  }

  List<Task> completedTasks() {
    List<Task> list = [];
    for (Task t in items) {
      if (t.isCompleted) list.add(t);
    }
    list.sort((a, b) {
      DateTime aDate = a.completedAt ?? a.createdAt;
      DateTime bDate = b.completedAt ?? b.createdAt;
      return bDate.compareTo(aDate); // latest completed first
    });
    return list;
  }

  List<Task> get lateTasks {
    List<Task> list = [];
    for (Task t in items) {
      if (!t.isCompleted && t.status == TaskStatus.late) {
        list.add(t);
      }
    }
    return list;
  }

  List<Task> get unscheduledTasks {
    List<Task> list = [];
    for (Task t in items) {
      if (!t.isCompleted && t.status == TaskStatus.unscheduled) {
        list.add(t);
      }
    }
    return list;
  }
}
