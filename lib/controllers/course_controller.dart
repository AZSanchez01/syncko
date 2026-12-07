import '../models/course.dart';
import '../models/time_slot.dart';

class CourseController {
  final List<Course> courses = [];
  final List<ClassSlot> slots = [];

  Course? findCourse(String id) {
    for (Course c in courses) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<ClassSlot> slotsOf(String courseId) {
    List<ClassSlot> list = [];
    for (ClassSlot s in slots) {
      if (s.courseId == courseId) {
        list.add(s);
      }
    }
    return list;
  }

  Course? removeCourse(String id) {
    slots.removeWhere((s) => s.courseId == id);
    int index = courses.indexWhere((c) => c.id == id);
    if (index >= 0) {
      return courses.removeAt(index);
    }
    return null;
  }

  ClassSlot? removeSlot(String id) {
    int index = slots.indexWhere((s) => s.id == id);
    if (index >= 0) {
      return slots.removeAt(index);
    }
    return null;
  }

  /// Moves a class slot. Returns the moved slot, or null when [id] is unknown.
  ClassSlot? moveSlot(String id, int weekday, int startMin, int endMin) {
    for (final ClassSlot s in slots) {
      if (s.id == id) {
        s.weekday = weekday;
        s.startMin = startMin;
        s.endMin = endMin;
        return s;
      }
    }
    return null;
  }

  void saveCourse(Course c) {
    int index = courses.indexWhere((item) => item.id == c.id);
    if (index >= 0) {
      courses[index] = c;
    } else {
      courses.add(c);
    }
  }

  void saveSlot(ClassSlot s) {
    int index = slots.indexWhere((item) => item.id == s.id);
    if (index >= 0) {
      slots[index] = s;
    } else {
      slots.add(s);
    }
  }

  /// Expand the weekly timetable into real dates between [from] and [to].
  List<ClassOccurrence> occurrencesBetween(DateTime from, DateTime to) {
    if (slots.isEmpty) return [];
    final courseById = {for (final c in courses) c.id: c};
    List<ClassOccurrence> list = [];
    DateTime day = DateTime(from.year, from.month, from.day);
    while (day.isBefore(to)) {
      for (ClassSlot slot in slots) {
        if (slot.weekday != day.weekday) continue;
        Course? course = courseById[slot.courseId];
        if (course == null) continue;
        list.add(
          ClassOccurrence(
            course: course,
            slot: slot,
            start: atMinutes(day, slot.startMin),
            end: atMinutes(day, slot.endMin),
          ),
        );
      }
      day = DateTime(day.year, day.month, day.day + 1);
    }
    return list;
  }
}
