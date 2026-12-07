import 'package:flutter/material.dart';
import 'package:kalender/kalender.dart';

import '../../controllers/app_controller.dart';
import '../../models/calendar_item.dart';
import '../global_components/app_theme.dart';
import '../global_components/calendar_tiles.dart';
import 'week_day_cell.dart';

class WeekCalendar extends StatelessWidget {
  final KalenderController controller;
  final void Function(DateTime start, DateTime end) onCreate;
  final Future<void> Function(CalendarItem item) onChanged;
  final ValueChanged<CalendarItem> onTapped;

  const WeekCalendar({
    super.key,
    required this.controller,
    required this.onCreate,
    required this.onChanged,
    required this.onTapped,
  });

  @override
  Widget build(BuildContext context) {
    return KalenderView(
      eventsController: appController.calendar.weekEvents,
      kalenderController: controller,
      components: KalenderComponents(
        multiDayComponents: MultiDayComponents(
          bodyComponents: MultiDayBodyComponents(
            dayCellBuilder: (context, details) => WeekDayCell(details: details),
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
          title: 'New',
          color: kPrimary,
        ),
        onEventCreated: (event) {
          controller.deselectEvent();
          onCreate(event.start.toLocal(), event.end.toLocal());
        },
        onEventChanged: (original, updated) =>
            onChanged(updated as CalendarItem),
        onEventTapped: (event) => onTapped(event as CalendarItem),
      ),
      views: [
        MultiDayViewParts(
          header: MultiDayHeader(tileComponents: interactiveTileComponents()),
          body: MultiDayBody(
            tileComponents: interactiveTileComponents(),
            snapping: const KalenderSnapping(snapIntervalMinutes: 15),
          ),
        ),
      ],
    );
  }
}
