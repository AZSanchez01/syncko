import 'package:flutter/material.dart';
import 'package:kalender/kalender.dart';

import '../controllers/app_controller.dart';
import '../controllers/calendar_controller.dart';
import 'global_components/app_navigation_bar.dart';
import '../models/calendar_item.dart';
import 'courses_view_components/course_form_sheet.dart';
import 'courses_view_components/courses_calendar.dart';
import 'courses_view_components/courses_config.dart';
import 'courses_view_components/courses_top_bar.dart';

class CoursesView extends StatefulWidget {
  const CoursesView({super.key});

  @override
  State<CoursesView> createState() => _CoursesViewState();
}

class _CoursesViewState extends State<CoursesView> {
  late final KalenderController kalenderController;

  @override
  void initState() {
    super.initState();
    kalenderController = KalenderController(
      viewConfiguration: coursesConfigFor(
        referenceMonday,
        appController.settings.value.coursesViewDays,
      ),
    );
  }

  void _changeViewDays(int days) {
    appController.updateSettings((s) => s.coursesViewDays = days);
    setState(() {
      kalenderController.viewConfiguration = coursesConfigFor(
        referenceMonday,
        days,
      );
    });
    // Re-jump because swapping viewConfiguration ignores initialDateTime.
    kalenderController.jumpToDate(referenceMonday);
  }

  Future<void> _onChanged(CalendarItem item) async {
    final start = item.start.toLocal();
    final end = item.end.toLocal();
    int startMin = start.hour * 60 + start.minute;
    int endMin = end.hour * 60 + end.minute;
    if (endMin > 1435) endMin = 1435; // clamp to 23:55
    if (endMin <= startMin) endMin = startMin + 15;

    await appController.moveClassSlot(
      item.sourceId,
      start.weekday,
      startMin,
      endMin,
    );
  }

  @override
  void dispose() {
    kalenderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CoursesTopBar(
        onAddClass: () => showCourseForm(context),
        onDayCountChanged: _changeViewDays,
      ),
      body: ListenableBuilder(
        listenable: appController,
        builder: (context, _) {
          return CoursesCalendar(
            controller: kalenderController,
            onCreate: (weekday, startMin, endMin) => showCourseForm(
              context,
              weekday: weekday,
              startMin: startMin,
              endMin: endMin,
            ),
            onChanged: _onChanged,
            onTapped: (item) => showCourseForm(context, slotId: item.sourceId),
          );
        },
      ),
      bottomNavigationBar: const AppNavigationBar(currentIndex: 3),
    );
  }
}
