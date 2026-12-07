import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';
import '../../models/task.dart';
import 'app_theme.dart';
import 'item_form_sheet.dart';
import 'picker_widgets.dart';
import 'ui_timing.dart';

Future<void> showMissedTasksSheet(BuildContext context) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _MissedTasksContent(),
  );
}

class _MissedTasksContent extends StatelessWidget {
  const _MissedTasksContent();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appController,
      builder: (context, _) {
        final lateTasks = appController.tasks.lateTasks;
        final unscheduledTasks = appController.tasks.unscheduledTasks;

        return FractionallySizedBox(
          heightFactor: 0.8,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: kStatusLate,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Attention Needed',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(),

              Expanded(
                child: (lateTasks.isEmpty && unscheduledTasks.isEmpty)
                    ? const Center(
                        child: Text(
                          'No late or unscheduled tasks. Everything is on track!',
                          style: TextStyle(color: kStatusOnTrack),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          if (lateTasks.isNotEmpty) ...[
                            Text(
                              'MISSED DEADLINES (${lateTasks.length})',
                              style: const TextStyle(
                                color: kStatusLate,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.06,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...lateTasks.map(
                              (t) => _buildTaskItem(context, t, isLate: true),
                            ),
                            const SizedBox(height: 16),
                          ],
                          if (unscheduledTasks.isNotEmpty) ...[
                            Text(
                              'UNSCHEDULED TASKS (${unscheduledTasks.length})',
                              style: const TextStyle(
                                color: kTextMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.06,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...unscheduledTasks.map(
                              (t) => _buildTaskItem(context, t, isLate: false),
                            ),
                          ],
                        ],
                      ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed: () async {
                    final msg = await appController.rebalance();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(msg),
                          duration: kSnackBarDuration,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.autorenew),
                  label: const Text('Rebalance now'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTaskItem(BuildContext context, Task t, {required bool isLate}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(
          t.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            if (isLate && t.dueAt != null) ...[
              Text(
                'Due ${formatDay(t.dueAt!)} at ${formatTime(t.dueAt!)} · Scheduled to end ${t.scheduledEnd != null ? formatTime(t.scheduledEnd!) : "late"}',
                style: const TextStyle(color: kStatusLate, fontSize: 12),
              ),
            ],
            if (!isLate && t.statusNote.isNotEmpty) ...[
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: kSurfaceStrong,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  t.statusNote,
                  style: const TextStyle(color: kTextMuted, fontSize: 11),
                ),
              ),
            ],
          ],
        ),
        trailing: const Icon(Icons.chevron_right, color: kTextMuted),
        onTap: () {
          Navigator.pop(context);
          showItemForm(context, taskId: t.id);
        },
      ),
    );
  }
}
