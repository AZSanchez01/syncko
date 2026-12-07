import 'package:flutter/material.dart';
import 'package:kalender/kalender.dart';

import 'task.dart';

enum ItemType { course, event, task, draft }

class CalendarItem extends KalenderEvent {
  final ItemType type;
  final String sourceId; // id of Task, Event, or ClassSlot
  final String title;
  final Color color;
  final String subtitle; // room, location, or course name
  final bool isCompleted;
  final bool isAutoScheduled;
  final TaskStatus status;

  CalendarItem({
    super.id,
    required super.start,
    required super.end,
    super.interaction,
    required this.type,
    required this.sourceId,
    required this.title,
    required this.color,
    this.subtitle = '',
    this.isCompleted = false,
    this.isAutoScheduled = false,
    this.status = TaskStatus.onTrack,
  });

  @override
  CalendarItem copyWithData({required DateTime start, required DateTime end}) {
    return CalendarItem(
      start: start,
      end: end,
      type: type,
      sourceId: sourceId,
      title: title,
      color: color,
      subtitle: subtitle,
      isCompleted: isCompleted,
      isAutoScheduled: isAutoScheduled,
      status: status,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return super == other &&
        other is CalendarItem &&
        other.type == type &&
        other.sourceId == sourceId &&
        other.title == title &&
        other.color == color &&
        other.subtitle == subtitle &&
        other.isCompleted == isCompleted &&
        other.isAutoScheduled == isAutoScheduled &&
        other.status == status;
  }

  @override
  int get hashCode => Object.hash(
    super.hashCode,
    type,
    sourceId,
    title,
    color,
    subtitle,
    isCompleted,
    isAutoScheduled,
    status,
  );
}
