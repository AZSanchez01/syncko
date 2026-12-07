import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kalender/kalender.dart';

import '../controllers/app_controller.dart';
import 'global_components/app_navigation_bar.dart';
import 'global_components/item_form_sheet.dart';
import 'global_components/missed_tasks_sheet.dart';
import '../models/calendar_item.dart';
import 'global_components/ui_timing.dart';
import 'week_view_components/week_add_button.dart';
import 'week_view_components/week_calendar.dart';
import 'week_view_components/week_config.dart';
import 'week_view_components/week_top_bar.dart';

class WeekView extends StatefulWidget {
  const WeekView({super.key});

  @override
  State<WeekView> createState() => _WeekViewState();
}

class _WeekViewState extends State<WeekView> {
  late final KalenderController kalenderController;
  late DateTime _visibleMonth;

  @override
  void initState() {
    super.initState();
    _visibleMonth = DateTime.now();
    kalenderController = KalenderController(
      viewConfiguration: weekConfigFor(
        appController.settings.value.weekViewDays,
      ),
    );
    kalenderController.floatingVisibleRange.addListener(_onRangeChanged);
  }

  void _onRangeChanged() {
    final dominant =
        kalenderController.floatingVisibleRange.value.dominantMonthDate;
    if (dominant.year != _visibleMonth.year ||
        dominant.month != _visibleMonth.month) {
      setState(() {
        _visibleMonth = DateTime(dominant.year, dominant.month, 1);
      });
    }
  }

  @override
  void dispose() {
    kalenderController.floatingVisibleRange.removeListener(_onRangeChanged);
    kalenderController.dispose();
    super.dispose();
  }

  void _changeViewDays(int days) {
    appController.updateSettings((s) => s.weekViewDays = days);
    setState(() {
      kalenderController.viewConfiguration = weekConfigFor(days);
    });
    // Re-jump because swapping viewConfiguration ignores initialDateTime.
    kalenderController.jumpToDate(weekInitialDateFor(days));
  }

  Future<void> _onChanged(CalendarItem item) async {
    final start = item.start.toLocal();
    final end = item.end.toLocal();
    if (item.type == ItemType.task) {
      final message = await appController.moveTask(item.sourceId, start, end);
      if (message.isNotEmpty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), duration: kSnackBarDuration),
        );
      }
    } else if (item.type == ItemType.event) {
      await appController.moveEvent(item.sourceId, start, end);
    }
  }

  void _onTapped(CalendarItem item) {
    if (item.type == ItemType.task) {
      showItemForm(context, taskId: item.sourceId);
    } else if (item.type == ItemType.event) {
      showItemForm(context, eventId: item.sourceId);
    }
    // Classes are edited from the Courses tab.
  }

  void _addItem() {
    final now = DateTime.now();
    final nextHour = DateTime(now.year, now.month, now.day, now.hour + 1, 0);
    showItemForm(
      context,
      start: nextHour,
      end: nextHour.add(const Duration(hours: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appController,
      builder: (context, _) {
        return Scaffold(
          appBar: WeekTopBar(
            title: DateFormat('MMMM yyyy').format(_visibleMonth),
            lateCount: appController.tasks.lateTasks.length,
            onToday: () => kalenderController.jumpToDate(DateTime.now()),
            onShowLate: () => showMissedTasksSheet(context),
            onRebalance: appController.rebalance,
            onDayCountChanged: _changeViewDays,
          ),
          body: WeekCalendar(
            controller: kalenderController,
            onCreate: (start, end) => showItemForm(
              context,
              start: start,
              end: end,
              // Dragging picks a specific time, so start with auto-schedule off
              defaultAutoSchedule: false,
            ),
            onChanged: _onChanged,
            onTapped: _onTapped,
          ),
          floatingActionButton: WeekAddButton(onPressed: _addItem),
          bottomNavigationBar: const AppNavigationBar(currentIndex: 0),
        );
      },
    );
  }
}
