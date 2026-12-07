import 'package:flutter/material.dart';

import '../../models/priority.dart';
import '../global_components/app_theme.dart';

class TaskFilterDropdown extends StatelessWidget {
  final TaskPriority? value;
  final ValueChanged<TaskPriority?> onChanged;

  const TaskFilterDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButton<TaskPriority?>(
      value: value,
      underline: const SizedBox(),
      dropdownColor: kSurfaceStrong,
      items: [
        const DropdownMenuItem(value: null, child: Text('All Priorities')),
        ...TaskPriority.values.map(
          (p) => DropdownMenuItem(value: p, child: Text(priorityLabel(p))),
        ),
      ],
      onChanged: onChanged,
    );
  }
}
