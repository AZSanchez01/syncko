import 'package:flutter/material.dart';

import '../global_components/app_theme.dart';

class TasksAddButton extends StatelessWidget {
  final VoidCallback onPressed;

  const TasksAddButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: 'tasks-add-fab',
      onPressed: onPressed,
      backgroundColor: kPrimary,
      foregroundColor: Colors.black,
      child: const Icon(Icons.add),
    );
  }
}
