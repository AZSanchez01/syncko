import 'package:flutter/material.dart';

import '../global_components/app_theme.dart';

class TaskEmptyState extends StatelessWidget {
  final VoidCallback onAdd;

  const TaskEmptyState({super.key, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.checklist,
            size: 64,
            color: kTextMuted.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 16),
          const Text(
            'No tasks yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add assignments, projects or exam prep',
            style: TextStyle(color: kTextMuted),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add a task'),
          ),
        ],
      ),
    );
  }
}
