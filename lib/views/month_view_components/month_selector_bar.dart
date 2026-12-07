import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../global_components/app_theme.dart';

class MonthSelectorBar extends StatelessWidget {
  final DateTime visibleMonth;
  final List<int> years;
  final ValueChanged<int> onMonthChanged;
  final ValueChanged<int> onYearChanged;

  const MonthSelectorBar({
    super.key,
    required this.visibleMonth,
    required this.years,
    required this.onMonthChanged,
    required this.onYearChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          DropdownButton<int>(
            value: visibleMonth.month,
            underline: const SizedBox(),
            dropdownColor: kSurfaceStrong,
            items: List.generate(12, (i) {
              final monthNum = i + 1;
              return DropdownMenuItem(
                value: monthNum,
                child: Text(
                  DateFormat('MMMM').format(DateTime(2026, monthNum, 1)),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              );
            }),
            onChanged: (m) {
              if (m != null) onMonthChanged(m);
            },
          ),
          const SizedBox(width: 8),
          DropdownButton<int>(
            value: visibleMonth.year,
            underline: const SizedBox(),
            dropdownColor: kSurfaceStrong,
            items: years.map((y) {
              return DropdownMenuItem(
                value: y,
                child: Text(
                  y.toString(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              );
            }).toList(),
            onChanged: (y) {
              if (y != null) onYearChanged(y);
            },
          ),
        ],
      ),
    );
  }
}
