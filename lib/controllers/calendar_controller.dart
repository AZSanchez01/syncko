import 'package:flutter/material.dart';
import 'package:kalender/kalender.dart';

import '../models/calendar_item.dart';
import '../models/course.dart';
import '../models/event.dart';
import '../models/task.dart';
import '../models/time_slot.dart';

/// MyCourses shows one fixed week. Monday 1 Jan 2024 is a Monday.
final DateTime referenceMonday = DateTime(2024, 1, 1);

class CalendarController {
  final DefaultEventsController weekEvents = DefaultEventsController(); // classes + events + tasks
  final DefaultEventsController monthEvents = DefaultEventsController(); // events + tasks (NO classes)
  final DefaultEventsController courseEvents = DefaultEventsController(); // classes in reference week

  void refresh({
    required List<Task> tasks,
    required List<Event> events,
    required List<ClassOccurrence> occurrences,
    required List<ClassSlot> slots,
    required List<Course> courses,
  }) {
    List<CalendarItem> eventItems = [];
    for (Event e in events) {
      eventItems.add(
        CalendarItem(
          start: e.start,
          end: e.end,
          type: ItemType.event,
          sourceId: e.id,
          title: e.title,
          color: Color(e.colorValue),
          subtitle: e.location,
        ),
      );
    }

    List<CalendarItem> taskItems = [];
    for (Task t in tasks) {
      if (t.scheduledStart == null || t.scheduledEnd == null) continue;
      taskItems.add(
        CalendarItem(
          start: t.scheduledStart!,
          end: t.scheduledEnd!,
          type: ItemType.task,
          sourceId: t.id,
          title: t.title,
          color: _courseColor(t.courseId, courses),
          subtitle: _courseName(t.courseId, courses),
          isCompleted: t.isCompleted,
          isAutoScheduled: t.autoSchedule,
          status: t.status,
          interaction: t.isCompleted ? EventInteraction.allowNone() : null,
        ),
      );
    }

    List<CalendarItem> classItems = [];
    for (ClassOccurrence o in occurrences) {
      classItems.add(
        CalendarItem(
          start: o.start,
          end: o.end,
          type: ItemType.course,
          sourceId: o.slot.id,
          title: o.course.name,
          color: Color(o.course.colorValue),
          subtitle: o.slot.room,
          interaction:
              EventInteraction.allowNone(), // edit classes in MyCourses tab
        ),
      );
    }

    List<CalendarItem> timetable = [];
    for (ClassSlot s in slots) {
      Course? c = _findCourse(s.courseId, courses);
      if (c == null) continue;
      DateTime day = DateTime(
        referenceMonday.year,
        referenceMonday.month,
        referenceMonday.day + s.weekday - 1,
      );
      timetable.add(
        CalendarItem(
          start: atMinutes(day, s.startMin),
          end: atMinutes(day, s.endMin),
          type: ItemType.course,
          sourceId: s.id,
          title: c.name,
          color: Color(c.colorValue),
          subtitle: s.room,
        ),
      );
    }

    List<CalendarItem> allWeek = [];
    allWeek.addAll(classItems);
    allWeek.addAll(eventItems);
    allWeek.addAll(taskItems);

    List<CalendarItem> allMonth = [];
    allMonth.addAll(eventItems);
    allMonth.addAll(taskItems);

    _fill(weekEvents, allWeek);
    _fill(monthEvents, allMonth);
    _fill(courseEvents, timetable);
  }

  void _fill(DefaultEventsController controller, List<CalendarItem> items) {
    controller.replaceEvents(items);
  }

  Color _courseColor(String courseId, List<Course> courses) {
    Course? c = _findCourse(courseId, courses);
    if (c != null) return Color(c.colorValue);
    return const Color(0xFF7C9CFF); // default neutral primary
  }

  String _courseName(String courseId, List<Course> courses) {
    Course? c = _findCourse(courseId, courses);
    if (c != null) return c.name;
    return 'Other';
  }

  Course? _findCourse(String courseId, List<Course> courses) {
    for (Course c in courses) {
      if (c.id == courseId) return c;
    }
    return null;
  }
}
