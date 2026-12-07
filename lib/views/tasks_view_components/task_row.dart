import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';
import '../../models/course.dart';
import '../../models/priority.dart';
import '../../models/task.dart';
import '../../models/task_category.dart';
import '../global_components/app_theme.dart';
import '../global_components/item_form_sheet.dart';
import '../global_components/picker_widgets.dart';
import '../global_components/ui_timing.dart';

class TaskRow extends StatelessWidget {
  final Task task;

  const TaskRow({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final accentColor = priorityColor(task.priority);

    Color courseColor = kPrimary;
    String courseName = 'Other';
    Course? course = appController.courses.findCourse(task.courseId);
    if (course != null) {
      courseColor = Color(course.colorValue);
      courseName = course.name;
    }

    Color deadlineColor = kTextMuted;
    if (task.status == TaskStatus.late) {
      deadlineColor = kStatusLate;
    } else if (task.status == TaskStatus.dueSoon) {
      deadlineColor = kStatusDueSoon;
    }

    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: kStatusLate.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: kStatusLate),
      ),
      onDismissed: (_) async {
        final removed = await appController.deleteTask(task.id);
        if (context.mounted && removed != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('Deleted "${removed.title}"'),
                duration: kSnackBarDuration,
                action: SnackBarAction(
                  label: 'Undo',
                  onPressed: () => appController.restoreTask(removed),
                ),
              ),
            );
        }
      },
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: InkWell(
          onTap: () => showItemForm(context, taskId: task.id),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2, right: 8),
                  child: Checkbox(
                    shape: const CircleBorder(),
                    value: task.isCompleted,
                    onChanged: (_) => appController.toggleTaskDone(task.id),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          decoration: task.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: task.isCompleted ? kTextMuted : kText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _buildChip(
                            leading: Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: accentColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            label: priorityLabel(task.priority),
                          ),
                          _buildChip(label: categoryLabel(task.category)),
                          _buildChip(
                            leading: Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: courseColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            label: courseName,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (task.scheduledStart != null &&
                          task.scheduledEnd != null) ...[
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule,
                              size: 14,
                              color: kTextMuted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${formatDay(task.scheduledStart!)} · ${formatRange(task.scheduledStart!, task.scheduledEnd!)}',
                              style: const TextStyle(
                                color: kTextMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: kSurfaceStrong,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            task.statusNote.isNotEmpty
                                ? task.statusNote
                                : 'Not scheduled',
                            style: const TextStyle(
                              color: kTextMuted,
                              fontSize: 11,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (task.dueAt != null) ...[
                            Icon(
                              Icons.flag_outlined,
                              size: 14,
                              color: deadlineColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Due ${formatDay(task.dueAt!)}, ${formatTime(task.dueAt!)}',
                              style: TextStyle(
                                color: deadlineColor,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          const Icon(
                            Icons.hourglass_empty,
                            size: 14,
                            color: kTextMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            formatDuration(task.durationMin),
                            style: const TextStyle(
                              color: kTextMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _buildChip({Widget? leading, required String label}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: kSurfaceStrong,
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: kBorder),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null) ...[leading, const SizedBox(width: 4)],
        Text(label, style: const TextStyle(color: kTextMuted, fontSize: 11)),
      ],
    ),
  );
}
