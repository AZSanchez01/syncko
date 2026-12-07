import 'package:kalender/kalender.dart';

MultiDayViewConfiguration coursesConfigFor(DateTime referenceMonday, int days) {
  return MultiDayViewConfiguration.freeScroll(
    numberOfDays: days,
    initialDateTime: referenceMonday,
    initialTimeOfDay: const KalenderTime(hour: 7, minute: 0),
    displayRange: KalenderDateTimeRange(
      start: referenceMonday,
      end: DateTime(
        referenceMonday.year,
        referenceMonday.month,
        referenceMonday.day + 7,
      ),
    ),
    initialHeightPerMinute: 1,
  );
}
