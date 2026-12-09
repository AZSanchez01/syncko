import '../models/app_settings.dart';
import '../models/course.dart';
import '../models/event.dart';
import '../models/priority.dart';
import '../models/schedule_result.dart';
import '../models/task.dart';
import '../models/time_slot.dart';

class _PassResult {
  Map<String, TimeSlot> placed = {};
  Set<String> late = {};
  Map<String, String> reasons = {};

  Set<String> get bad {
    Set<String> all = Set.of(late);
    all.addAll(reasons.keys);
    return all;
  }
}

class SchedulerController {
  // Returns the end datetime of the current planning window
  DateTime horizonEndFor(DateTime now, AppSettings settings) {
    DateTime start = roundUpToGrid(now);
    return DateTime(
      start.year,
      start.month,
      start.day + settings.cutoffWeeks * 7 + 1,
    );
  }

  // Find busy time slots (events, classes, fixed tasks)
  List<TimeSlot> _collectBusy(
    List<Task> tasks,
    List<Event> events,
    List<ClassOccurrence> classes,
    AppSettings settings,
  ) {
    List<TimeSlot> busy = [];
    for (Event e in events) {
      Duration gap = Duration(minutes: e.bufferMin);
      busy.add(TimeSlot(e.start.subtract(gap), e.end.add(gap)));
    }
    Duration classGap = Duration(minutes: settings.classGapMin);
    for (ClassOccurrence c in classes) {
      busy.add(TimeSlot(c.start.subtract(classGap), c.end.add(classGap)));
    }
    for (Task t in tasks) {
      if (t.scheduledStart == null || t.scheduledEnd == null) continue;
      if (t.isCompleted) {
        DateTime end = t.scheduledEnd!;
        if (t.completedAt != null && t.completedAt!.isBefore(end)) {
          end = t.completedAt!;
        }
        if (end.isAfter(t.scheduledStart!)) {
          busy.add(TimeSlot(t.scheduledStart!, end));
        }
      } else if (!t.autoSchedule) {
        busy.add(TimeSlot(t.scheduledStart!, t.scheduledEnd!));
      }
    }
    return busy;
  }

  // Merge or connect busy timeslots (e.g. course A(start, end) and B(start, end) => (A.start, B.end))
  List<TimeSlot> _mergeSlots(List<TimeSlot> slots) {
    slots.sort((a, b) => a.start.compareTo(b.start));
    List<TimeSlot> merged = [];
    for (TimeSlot s in slots) {
      if (merged.isNotEmpty && !s.start.isAfter(merged.last.end)) {
        if (s.end.isAfter(merged.last.end)) {
          merged[merged.length - 1] = TimeSlot(merged.last.start, s.end);
        }
      } else {
        merged.add(s);
      }
    }
    return merged;
  }

  // Builds available scheduling windows for each day up to end of window
  List<TimeSlot> _buildHours(
    AppSettings settings,
    DateTime start,
    DateTime horizonEnd,
  ) {
    List<TimeSlot> hours = [];
    DateTime day = DateTime(start.year, start.month, start.day);
    while (day.isBefore(horizonEnd)) {
      DayHours h = settings.hoursFor(day.weekday);
      if (h.enabled && h.endMin > h.startMin) {
        DateTime s = atMinutes(day, h.startMin);
        DateTime e = atMinutes(day, h.endMin);
        if (s.isBefore(start)) s = start;
        if (e.isAfter(s)) hours.add(TimeSlot(s, e));
      }
      day = DateTime(day.year, day.month, day.day + 1);
    }
    return hours;
  }

