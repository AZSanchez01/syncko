enum TaskPriority { urgent, high, normal, low } // index 0 = most important

String priorityLabel(TaskPriority p) {
  if (p == TaskPriority.urgent) return 'Urgent';
  if (p == TaskPriority.high) return 'High';
  if (p == TaskPriority.low) return 'Low';
  return 'Normal';
}

/// How long before the deadline to remind.
List<Duration> reminderOffsets(TaskPriority priority) {
  List<int> days = [1]; // low
  if (priority == TaskPriority.urgent) days = [7, 5, 3, 1];
  if (priority == TaskPriority.high) days = [5, 3, 1];
  if (priority == TaskPriority.normal) days = [3, 1];

  List<Duration> offsets = [];
  for (int d in days) {
    offsets.add(Duration(days: d));
  }
  for (int h in [12, 6, 3, 1]) {
    offsets.add(Duration(hours: h));
  }
  offsets.add(const Duration(minutes: 30));
  return offsets;
}
