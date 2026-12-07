import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';
import '../../models/course.dart';
import '../../models/event.dart';
import '../../models/priority.dart';
import '../../models/task.dart';
import '../../models/task_category.dart';
import 'app_theme.dart';
import 'picker_widgets.dart';
import 'ui_timing.dart';

/// Returns the start/end times to save for an edited task.
({DateTime? start, DateTime? end}) resolveEditedTaskTimes({
  required bool autoSchedule,
  required DateTime? existingStart,
  required DateTime? existingEnd,
  required DateTime fixedStart,
  required DateTime fixedEnd,
}) {
  if (autoSchedule) {
    return (start: existingStart, end: existingEnd);
  }
  return (start: fixedStart, end: fixedEnd);
}

Future<void> showItemForm(
  BuildContext context, {
  DateTime? start,
  DateTime? end,
  String? taskId,
  String? eventId,
  bool defaultAutoSchedule = true,
}) async {
  final isWide = MediaQuery.of(context).size.width >= 900;
  if (isWide) {
    await showDialog(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 720),
          child: _ItemFormContent(
            initialStart: start,
            initialEnd: end,
            taskId: taskId,
            eventId: eventId,
            defaultAutoSchedule: defaultAutoSchedule,
          ),
        ),
      ),
    );
  } else {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.9,
        child: _ItemFormContent(
          initialStart: start,
          initialEnd: end,
          taskId: taskId,
          eventId: eventId,
          defaultAutoSchedule: defaultAutoSchedule,
        ),
      ),
    );
  }
}

class _ItemFormContent extends StatefulWidget {
  final DateTime? initialStart;
  final DateTime? initialEnd;
  final String? taskId;
  final String? eventId;

  /// Initial auto-schedule state when creating a new task.
  final bool defaultAutoSchedule;

  const _ItemFormContent({
    this.initialStart,
    this.initialEnd,
    this.taskId,
    this.eventId,
    this.defaultAutoSchedule = true,
  });

  @override
  State<_ItemFormContent> createState() => _ItemFormContentState();
}

class _ItemFormContentState extends State<_ItemFormContent> {
  bool _isTask = true;
  bool _isEdit = false;

  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  late final TextEditingController _locationController;

  // Task fields
  String _courseId = 'other';
  TaskCategory _category = TaskCategory.other;
  TaskPriority _priority = TaskPriority.normal;
  bool _autoSchedule = true;
  int _durationMin = 60;
  late DateTime _startDate;
  late TimeOfDay _startTime;
  late DateTime _endDate;
  late TimeOfDay _endTime;
  late DateTime _dueDate;
  late TimeOfDay _dueTime;
  bool _startAfterNow = true;
  DateTime? _startAfterDate;
  TimeOfDay? _startAfterTime;

  // Event fields
  int _eventColor = defaultCourseColors.first;

  Task? _existingTask;
  Event? _existingEvent;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _notesController = TextEditingController();
    _locationController = TextEditingController();
    _autoSchedule = widget.defaultAutoSchedule;

    DateTime s = widget.initialStart ?? _nextHour();
    DateTime e = widget.initialEnd ?? s.add(const Duration(hours: 1));
    _startDate = DateTime(s.year, s.month, s.day);
    _startTime = TimeOfDay(hour: s.hour, minute: s.minute);
    _endDate = DateTime(e.year, e.month, e.day);
    _endTime = TimeOfDay(hour: e.hour, minute: e.minute);

    int diffMin = e.difference(s).inMinutes;
    if (diffMin >= 5) _durationMin = diffMin;

    DateTime tomorrow = DateTime.now().add(const Duration(days: 1));
    _dueDate = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
    _dueTime = const TimeOfDay(hour: 23, minute: 59);

