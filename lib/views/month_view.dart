import 'package:flutter/material.dart';
import 'package:kalender/kalender.dart';

import 'global_components/app_navigation_bar.dart';
import 'month_view_components/day_list_panel.dart';
import 'month_view_components/month_calendar.dart';
import 'month_view_components/month_layout.dart';
import 'month_view_components/month_top_bar.dart';

class MonthView extends StatefulWidget {
  const MonthView({super.key});

  @override
  State<MonthView> createState() => _MonthViewState();
}

class _MonthViewState extends State<MonthView> {
  late final KalenderController kalenderController;
  DateTime selectedDate = DateTime.now();
  late DateTime _visibleMonth;
  late final int _firstYear;
  late final int _lastYear;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month, 1);

    // Navigable year range shared by the dropdown and calendar
    _firstYear = now.year - 2;
    _lastYear = now.year + 2;

    kalenderController = KalenderController(
      viewConfiguration: MonthViewConfiguration.singleMonth(
        firstDayOfWeek: DateTime.monday,
        displayRange: KalenderDateTimeRange(
          start: DateTime(_firstYear, 1, 1),
          // Exclusive upper bound (covers through Dec of _lastYear)
          end: DateTime(_lastYear + 1, 1, 1),
        ),
      ),
    );

    kalenderController.floatingVisibleRange.addListener(_onVisibleRangeChanged);
  }

  void _onVisibleRangeChanged() {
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
    kalenderController.floatingVisibleRange.removeListener(
      _onVisibleRangeChanged,
    );
    kalenderController.dispose();
    super.dispose();
  }

  void _selectDate(DateTime date) {
    setState(() {
      selectedDate = DateTime(date.year, date.month, date.day);
    });
    kalenderController.selectDate(selectedDate);
  }

  void _goToToday() {
    final now = DateTime.now();
    kalenderController.jumpToDate(now);
    _selectDate(now);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MonthTopBar(
        onToday: _goToToday,
        onPrevious: kalenderController.animateToPreviousPage,
        onNext: kalenderController.animateToNextPage,
      ),
      body: MonthLayout(
        calendar: MonthCalendar(
          controller: kalenderController,
          visibleMonth: _visibleMonth,
          years: [for (int year = _firstYear; year <= _lastYear; year++) year],
          onMonthChanged: (month) {
            kalenderController.jumpToDate(
              DateTime(_visibleMonth.year, month, 1),
            );
          },
          onYearChanged: (year) {
            final int clamped = year < _firstYear
                ? _firstYear
                : (year > _lastYear ? _lastYear : year);
            kalenderController.jumpToDate(
              DateTime(clamped, _visibleMonth.month, 1),
            );
          },
          onDateTapped: _selectDate,
          onEventTapped: (item) => _selectDate(item.start.toLocal()),
        ),
        dayPanel: DayListPanel(date: selectedDate),
      ),
      bottomNavigationBar: const AppNavigationBar(currentIndex: 1),
    );
  }
}
