import 'task.dart';
import 'time_slot.dart';

class ScheduleResult {
  final Map<String, TimeSlot> blocks = {};
  final Map<String, TaskStatus> statuses = {};
  final Map<String, String> reasons = {};
  int lateCount = 0;
}
