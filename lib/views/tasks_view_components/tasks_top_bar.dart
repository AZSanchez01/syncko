import 'package:flutter/material.dart';

import '../../models/priority.dart';
import '../global_components/app_page_title.dart';
import '../global_components/view_options_menu.dart';
import 'task_filter_dropdown.dart';

class TasksTopBar extends StatelessWidget implements PreferredSizeWidget {
  final TaskPriority? filter;
  final ValueChanged<TaskPriority?> onFilterChanged;

  const TasksTopBar({
    super.key,
    required this.filter,
    required this.onFilterChanged,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const AppPageTitle('Tasks'),
      actions: [
        TaskFilterDropdown(value: filter, onChanged: onFilterChanged),
        const ViewOptionsMenu(),
        const SizedBox(width: 12),
      ],
    );
  }
}
