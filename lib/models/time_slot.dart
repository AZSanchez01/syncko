/// A block of time [start, end). Used by the scheduler.
class TimeSlot {
  final DateTime start;
  final DateTime end;

  TimeSlot(this.start, this.end);

  int get minutes => end.difference(start).inMinutes;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TimeSlot && other.start == start && other.end == end;
  }

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'TimeSlot($start, $end)';
}

const int gridMinutes = 5;

/// Round a time UP to the next 5 minutes.
DateTime roundUpToGrid(DateTime t) {
  int total = t.hour * 60 + t.minute;
  if (t.second > 0 || t.millisecond > 0) total += 1;
  int rounded = ((total + gridMinutes - 1) ~/ gridMinutes) * gridMinutes;
  return DateTime(t.year, t.month, t.day, 0, rounded);
}

/// "2026-11-23" style key, used to group by day.
String dayKey(DateTime d) {
  String m = d.month.toString().padLeft(2, '0');
  String day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$m-$day';
}

/// Midnight of the same day plus [minutes] (works for 0 to 1440).
DateTime atMinutes(DateTime day, int minutes) {
  return DateTime(day.year, day.month, day.day, 0, minutes);
}

String? dateToText(DateTime? d) => d?.toIso8601String();
DateTime? dateFromText(dynamic s) =>
    s == null ? null : DateTime.parse(s as String);