  // Removes busy blocks from schedule window
  List<TimeSlot> _subtract(List<TimeSlot> hours, List<TimeSlot> busy) {
    List<TimeSlot> free = [];
    for (TimeSlot h in hours) {
      DateTime cursor = h.start;
      for (TimeSlot b in busy) {
        if (!b.end.isAfter(cursor)) continue;
        if (!b.start.isBefore(h.end)) break;
        if (b.start.isAfter(cursor)) free.add(TimeSlot(cursor, b.start));
        if (b.end.isAfter(cursor)) cursor = b.end;
      }
      if (cursor.isBefore(h.end)) free.add(TimeSlot(cursor, h.end));
    }
    return free;
  }

  // Compare by priority > due datetime > creation time > task ID 
  int _compareTasks(Task a, Task b) {
    if (a.priority.index != b.priority.index) {
      return a.priority.index.compareTo(b.priority.index);
    }
    bool aNoDue = a.dueAt == null;
    bool bNoDue = b.dueAt == null;
    if (aNoDue != bNoDue) return aNoDue ? 1 : -1;
    if (!aNoDue) {
      int byDue = a.dueAt!.compareTo(b.dueAt!);
      if (byDue != 0) return byDue;
    }
    int byCreated = a.createdAt.compareTo(b.createdAt);
    if (byCreated != 0) return byCreated;
    return a.id.compareTo(b.id);
  }

  // Filter and sort through tasks
  ScheduleResult buildSchedule({
    required List<Task> tasks,
    required List<Event> events,
    required List<ClassOccurrence> classes,
    required AppSettings settings,
    required DateTime now,
  }) {
    DateTime start = roundUpToGrid(now);
    DateTime horizonEnd = horizonEndFor(now, settings);
    ScheduleResult result = ScheduleResult();

    // Compute free slots from scheduling hours minus busy blocks
    List<TimeSlot> busy = _mergeSlots(
      _collectBusy(tasks, events, classes, settings),
    );
    List<TimeSlot> hours = _buildHours(settings, start, horizonEnd);
    List<TimeSlot> free = _subtract(hours, busy);

    // Filter and sort tasks that need scheduling
    List<Task> queue = [];
    for (Task t in tasks) {
      if (t.isCompleted || !t.autoSchedule) continue;
      DateTime? due = t.dueAt;
      if (due != null && due.isAfter(horizonEnd)) {
        result.reasons[t.id] = 'Due after your planning window. It will be scheduled automatically when it gets closer.';
        result.statuses[t.id] = TaskStatus.unscheduled;
        continue;
      }
      if (due != null &&
          t.startAfter != null &&
          due.isAfter(start) &&
          !t.startAfter!.isBefore(due)) {
        result.reasons[t.id] = 'The start time is not before the due time.';
        result.statuses[t.id] = TaskStatus.unscheduled;
        continue;
      }
      queue.add(t);
    }
    queue.sort(_compareTasks);

    // Run front-load first, then try balanced mode if enabled
    Map<String, int> baseLoad = _baseLoad(tasks);
    _PassResult frontLoad = _runPass(
      queue,
      free,
      start,
      horizonEnd,
      settings,
      false,
      {},
      baseLoad,
    );
    _PassResult chosen = frontLoad;

    if (settings.workload == WorkloadMode.balanced) {
      chosen = _balancedWithSafetyNet(
        queue,
        free,
        start,
        horizonEnd,
        settings,
        baseLoad,
        frontLoad,
      );
    }

    // Record scheduled blocks and statuses
    for (Task t in queue) {
      TimeSlot? slot = chosen.placed[t.id];
      if (slot == null) {
        result.reasons[t.id] = chosen.reasons[t.id] ?? 'No free slot is long enough. Try a shorter duration or widen your scheduling hours.';
        result.statuses[t.id] = TaskStatus.unscheduled;
      } else {
        result.blocks[t.id] = slot;
        result.statuses[t.id] = statusFor(
          slot.end,
          t.dueAt,
          settings.bufferDays,
        );
      }
    }
    for (Task t in tasks) {
      // Fixed tasks keep their time, just refresh status
      if (!t.isCompleted && !t.autoSchedule && t.scheduledEnd != null) {
        result.statuses[t.id] = statusFor(
          t.scheduledEnd!,
          t.dueAt,
          settings.bufferDays,
        );
      }
    }
    for (TaskStatus s in result.statuses.values) {
      if (s == TaskStatus.late) result.lateCount++;
    }
    return result;
  }
  
