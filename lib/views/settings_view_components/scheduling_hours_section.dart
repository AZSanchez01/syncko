import 'package:flutter/material.dart';

import 'day_hours_row.dart';
import 'section_header.dart';

class SchedulingHoursSection extends StatelessWidget {
  final VoidCallback onChanged;

  const SchedulingHoursSection({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SettingsSectionHeader('SCHEDULING HOURS'),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              children: List.generate(
                7,
                (index) => DayHoursRow(index: index, onChanged: onChanged),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
