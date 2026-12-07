import 'package:flutter/material.dart';

import '../../models/task.dart';
import '../global_components/app_theme.dart';
import '../global_components/picker_widgets.dart';
import 'task_empty_state.dart';
import 'task_row.dart';

class TaskList extends StatelessWidget {
  final List<Task> tasks;
  final List<Task> completed;
  final bool completedExpanded;
  final ValueChanged<bool> onToggleCompleted;
  final VoidCallback onAdd;

  const TaskList({
    super.key,
    required this.tasks,
    required this.completed,
    required this.completedExpanded,
    required this.onToggleCompleted,
    required this.onAdd,
  });

  String _dateGroupHeader(DateTime? date) {
    if (date == null) return 'NOT SCHEDULED';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    final diff = d.difference(today).inDays;

    if (diff == 0) return 'TODAY';
    if (diff == 1) return 'TOMORROW';
    return formatDay(d).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty && completed.isEmpty) {
      return TaskEmptyState(onAdd: onAdd);
    }

    final Map<String, List<Task>> groups = {};
    for (final task in tasks) {
      final header = _dateGroupHeader(task.scheduledStart);
      groups.putIfAbsent(header, () => []).add(task);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
      children: [
        ...groups.entries.map((entry) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  entry.key,
                  style: const TextStyle(
                    color: kTextMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.06,
                  ),
                ),
              ),
              ...entry.value.map((task) => TaskRow(task: task)),
              const SizedBox(height: 8),
            ],
          );
        }),
        if (completed.isNotEmpty) ...[
          const Divider(height: 24),
          InkWell(
            onTap: () => onToggleCompleted(!completedExpanded),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Icon(
                    completedExpanded ? Icons.expand_more : Icons.chevron_right,
                    size: 20,
                    color: kTextMuted,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Completed (${completed.length})',
                    style: const TextStyle(
                      color: kTextMuted,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (completedExpanded) ...[
            ...completed.map((task) => TaskRow(task: task)),
          ],
        ],
      ],
    );
  }
}