    if (widget.taskId != null) {
      _isEdit = true;
      _isTask = true;
      _existingTask = appController.tasks.findById(widget.taskId!);
      if (_existingTask != null) {
        _titleController.text = _existingTask!.title;
        _notesController.text = _existingTask!.notes;
        _courseId = _existingTask!.courseId;
        _category = _existingTask!.category;
        _priority = _existingTask!.priority;
        _autoSchedule = _existingTask!.autoSchedule;
        _durationMin = _existingTask!.durationMin;

        if (_existingTask!.scheduledStart != null) {
          final st = _existingTask!.scheduledStart!;
          _startDate = DateTime(st.year, st.month, st.day);
          _startTime = TimeOfDay(hour: st.hour, minute: st.minute);
        }
        if (_existingTask!.scheduledEnd != null) {
          final et = _existingTask!.scheduledEnd!;
          _endDate = DateTime(et.year, et.month, et.day);
          _endTime = TimeOfDay(hour: et.hour, minute: et.minute);
        }
        if (_existingTask!.dueAt != null) {
          final dt = _existingTask!.dueAt!;
          _dueDate = DateTime(dt.year, dt.month, dt.day);
          _dueTime = TimeOfDay(hour: dt.hour, minute: dt.minute);
        }
        if (_existingTask!.startAfter != null) {
          _startAfterNow = false;
          final sa = _existingTask!.startAfter!;
          _startAfterDate = DateTime(sa.year, sa.month, sa.day);
          _startAfterTime = TimeOfDay(hour: sa.hour, minute: sa.minute);
        }
      }
    } else if (widget.eventId != null) {
      _isEdit = true;
      _isTask = false;
      _existingEvent = appController.events.findById(widget.eventId!);
      if (_existingEvent != null) {
        _titleController.text = _existingEvent!.title;
        _notesController.text = _existingEvent!.notes;
        _locationController.text = _existingEvent!.location;
        _eventColor = _existingEvent!.colorValue;

        final st = _existingEvent!.start;
        _startDate = DateTime(st.year, st.month, st.day);
        _startTime = TimeOfDay(hour: st.hour, minute: st.minute);

        final et = _existingEvent!.end;
        _endDate = DateTime(et.year, et.month, et.day);
        _endTime = TimeOfDay(hour: et.hour, minute: et.minute);
      }
    }
  }

  static DateTime _nextHour() {
    DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day, now.hour + 1, 0);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  DateTime _combineDateAndTime(DateTime d, TimeOfDay t) {
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  String? _validate() {
    if (_titleController.text.trim().isEmpty) {
      return 'Title is required';
    }
    if (_isTask) {
      if (!_autoSchedule) {
        final start = _combineDateAndTime(_startDate, _startTime);
        final end = _combineDateAndTime(_endDate, _endTime);
        if (!end.isAfter(start)) {
          return 'End time must be after start time';
        }
      } else {
        if (_durationMin < 5) {
          return 'Duration must be at least 5 minutes';
        }
      }
    } else {
      final start = _combineDateAndTime(_startDate, _startTime);
      final end = _combineDateAndTime(_endDate, _endTime);
      if (!end.isAfter(start)) {
        return 'End time must be after start time';
      }
    }
    return null;
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty || _saving) return;

    _saving = true;
    try {
      await _applySave(title);
    } finally {
      _saving = false;
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _applySave(String title) async {
    if (_isTask) {
      final due = _combineDateAndTime(_dueDate, _dueTime);
      DateTime? startAfter;
      if (!_startAfterNow &&
          _startAfterDate != null &&
          _startAfterTime != null) {
        startAfter = _combineDateAndTime(_startAfterDate!, _startAfterTime!);
      }

      final DateTime fixedStart = _combineDateAndTime(_startDate, _startTime);
      final DateTime fixedEnd = _combineDateAndTime(_endDate, _endTime);
      final DateTime? scheduledStart = _autoSchedule ? null : fixedStart;
      final DateTime? scheduledEnd = _autoSchedule ? null : fixedEnd;

      if (_isEdit && _existingTask != null) {
        final times = resolveEditedTaskTimes(
          autoSchedule: _autoSchedule,
          existingStart: _existingTask!.scheduledStart,
          existingEnd: _existingTask!.scheduledEnd,
          fixedStart: fixedStart,
          fixedEnd: fixedEnd,
        );

        _existingTask!.title = title;
        _existingTask!.notes = _notesController.text.trim();
        _existingTask!.courseId = _courseId;
        _existingTask!.category = _category;
        _existingTask!.priority = _priority;
        _existingTask!.autoSchedule = _autoSchedule;
        _existingTask!.durationMin = _durationMin;
        _existingTask!.scheduledStart = times.start;
        _existingTask!.scheduledEnd = times.end;
        _existingTask!.dueAt = due;
        _existingTask!.startAfter = startAfter;
        _existingTask!.remind = true;

        await appController.updateTask(_existingTask!);
      } else {
        final newTask = Task(
          id: appController.newId(),
          title: title,
          courseId: _courseId,
          priority: _priority,
          category: _category,
          autoSchedule: _autoSchedule,
          durationMin: _durationMin,
          scheduledStart: scheduledStart,
          scheduledEnd: scheduledEnd,
          dueAt: due,
          startAfter: startAfter,
          remind: true,
          notes: _notesController.text.trim(),
          createdAt: DateTime.now(),
        );
        await appController.addTask(newTask);
      }
    } else {
      final start = _combineDateAndTime(_startDate, _startTime);
      final end = _combineDateAndTime(_endDate, _endTime);

      if (_isEdit && _existingEvent != null) {
        _existingEvent!.title = title;
        _existingEvent!.start = start;
        _existingEvent!.end = end;
        _existingEvent!.colorValue = _eventColor;
        _existingEvent!.location = _locationController.text.trim();
        _existingEvent!.notes = _notesController.text.trim();
        _existingEvent!.bufferMin = 0;
        _existingEvent!.remind = true;

        await appController.updateEvent(_existingEvent!);
      } else {
        final newEvent = Event(
          id: appController.newId(),
          title: title,
          start: start,
          end: end,
          colorValue: _eventColor,
          location: _locationController.text.trim(),
          notes: _notesController.text.trim(),
          bufferMin: 0,
          remind: true,
        );
        await appController.addEvent(newEvent);
      }
    }
  }

  Future<void> _delete() async {
    if (_saving) return;
    _saving = true;
    try {
      if (_isTask && _existingTask != null) {
        final removed = await appController.deleteTask(_existingTask!.id);
        if (mounted) {
          Navigator.pop(context);
          if (removed != null) {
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
        }
      } else if (!_isTask && _existingEvent != null) {
        final removed = await appController.deleteEvent(_existingEvent!.id);
        if (mounted) {
          Navigator.pop(context);
          if (removed != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text('Deleted "${removed.title}"'),
                  duration: kSnackBarDuration,
                  action: SnackBarAction(
                    label: 'Undo',
                    onPressed: () => appController.restoreEvent(removed),
                  ),
                ),
              );
          }
        }
      }
    } finally {
      _saving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final validationError = _validate();
    final canSubmit = validationError == null;

    bool willBeLate = false;
    if (_isTask && !_autoSchedule) {
      final start = _combineDateAndTime(_startDate, _startTime);
      final due = _combineDateAndTime(_dueDate, _dueTime);
      if (due.isBefore(start)) {
        willBeLate = true;
      }
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
              const Spacer(),
              FilledButton(
                onPressed: canSubmit ? _save : null,
                child: Text(_isEdit ? 'Save' : 'Add'),
              ),
            ],
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _titleController,
                  autofocus: !_isEdit,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Add title',
                    border: UnderlineInputBorder(
                      borderSide: BorderSide(color: kPrimary),
                    ),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: kBorder),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: kPrimary, width: 2),
                    ),
                    filled: false,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),

                if (!_isEdit) ...[
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        label: Text('Event'),
                        icon: Icon(Icons.event),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text('Task'),
                        icon: Icon(Icons.task_alt),
                      ),
                    ],
                    selected: {_isTask},
                    onSelectionChanged: (set) {
                      setState(() => _isTask = set.first);
                    },
                  ),
                  const SizedBox(height: 12),
                ],

                if (_isTask) _buildTaskCards() else _buildEventCards(),

                if (willBeLate) ...[
                  const SizedBox(height: 6),
                  const Text(
                    'Warning: Due date is before start time. This task will be marked late.',
                    style: TextStyle(color: kStatusDueSoon, fontSize: 13),
                  ),
                ],

                if (validationError != null &&
                    _titleController.text.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    validationError,
                    style: const TextStyle(color: kStatusLate, fontSize: 13),
                  ),
                ],

                if (_isEdit) ...[
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: _delete,
                    icon: const Icon(Icons.delete_outline, color: kStatusLate),
                    label: Text(
                      _isTask ? 'Delete Task' : 'Delete Event',
                      style: const TextStyle(color: kStatusLate),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: kStatusLate),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTaskCards() {
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tags',
                  style: TextStyle(color: kTextMuted, fontSize: 11),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.school, size: 18, color: kTextMuted),
                    const SizedBox(width: 8),
                    const Text('Course', style: TextStyle(fontSize: 13)),
                    const Spacer(),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 140),
                      child: DropdownButton<String>(
                        value: _courseId,
                        isExpanded: true,
                        underline: const SizedBox(),
                        dropdownColor: kSurfaceStrong,
                        style: const TextStyle(color: kText, fontSize: 13),
                        items: [
                          const DropdownMenuItem(
                            value: 'other',
                            child: Text('Other'),
                          ),
                          ...appController.courses.courses.map(
                            (c) => DropdownMenuItem(
                              value: c.id,
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: Color(c.colorValue),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(c.name),
                                ],
                              ),
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _courseId = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.category, size: 18, color: kTextMuted),
                    const SizedBox(width: 8),
                    const Text('Category', style: TextStyle(fontSize: 13)),
                    const Spacer(),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 140),
                      child: DropdownButton<TaskCategory>(
                        value: _category,
                        isExpanded: true,
                        underline: const SizedBox(),
                        dropdownColor: kSurfaceStrong,
                        style: const TextStyle(color: kText, fontSize: 13),
                        items: TaskCategory.values
                            .map(
                              (c) => DropdownMenuItem(
                                value: c,
                                child: Text(categoryLabel(c)),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _category = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.flag_outlined,
                      size: 18,
                      color: kTextMuted,
                    ),
                    const SizedBox(width: 8),
                    const Text('Priority', style: TextStyle(fontSize: 13)),
                    const Spacer(),
                    _buildPriorityDropdown(),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        Card(
          child: SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 2,
            ),
            visualDensity: VisualDensity.compact,
            title: const Text('Auto-schedule', style: TextStyle(fontSize: 13)),
            subtitle: const Text(
              'SyncKo will find the best time',
              style: TextStyle(color: kTextMuted, fontSize: 11),
            ),
            value: _autoSchedule,
            onChanged: (val) => setState(() => _autoSchedule = val),
          ),
        ),
        const SizedBox(height: 8),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Due date',
                  style: TextStyle(color: kTextMuted, fontSize: 11),
                ),
                const SizedBox(height: 6),
                _buildDueDateRow(),
                const Divider(height: 24),
                Text(
                  _autoSchedule ? 'Duration & Availability' : 'Duration',
                  style: const TextStyle(color: kTextMuted, fontSize: 11),
                ),
                const SizedBox(height: 6),
                _autoSchedule ? _buildAutoTime() : _buildFixedTime(),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Notes',
                  style: TextStyle(color: kTextMuted, fontSize: 11),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _notesController,
                  maxLines: 3,
                  style: const TextStyle(fontSize: 13),
                  decoration: const InputDecoration(
                    hintText: 'Add Notes',
                    hintStyle: TextStyle(color: kTextMuted, fontSize: 13),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateTimeRow(
    DateTime date,
    TimeOfDay time, {
    required ValueChanged<DateTime> onDateChanged,
    required ValueChanged<TimeOfDay> onTimeChanged,
  }) {
    return Row(
      children: [
        DateField(date: date, onChanged: onDateChanged),
        const SizedBox(width: 6),
        InkWell(
          onTap: () async {
            final picked = await showTimeListPicker(context, initial: time);
            if (picked != null) onTimeChanged(picked);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: kSurfaceStrong,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: kBorder),
            ),
            child: Text(
              formatTimeOfDay(time),
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDueDateRow() {
    return _buildDateTimeRow(
      _dueDate,
      _dueTime,
      onDateChanged: (d) => setState(() => _dueDate = d),
      onTimeChanged: (t) => setState(() => _dueTime = t),
    );
  }

  Widget _buildPriorityDropdown() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 140),
      child: DropdownButton<TaskPriority>(
        value: _priority,
        isExpanded: true,
        underline: const SizedBox(),
        dropdownColor: kSurfaceStrong,
        style: const TextStyle(color: kText, fontSize: 13),
        items: TaskPriority.values.map((p) {
          final color = priorityColor(p);
          return DropdownMenuItem<TaskPriority>(
            value: p,
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  priorityLabel(p),
                  style: TextStyle(color: color, fontSize: 13),
                ),
              ],
            ),
          );
        }).toList(),
        onChanged: (val) {
          if (val != null) setState(() => _priority = val);
        },
      ),
    );
  }

  Widget _buildAutoTime() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.hourglass_empty, size: 18, color: kTextMuted),
            const SizedBox(width: 8),
            const Text('I need'),
            const SizedBox(width: 6),
            InkWell(
              onTap: () async {
                final mins = await showDurationPicker(
                  context,
                  initialMinutes: _durationMin,
                );
                if (mins != null) setState(() => _durationMin = mins);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: kPrimary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: kPrimary),
                ),
                child: Text(
                  formatDuration(_durationMin),
                  style: const TextStyle(
                    color: kPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Divider(),
        Row(
          children: [
            const Icon(Icons.start, size: 18, color: kTextMuted),
            const SizedBox(width: 8),
            Text(
              _startAfterNow ? 'Can be started: Now' : 'Can be started: Date',
            ),
            const Spacer(),
            TextButton(
              onPressed: () => _showStartAfterDialog(),
              child: const Text('Change'),
            ),
          ],
        ),
        if (!_startAfterNow &&
            _startAfterDate != null &&
            _startAfterTime != null) ...[
          Padding(
            padding: const EdgeInsets.only(left: 32),
            child: Text(
              '${formatDay(_startAfterDate!)} at ${formatTimeOfDay(_startAfterTime!)}',
              style: const TextStyle(color: kTextMuted, fontSize: 13),
            ),
          ),
        ],
      ],
    );
  }

  void _showStartAfterDialog() {
    bool tempNow = _startAfterNow;
    DateTime tempDate = _startAfterDate ?? DateTime.now();
    TimeOfDay tempTime = _startAfterTime ?? TimeOfDay.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          title: const Text('Can be started'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioGroup<bool>(
                groupValue: tempNow,
                onChanged: (val) {
                  if (val != null) setDialogState(() => tempNow = val);
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RadioListTile<bool>(
                      contentPadding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      horizontalTitleGap: 8,
                      minLeadingWidth: 24,
                      title: const Text('Now', style: TextStyle(fontSize: 13)),
                      value: true,
                    ),
                    RadioListTile<bool>(
                      contentPadding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      horizontalTitleGap: 8,
                      minLeadingWidth: 24,
                      title: const Text(
                        'Date & Time',
                        style: TextStyle(fontSize: 13),
                      ),
                      value: false,
                      subtitle: tempNow
                          ? null
                          : Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: _buildDateTimeRow(
                                tempDate,
                                tempTime,
                                onDateChanged: (d) =>
                                    setDialogState(() => tempDate = d),
                                onTimeChanged: (t) =>
                                    setDialogState(() => tempTime = t),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                setState(() {
                  _startAfterNow = tempNow;
                  if (!tempNow) {
                    _startAfterDate = tempDate;
                    _startAfterTime = tempTime;
                  } else {
                    _startAfterDate = null;
                    _startAfterTime = null;
                  }
                });
                Navigator.pop(context);
              },
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFixedTime() {
    return Column(
      children: [
        Row(
          children: [
            const Icon(Icons.access_time, size: 18, color: kTextMuted),
            const SizedBox(width: 8),
            const Text('Start'),
            const Spacer(),
            DateField(
              date: _startDate,
              onChanged: (d) => setState(() => _startDate = d),
            ),
            const SizedBox(width: 6),
            InkWell(
              onTap: () async {
                final picked = await showTimeListPicker(
                  context,
                  initial: _startTime,
                );
                if (picked != null) setState(() => _startTime = picked);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: kSurfaceStrong,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: kBorder),
                ),
                child: Text(
                  formatTimeOfDay(_startTime),
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.access_time_filled, size: 18, color: kTextMuted),
            const SizedBox(width: 8),
            const Text('End'),
            const Spacer(),
            DateField(
              date: _endDate,
              onChanged: (d) => setState(() => _endDate = d),
            ),
            const SizedBox(width: 6),
            InkWell(
              onTap: () async {
                final picked = await showTimeListPicker(
                  context,
                  initial: _endTime,
                );
                if (picked != null) setState(() => _endTime = picked);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: kSurfaceStrong,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: kBorder),
                ),
                child: Text(
                  formatTimeOfDay(_endTime),
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEventCards() {
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Color',
                  style: TextStyle(color: kTextMuted, fontSize: 11),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: defaultCourseColors.map((c) {
                    final isSelected = _eventColor == c;
                    return InkWell(
                      onTap: () => setState(() => _eventColor = c),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: Colors.white, width: 2)
                              : null,
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                size: 14,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Duration',
                  style: TextStyle(color: kTextMuted, fontSize: 11),
                ),
                const SizedBox(height: 6),
                _buildFixedTime(),
                const SizedBox(height: 12),
                const Text(
                  'Location',
                  style: TextStyle(color: kTextMuted, fontSize: 11),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _locationController,
                  style: const TextStyle(fontSize: 13),
                  decoration: const InputDecoration(
                    hintText: 'Add Location/Room',
                    hintStyle: TextStyle(color: kTextMuted, fontSize: 13),
                    prefixIcon: Icon(Icons.location_on_outlined, size: 18),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Notes',
                  style: TextStyle(color: kTextMuted, fontSize: 11),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _notesController,
                  maxLines: 3,
                  style: const TextStyle(fontSize: 13),
                  decoration: const InputDecoration(
                    hintText: 'Add Notes',
                    hintStyle: TextStyle(color: kTextMuted, fontSize: 13),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
