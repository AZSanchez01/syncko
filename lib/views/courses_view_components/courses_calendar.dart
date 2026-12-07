import 'package:flutter/material.dart';
import 'package:kalender/kalender.dart';

import '../../controllers/app_controller.dart';
import '../../models/calendar_item.dart';
import '../global_components/app_theme.dart';
import '../global_components/calendar_tiles.dart';
import 'courses_day_header.dart';

/// Weekly course timetable.
class CoursesCalendar extends StatelessWidget {
  final KalenderController controller;
  final void Function(int weekday, int startMin, int endMin) onCreate;
  final ValueChanged<CalendarItem> onChanged;
  final ValueChanged<CalendarItem> onTapped;

  const CoursesCalendar({
    super.key,
    required this.controller,
    required this.onCreate,
    required this.onChanged,
    required this.onTapped,
  });

  void _handleCreated(KalenderEvent event) {
    controller.deselectEvent();

    // Convert UTC event times to local weekday and minutes
    final start = event.start.toLocal();
    final end = event.end.toLocal();
    int startMin = start.hour * 60 + start.minute;
    int endMin = end.hour * 60 + end.minute;
    if (endMin <= startMin) endMin = startMin + 60;

    onCreate(start.weekday, startMin, endMin);
  }

  void _handleChanged(KalenderEvent updated) {
    final item = updated as CalendarItem;
    onChanged(item);
  }

  void _handleTapped(KalenderEvent event) {
    onTapped(event as CalendarItem);
  }

  @override
  Widget build(BuildContext context) {
    return KalenderView(
      eventsController: appController.calendar.courseEvents,
      kalenderController: controller,
      components: KalenderComponents(
        multiDayComponents: MultiDayComponents(
          headerComponents: MultiDayHeaderComponents(
            dayHeaderBuilder: (context, date) => CoursesDayHeader(date: date),
          ),
        ),
      ),
      interaction: KalenderInteraction(
        allowResizing: true,
        allowRescheduling: true,
        allowEventCreation: true,
        createEventGesture: EventInteractionGesture.longPress,
      ),
      callbacks: KalenderCallbacks(
        onEventCreate: (event) => CalendarItem(
          start: event.start,
          end: event.end,
          type: ItemType.draft,
          sourceId: '',
          title: 'New Class',
          color: kPrimary,
        ),
        onEventCreated: _handleCreated,
        onEventChanged: (original, updated) => _handleChanged(updated),
        onEventTapped: _handleTapped,
      ),
      views: [
        MultiDayViewParts(
          header: const MultiDayHeader(),
          body: MultiDayBody(
            tileComponents: interactiveTileComponents(),
            snapping: const KalenderSnapping(snapIntervalMinutes: 15),
          ),
        ),
      ],
    );
  }
}
