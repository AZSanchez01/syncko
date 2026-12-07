import 'package:kalender/kalender.dart';

DateTime weekInitialDateFor(int days) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  if (days != 7) return today;
  return today.subtract(Duration(days: today.weekday - DateTime.monday));
}

MultiDayViewConfiguration weekConfigFor(int days) {
  int hour = DateTime.now().hour > 0 ? DateTime.now().hour - 1 : 0;
  KalenderTime top = KalenderTime(hour: hour, minute: 0);
  return MultiDayViewConfiguration.freeScroll(
    numberOfDays: days,
    initialDateTime: weekInitialDateFor(days),
    initialTimeOfDay: top,
    initialHeightPerMinute: 1,
  );
}
