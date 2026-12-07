import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';
import '../global_components/app_theme.dart';
import '../global_components/picker_widgets.dart';
import 'time_chip.dart';

/// One weekday row in the Scheduling Hours card.
class DayHoursRow extends StatelessWidget {
  static const List<String> weekdayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  /// [index] is 0-based: Monday is 0, Sunday is 6.
  final int index;
  final VoidCallback onChanged;

  const DayHoursRow({super.key, required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final dayName = weekdayNames[index];
    final dayHours = appController.settings.value.hoursFor(index + 1);

    final startTime = TimeOfDay(
      hour: dayHours.startMin ~/ 60,
      minute: dayHours.startMin % 60,
    );
    final endTime = TimeOfDay(
      hour: dayHours.endMin ~/ 60,
      minute: dayHours.endMin % 60,
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              SizedBox(
                width: 64,
                child: Text(
                  dayName,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: dayHours.enabled ? kText : kTextMuted,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: dayHours.enabled
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Flexible(
                            child: TimeChip(
                              time: startTime,
                              onTap: () async {
                                final picked = await showTimeListPicker(
                                  context,
                                  initial: startTime,
                                );
                                if (picked != null) {
                                  final newStart =
                                      picked.hour * 60 + picked.minute;
                                  if (newStart < dayHours.endMin) {
                                    dayHours.startMin = newStart;
                                    onChanged();
                                  }
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            '–',
                            style: TextStyle(color: kTextMuted, fontSize: 11),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: TimeChip(
                              time: endTime,
                              onTap: () async {
                                final picked = await showTimeListPicker(
                                  context,
                                  initial: endTime,
                                );
                                if (picked != null) {
                                  final newEnd =
                                      picked.hour * 60 + picked.minute;
                                  if (newEnd > dayHours.startMin) {
                                    dayHours.endMin = newEnd;
                                    onChanged();
                                  }
                                }
                              },
                            ),
                          ),
                        ],
                      )
                    : const Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Off',
                          style: TextStyle(color: kTextMuted, fontSize: 11),
                        ),
                      ),
              ),
              const SizedBox(width: 8),
              Transform.scale(
                scale: 0.9,
                child: Switch(
                  value: dayHours.enabled,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: (val) {
                    dayHours.enabled = val;
                    onChanged();
                  },
                ),
              ),
            ],
          ),
        ),
        if (index < 6) const Divider(height: 1),
      ],
    );
  }
}
