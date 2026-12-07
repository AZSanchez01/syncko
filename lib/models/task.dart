import 'priority.dart';
import 'task_category.dart';
import 'time_slot.dart';

enum TaskStatus {
  onTrack,
  dueSoon,
  late,
  unscheduled,
} // green, orange, red, gray

class Task {
  String id;
  String title;
  String courseId; // 'other' means no course
  TaskPriority priority;
  TaskCategory category;
  bool autoSchedule; // true: scheduler picks time. false: fixed time.
  int durationMin; // used when autoSchedule is true
  DateTime? scheduledStart;
  DateTime? scheduledEnd;
  DateTime? dueAt; // deadline (optional)
  DateTime? startAfter; // "can be started on...", null means now
  bool isCompleted;
  DateTime? completedAt;
  TaskStatus status;
  String statusNote; // reason text when unscheduled, else ''
  bool remind;
  String notes;
  DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    this.courseId = 'other',
    this.priority = TaskPriority.normal,
    this.category = TaskCategory.other,
    this.autoSchedule = true,
    this.durationMin = 60,
    this.scheduledStart,
    this.scheduledEnd,
    this.dueAt,
    this.startAfter,
    this.isCompleted = false,
    this.completedAt,
    this.status = TaskStatus.onTrack,
    this.statusNote = '',
    this.remind = true,
    this.notes = '',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'courseId': courseId,
      'priority': priority.name,
      'category': category.name,
      'autoSchedule': autoSchedule ? 1 : 0,
      'durationMin': durationMin,
      'scheduledStart': dateToText(scheduledStart),
      'scheduledEnd': dateToText(scheduledEnd),
      'dueAt': dateToText(dueAt),
      'startAfter': dateToText(startAfter),
      'isCompleted': isCompleted ? 1 : 0,
      'completedAt': dateToText(completedAt),
      'status': status.name,
      'statusNote': statusNote,
      'remind': remind ? 1 : 0,
      'notes': notes,
      'createdAt': dateToText(createdAt),
    };
  }

  factory Task.fromMap(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      courseId: (json['courseId'] as String?) ?? 'other',
      priority: TaskPriority.values.firstWhere(
        (p) => p.name == json['priority'],
        orElse: () => TaskPriority.normal,
      ),
      category: TaskCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => TaskCategory.other,
      ),
      autoSchedule: json['autoSchedule'] == 1,
      durationMin: (json['durationMin'] as int?) ?? 60,
      scheduledStart: dateFromText(json['scheduledStart']),
      scheduledEnd: dateFromText(json['scheduledEnd']),
      dueAt: dateFromText(json['dueAt']),
      startAfter: dateFromText(json['startAfter']),
      isCompleted: json['isCompleted'] == 1,
      completedAt: dateFromText(json['completedAt']),
      status: TaskStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => TaskStatus.onTrack,
      ),
      statusNote: (json['statusNote'] as String?) ?? '',
      remind: json['remind'] == 1,
      notes: (json['notes'] as String?) ?? '',
      createdAt: dateFromText(json['createdAt']) ?? DateTime.now(),
    );
  }
}