  // Runs scheduling placement using frontload mode
  _PassResult _runPass(
    List<Task> queue,
    List<TimeSlot> freeAtStart,
    DateTime now,
    DateTime horizonEnd,
    AppSettings settings,
    bool balanced,
    Set<String> urgent,
    Map<String, int> baseLoad,
  ) {
    _PassResult pass = _PassResult();
    List<TimeSlot> free = List.of(freeAtStart);
    Map<String, int> load = Map.of(baseLoad);
    Duration bufferPeriod = Duration(days: settings.bufferDays);

    for (Task t in queue) {
      int minutes = _roundUpMinutes(t.durationMin);
      DateTime lo = now;
      if (t.startAfter != null && t.startAfter!.isAfter(now)) {
        lo = t.startAfter!;
      }
      DateTime hi = t.dueAt ?? horizonEnd;

      // Urgent tasks are always front-loaded
      bool isUrgent =
          t.priority == TaskPriority.urgent ||
          urgent.contains(t.id) ||
          !hi.isAfter(now.add(bufferPeriod));

      DateTime? start;
      if (balanced && !isUrgent && t.dueAt != null && lo.isBefore(hi)) {
        start = _pickBalancedStart(free, load, lo, hi, minutes, bufferPeriod);
      }
      if (start == null && lo.isBefore(hi)) {
        start = _firstFit(free, lo, hi, minutes);
      }

      // Fall back to placing after the deadline if no earlier slot fits
      bool isLate = false;
      if (start == null) {
        DateTime from = lo.isAfter(hi) ? lo : hi;
        start = _firstFit(free, from, horizonEnd, minutes);
        isLate = true;
      }

      if (start == null) {
        pass.reasons[t.id] = 'No free slot is long enough. Try a shorter duration or widen your scheduling hours.';
        continue;
      }

      DateTime end = start.add(Duration(minutes: minutes));
      free = _removeBlock(free, start, end);
      String key = dayKey(start);
      load[key] = (load[key] ?? 0) + minutes;
      pass.placed[t.id] = TimeSlot(start, end);
      if (isLate && t.dueAt != null) pass.late.add(t.id);
    }
    return pass;
  }

  // Runs scheduling placement using balanced mode
  // Baseline: Frontload
  // Attempt three balanced mode schedules. Choose either baseline or the schedule with lowest number of late tasks
  _PassResult _balancedWithSafetyNet(
    List<Task> queue,
    List<TimeSlot> free,
    DateTime now,
    DateTime horizonEnd,
    AppSettings settings,
    Map<String, int> baseLoad,
    _PassResult frontLoad,
  ) {
    Set<String> urgent = {};
    for (int attempt = 0; attempt < 3; attempt++) {
      _PassResult balanced = _runPass(
        queue,
        free,
        now,
        horizonEnd,
        settings,
        true,
        urgent,
        baseLoad,
      );
      Set<String> worse = balanced.bad.difference(frontLoad.bad);
      if (worse.isEmpty) return balanced;

      // If balancing caused missed/unscheduled tasks, front-load them and retry
      DateTime latestDue = now;
      int worstTier = 0;
      for (Task t in queue) {
        if (!worse.contains(t.id)) continue;
        DateTime due = t.dueAt ?? horizonEnd;
        if (due.isAfter(latestDue)) latestDue = due;
        if (t.priority.index > worstTier) worstTier = t.priority.index;
      }
      for (Task t in queue) {
        DateTime due = t.dueAt ?? horizonEnd;
        bool dueSoonEnough = !due.isAfter(latestDue);
        if (worse.contains(t.id) ||
            (dueSoonEnough && t.priority.index <= worstTier)) {
          urgent.add(t.id);
        }
      }
    }
    return frontLoad;
  }

