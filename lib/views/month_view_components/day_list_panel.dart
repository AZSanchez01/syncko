import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';
import '../../models/course.dart';
import '../../models/event.dart';
import '../../models/task.dart';
import '../../models/time_slot.dart';
import '../global_components/app_theme.dart';
import '../global_components/item_form_sheet.dart';
import '../global_components/picker_widgets.dart';

class DayListPanel extends StatelessWidget {
  final DateTime date;

  const DayListPanel({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appController,
      builder: (context, _) {
        final targetKey = dayKey(date);
        final events = appController.events.eventsOn(date);

        final List<Task> tasksOnDay = [];
        for (Task t in appController.tasks.items) {
          if (t.scheduledStart != null &&
              dayKey(t.scheduledStart!) == targetKey) {
            tasksOnDay.add(t);
          }
        }
        tasksOnDay.sort(
          (a, b) => a.scheduledStart!.compareTo(b.scheduledStart!),
        );

        final totalCount = events.length + tasksOnDay.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatDay(date),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        totalCount == 0
                            ? 'Nothing planned'
                            : '$totalCount item${totalCount == 1 ? '' : 's'}',
                        style: const TextStyle(fontSize: 12, color: kTextMuted),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.add, size: 20),
                    tooltip: 'Add item',
                    onPressed: () {
                      final start = DateTime(
                        date.year,
                        date.month,
                        date.day,
                        DateTime.now().hour,
                        0,
                      );
                      final end = start.add(const Duration(hours: 1));
                      showItemForm(context, start: start, end: end);
                    },
                  ),
                ],
              ),
            ),
            const Divider(),

            Expanded(
              child: totalCount == 0
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.event_available,
                            size: 40,
                            color: kTextMuted.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Nothing planned for this day.',
                            style: TextStyle(color: kTextMuted, fontSize: 13),
                          ),
                          TextButton(
                            onPressed: () {
                              final start = DateTime(
                                date.year,
                                date.month,
                                date.day,
                                9,
                                0,
                              );
                              final end = start.add(const Duration(hours: 1));
                              showItemForm(context, start: start, end: end);
                            },
                            child: const Text('Add an item'),
                          ),
                        ],
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      children: [
                        if (events.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            child: Text(
                              'EVENTS',
                              style: TextStyle(
                                color: kTextMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.06,
                              ),
                            ),
                          ),
                          ...events.map((e) => _buildEventTile(context, e)),
                        ],
                        if (tasksOnDay.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            child: Text(
                              'TASKS',
                              style: TextStyle(
                                color: kTextMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.06,
                              ),
                            ),
                          ),
                          ...tasksOnDay.map((t) => _buildTaskTile(context, t)),
                        ],
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEventTile(BuildContext context, Event e) {
    return ListTile(
      dense: true,
      leading: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: Color(e.colorValue),
          shape: BoxShape.circle,
        ),
      ),
      title: Text(
        e.title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: Text(
        '${formatRange(e.start, e.end)}${e.location.isNotEmpty ? ' · ${e.location}' : ''}',
        style: const TextStyle(color: kTextMuted, fontSize: 12),
      ),
      onTap: () => showItemForm(context, eventId: e.id),
    );
  }

  Widget _buildTaskTile(BuildContext context, Task t) {
    Color courseCol = kPrimary;
    Course? c = appController.courses.findCourse(t.courseId);
    if (c != null) courseCol = Color(c.colorValue);

    return ListTile(
      dense: true,
      leading: Checkbox(
        shape: const CircleBorder(),
        value: t.isCompleted,
        onChanged: (_) => appController.toggleTaskDone(t.id),
      ),
      title: Text(
        t.title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          decoration: t.isCompleted ? TextDecoration.lineThrough : null,
          color: t.isCompleted ? kTextMuted : kText,
        ),
      ),
      subtitle: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: courseCol, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            t.scheduledStart != null && t.scheduledEnd != null
                ? formatRange(t.scheduledStart!, t.scheduledEnd!)
                : formatDuration(t.durationMin),
            style: const TextStyle(color: kTextMuted, fontSize: 12),
          ),
          if (t.dueAt != null) ...[
            const SizedBox(width: 6),
            const Text('·', style: TextStyle(color: kTextMuted)),
            const SizedBox(width: 6),
            Text(
              'Due ${formatTime(t.dueAt!)}',
              style: TextStyle(
                color: t.status == TaskStatus.late
                    ? kStatusLate
                    : (t.status == TaskStatus.dueSoon
                          ? kStatusDueSoon
                          : kTextMuted),
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
      onTap: () => showItemForm(context, taskId: t.id),
    );
  }
}
