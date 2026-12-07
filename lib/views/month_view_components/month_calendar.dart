import 'package:flutter/material.dart';
import 'package:kalender/kalender.dart';

import '../../controllers/app_controller.dart';
import '../../models/calendar_item.dart';
import '../global_components/app_theme.dart';
import '../global_components/calendar_tiles.dart';
import 'month_selector_bar.dart';

const _compactDayHeaderTheme = IconButtonThemeData(
  style: ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
);

bool _isInMonth(DateTime date, DateTime month) {
  return date.year == month.year && date.month == month.month;
}

bool _isToday(DateTime date) {
  final now = DateTime.now();
  return date.year == now.year &&
      date.month == now.month &&
      date.day == now.day;
}

class MonthCalendar extends StatelessWidget {
  final KalenderController controller;
  final DateTime visibleMonth;
  final List<int> years;
  final ValueChanged<int> onMonthChanged;
  final ValueChanged<int> onYearChanged;
  final ValueChanged<DateTime> onDateTapped;
  final ValueChanged<CalendarItem> onEventTapped;

  const MonthCalendar({
    super.key,
    required this.controller,
    required this.visibleMonth,
    required this.years,
    required this.onMonthChanged,
    required this.onYearChanged,
    required this.onDateTapped,
    required this.onEventTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        MonthSelectorBar(
          visibleMonth: visibleMonth,
          years: years,
          onMonthChanged: onMonthChanged,
          onYearChanged: onYearChanged,
        ),
        Expanded(
          child: KalenderView(
            eventsController: appController.calendar.monthEvents,
            kalenderController: controller,
            interaction: KalenderInteraction(
              allowEventCreation: false,
              allowRescheduling: false,
              allowResizing: false,
            ),
            callbacks: KalenderCallbacks(
              onTapped: onDateTapped,
              onEventTapped: (event) => onEventTapped(event as CalendarItem),
            ),
            components: KalenderComponents(
              monthComponents: MonthComponents(
                bodyComponents: MonthBodyComponents(
                  // Show centered +N count and select the day on tap instead of opening a popup
                  overlayBuilders: OverlayBuilders(
                    multiDayOverlayPortalBuilder:
                        (
                          context, {
                          required date,
                          required events,
                          required numberOfHiddenRows,
                          required tileHeight,
                          required overlayBuilders,
                        }) {
                          final style = KalenderTheme.of(
                            context,
                          ).multiDayPortalOverlayButtonStyle;
                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => onDateTapped(
                              DateTime(date.year, date.month, date.day),
                            ),
                            child: Center(
                              child: Padding(
                                padding:
                                    style?.textPadding ??
                                    const EdgeInsets.symmetric(
                                      horizontal: 2,
                                      vertical: 2,
                                    ),
                                child: Text(
                                  MultiDayPortalOverlayButton.defaultLabel(
                                    context,
                                    numberOfHiddenRows,
                                  ),
                                  style: style?.textStyle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          );
                        },
                  ),
                  // Dim days outside the current month
                  monthDayHeaderBuilder: (context, date) {
                    final Widget header;
                    if (_isInMonth(date, visibleMonth) || _isToday(date)) {
                      header = MonthDayHeader(date: date);
                    } else {
                      final baseStyle = KalenderTheme.of(context)
                          .monthDayHeaderStyle
                          ?.numberTextStyle;
                      header = MonthDayHeader(
                        date: date,
                        style: MonthDayHeaderStyle(
                          numberTextStyle: (baseStyle ?? const TextStyle())
                              .copyWith(
                                color: kTextMuted.withValues(alpha: 0.55),
                              ),
                        ),
                      );
                    }
                    // Keep the day number compact on mobile so +N fits
                    return IconButtonTheme(
                      data: _compactDayHeaderTheme,
                      child: header,
                    );
                  },
                ),
                headerComponents: MonthHeaderComponents(
                  weekDayHeaderStringBuilder: (context, date) {
                    const weekdays = [
                      'Mon',
                      'Tue',
                      'Wed',
                      'Thu',
                      'Fri',
                      'Sat',
                      'Sun',
                    ];
                    return weekdays[date.weekday - DateTime.monday];
                  },
                ),
              ),
            ),
            views: [
              MonthViewParts(
                body: MonthBody(
                  configuration: const MonthBodyConfiguration(tileHeight: 20),
                  tileComponents: TileComponents(
                    tileBuilder: (context, event, tileRange) {
                      final tile = buildCalendarTile(context, event, tileRange);
                      final item = event as CalendarItem;
                      // Dim events outside the visible month using local dates
                      final start = item.start.toLocal();
                      if (_isInMonth(start, visibleMonth) || _isToday(start)) {
                        return tile;
                      }
                      return Opacity(opacity: 0.45, child: tile);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
