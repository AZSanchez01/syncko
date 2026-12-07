import 'package:flutter/material.dart';

import '../controllers/app_controller.dart';
import 'global_components/app_navigation_bar.dart';
import 'global_components/item_form_sheet.dart';
import '../models/priority.dart';
import 'tasks_view_components/task_list.dart';
import 'tasks_view_components/tasks_add_button.dart';
import 'tasks_view_components/tasks_top_bar.dart';

class TasksView extends StatefulWidget {
  const TasksView({super.key});

  @override
  State<TasksView> createState() => _TasksViewState();
}

class _TasksViewState extends State<TasksView> {
  TaskPriority? _filter;
  bool _completedExpanded = false;

  void _addTask() => showItemForm(context);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appController,
      builder: (context, _) {
        final tasks = appController.tasks.listFor(_filter);
        final completed = appController.tasks.completedTasks();

        return Scaffold(
          appBar: TasksTopBar(
            filter: _filter,
            onFilterChanged: (value) => setState(() => _filter = value),
          ),
          body: TaskList(
            tasks: tasks,
            completed: completed,
            completedExpanded: _completedExpanded,
            onToggleCompleted: (value) =>
                setState(() => _completedExpanded = value),
            onAdd: _addTask,
          ),
          floatingActionButton: TasksAddButton(onPressed: _addTask),
          bottomNavigationBar: const AppNavigationBar(currentIndex: 2),
        );
      },
    );
  }
}
