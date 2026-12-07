const List<int> defaultCourseColors = [
  0xFF7C9CFF,
  0xFF7FD9C4,
  0xFFE0A96D,
  0xFFC792EA,
  0xFFE57F84,
  0xFF8FBF7F,
  0xFF6FB7D9,
  0xFFD9A0C4,
];

class Course {
  String id;
  String name;
  int colorValue;

  Course({required this.id, required this.name, required this.colorValue});

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'colorValue': colorValue};
  }

  factory Course.fromMap(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as String,
      name: json['name'] as String,
      colorValue: json['colorValue'] as int,
    );
  }
}

class ClassSlot {
  String id;
  String courseId;
  int weekday; // 1 = Monday ... 7 = Sunday
  int startMin;
  int endMin;
  String room;

  ClassSlot({
    required this.id,
    required this.courseId,
    required this.weekday,
    required this.startMin,
    required this.endMin,
    this.room = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'courseId': courseId,
      'weekday': weekday,
      'startMin': startMin,
      'endMin': endMin,
      'room': room,
    };
  }

  factory ClassSlot.fromMap(Map<String, dynamic> json) {
    return ClassSlot(
      id: json['id'] as String,
      courseId: json['courseId'] as String,
      weekday: json['weekday'] as int,
      startMin: json['startMin'] as int,
      endMin: json['endMin'] as int,
      room: (json['room'] as String?) ?? '',
    );
  }
}

/// One real-date instance of a recurring class slot. Not saved to SQLite.
class ClassOccurrence {
  final Course course;
  final ClassSlot slot;
  final DateTime start;
  final DateTime end;

  ClassOccurrence({
    required this.course,
    required this.slot,
    required this.start,
    required this.end,
  });
}
