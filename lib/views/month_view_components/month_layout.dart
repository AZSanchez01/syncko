import 'package:flutter/material.dart';

/// Side-by-side layout on wide screens, stacked on narrow screens.
class MonthLayout extends StatelessWidget {
  final Widget calendar;
  final Widget dayPanel;

  const MonthLayout({
    super.key,
    required this.calendar,
    required this.dayPanel,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;

        if (isWide) {
          return Row(
            children: [
              Expanded(flex: 3, child: calendar),
              const VerticalDivider(),
              Expanded(flex: 2, child: dayPanel),
            ],
          );
        }

        final compact = constraints.maxHeight < 600;

        return Column(
          children: [
            Expanded(flex: compact ? 2 : 11, child: calendar),
            const Divider(),
            Expanded(flex: compact ? 1 : 9, child: dayPanel),
          ],
        );
      },
    );
  }
}