  // Picks the earliest fitting start on the lightest-loaded day
  DateTime? _pickBalancedStart(
    List<TimeSlot> free,
    Map<String, int> load,
    DateTime lo,
    DateTime hi,
    int minutes,
    Duration bufferPeriod,
  ) {
    // Prefer finishing before the buffer window when possible
    DateTime windowEnd = hi.subtract(bufferPeriod);
    if (!windowEnd.isAfter(lo) ||
        _firstFit(free, lo, windowEnd, minutes) == null) {
      windowEnd = hi;
    }

    Map<String, DateTime> startOfDay = {};
    for (TimeSlot f in free) {
      DateTime s = roundUpToGrid(f.start.isAfter(lo) ? f.start : lo);
      DateTime limit = f.end.isBefore(windowEnd) ? f.end : windowEnd;
      if (s.add(Duration(minutes: minutes)).isAfter(limit)) continue;
      String key = dayKey(s);
      if (!startOfDay.containsKey(key)) startOfDay[key] = s;
    }
    if (startOfDay.isEmpty) return null;

    String? bestKey;
    for (String key in startOfDay.keys) {
      if (bestKey == null) {
        bestKey = key;
        continue;
      }
      int loadHere = load[key] ?? 0;
      int loadBest = load[bestKey] ?? 0;
      if (loadHere < loadBest ||
          (loadHere == loadBest && key.compareTo(bestKey) < 0)) {
        bestKey = key;
      }
    }
    return startOfDay[bestKey];
  }

  // Returns the earliest start in [lo, hi] that fits [minutes]
  DateTime? _firstFit(
    List<TimeSlot> free,
    DateTime lo,
    DateTime hi,
    int minutes,
  ) {
    for (TimeSlot f in free) {
      DateTime s = roundUpToGrid(f.start.isAfter(lo) ? f.start : lo);
      DateTime limit = f.end.isBefore(hi) ? f.end : hi;
      if (!s.add(Duration(minutes: minutes)).isAfter(limit)) return s;
    }
    return null;
  }

  // Removes [start, end) from the free slot list
  List<TimeSlot> _removeBlock(
    List<TimeSlot> free,
    DateTime start,
    DateTime end,
  ) {
    List<TimeSlot> result = [];
    for (TimeSlot f in free) {
      bool noOverlap = !end.isAfter(f.start) || !start.isBefore(f.end);
      if (noOverlap) {
        result.add(f);
        continue;
      }
      if (f.start.isBefore(start)) result.add(TimeSlot(f.start, start));
      if (end.isBefore(f.end)) result.add(TimeSlot(end, f.end));
    }
    return result;
  }

  int _roundUpMinutes(int minutes) {
    if (minutes < gridMinutes) return gridMinutes;
    return ((minutes + gridMinutes - 1) ~/ gridMinutes) * gridMinutes;
  }

  // Minutes already scheduled per day from fixed and completed tasks
  Map<String, int> _baseLoad(List<Task> tasks) {
    Map<String, int> load = {};
    for (Task t in tasks) {
      if (t.scheduledStart == null || t.scheduledEnd == null) continue;
      if (t.isCompleted || !t.autoSchedule) {
        String key = dayKey(t.scheduledStart!);
        load[key] =
            (load[key] ?? 0) +
            t.scheduledEnd!.difference(t.scheduledStart!).inMinutes;
      }
    }
    return load;
  }

  // Marks task as late, due soon, or on track
  TaskStatus statusFor(DateTime end, DateTime? due, int bufferDays) {
    if (due == null) return TaskStatus.onTrack;
    if (end.isAfter(due)) return TaskStatus.late;
    if (end.isAfter(due.subtract(Duration(days: bufferDays)))) {
      return TaskStatus.dueSoon;
    }
    return TaskStatus.onTrack;
  }
}
