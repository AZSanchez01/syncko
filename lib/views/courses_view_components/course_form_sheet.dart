import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';
import '../../models/course.dart';
import '../global_components/app_theme.dart';
import '../global_components/picker_widgets.dart';

Future<void> showCourseForm(
  BuildContext context, {
  int? weekday,
  int? startMin,
  int? endMin,
  String? slotId,
}) async {
  final isWide = MediaQuery.of(context).size.width >= 900;
  if (isWide) {
    await showDialog(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 720),
          child: _CourseFormContent(
            initialWeekday: weekday,
            initialStartMin: startMin,
            initialEndMin: endMin,
            slotId: slotId,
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
        child: _CourseFormContent(
          initialWeekday: weekday,
          initialStartMin: startMin,
          initialEndMin: endMin,
          slotId: slotId,
        ),
      ),
    );
  }
}

class _CourseFormContent extends StatefulWidget {
  final int? initialWeekday;
  final int? initialStartMin;
  final int? initialEndMin;
  final String? slotId;

  const _CourseFormContent({
    this.initialWeekday,
    this.initialStartMin,
    this.initialEndMin,
    this.slotId,
  });

  @override
  State<_CourseFormContent> createState() => _CourseFormContentState();
}

class _CourseFormContentState extends State<_CourseFormContent> {
  late final TextEditingController _nameController;
  late final TextEditingController _roomController;

  String? _selectedCourseId; // null = "New course"
  int _colorValue = defaultCourseColors.first;
  int _weekday = 1; // 1 = Mon ... 7 = Sun
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 30);

  ClassSlot? _existingSlot;
  bool _saving = false;

  static const List<String> _weekdayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _roomController = TextEditingController();

    _weekday = widget.initialWeekday ?? 1;

    if (widget.initialStartMin != null) {
      int sm = widget.initialStartMin!;
      _startTime = TimeOfDay(hour: sm ~/ 60, minute: sm % 60);
    }
    if (widget.initialEndMin != null) {
      int em = widget.initialEndMin!;
      _endTime = TimeOfDay(hour: em ~/ 60, minute: em % 60);
    }

    if (widget.slotId != null) {
      for (ClassSlot s in appController.courses.slots) {
        if (s.id == widget.slotId) {
          _existingSlot = s;
          break;
        }
      }
      if (_existingSlot != null) {
        _selectedCourseId = _existingSlot!.courseId;
        _weekday = _existingSlot!.weekday;
        _startTime = TimeOfDay(
          hour: _existingSlot!.startMin ~/ 60,
          minute: _existingSlot!.startMin % 60,
        );
        _endTime = TimeOfDay(
          hour: _existingSlot!.endMin ~/ 60,
          minute: _existingSlot!.endMin % 60,
        );
        _roomController.text = _existingSlot!.room;

        Course? c = appController.courses.findCourse(_existingSlot!.courseId);
        if (c != null) {
          _nameController.text = c.name;
          _colorValue = c.colorValue;
        }
      }
    } else {
      // Pick next unused color if possible
      for (int c in defaultCourseColors) {
        bool used = appController.courses.courses.any(
          (crs) => crs.colorValue == c,
        );
        if (!used) {
          _colorValue = c;
          break;
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  bool get _usesExistingCourse {
    final selectedCourseId = _selectedCourseId;
    return selectedCourseId != null &&
        appController.courses.findCourse(selectedCourseId) != null;
  }

  int _timeToMinutes(TimeOfDay t) => t.hour * 60 + t.minute;

  String? _validate() {
    if (_nameController.text.trim().isEmpty) {
      return 'Course name is required';
    }
    int sMin = _timeToMinutes(_startTime);
    int eMin = _timeToMinutes(_endTime);
    if (eMin <= sMin) {
      return 'End time must be after start time';
    }
    return null;
  }

  bool _hasOverlap() {
    int sMin = _timeToMinutes(_startTime);
    int eMin = _timeToMinutes(_endTime);
    for (ClassSlot s in appController.courses.slots) {
      if (_existingSlot != null && s.id == _existingSlot!.id) continue;
      if (s.weekday == _weekday) {
        if (sMin < s.endMin && eMin > s.startMin) {
          return true;
        }
      }
    }
    return false;
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || _saving) return;

    int sMin = _timeToMinutes(_startTime);
    int eMin = _timeToMinutes(_endTime);
    if (eMin <= sMin) return;

    _saving = true;
    try {
      String courseId = _selectedCourseId ?? appController.newId();
      Course? existingCourse = appController.courses.findCourse(courseId);
      Course? courseToSave;
      if (existingCourse == null) {
        courseToSave = Course(
          id: courseId,
          name: name,
          colorValue: _colorValue,
        );
      } else if (existingCourse.colorValue != _colorValue) {
        // Keep the existing course name when updating its color
        existingCourse.colorValue = _colorValue;
        courseToSave = existingCourse;
      }

      if (_existingSlot != null) {
        _existingSlot!.courseId = courseId;
        _existingSlot!.weekday = _weekday;
        _existingSlot!.startMin = sMin;
        _existingSlot!.endMin = eMin;
        _existingSlot!.room = _roomController.text.trim();
        await appController.saveClassSlot(_existingSlot!, course: courseToSave);
      } else {
        final slot = ClassSlot(
          id: appController.newId(),
          courseId: courseId,
          weekday: _weekday,
          startMin: sMin,
          endMin: eMin,
          room: _roomController.text.trim(),
        );
        await appController.saveClassSlot(slot, course: courseToSave);
      }
    } finally {
      _saving = false;
    }

    if (mounted) Navigator.pop(context);
  }

  Future<void> _deleteSlot() async {
    if (_existingSlot == null || _saving) return;
    _saving = true;
    try {
      final slotCourseId = _existingSlot!.courseId;
      await appController.deleteClassSlot(_existingSlot!.id);

      final otherSlots = appController.courses.slotsOf(slotCourseId);
      if (otherSlots.isEmpty && mounted) {
        final shouldDeleteCourse = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Course?'),
            content: const Text(
              'This course has no other classes. Do you want to remove the course completely?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Keep Course'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                style: FilledButton.styleFrom(backgroundColor: kStatusLate),
                child: const Text('Delete Course'),
              ),
            ],
          ),
        );
        if (shouldDeleteCourse == true) {
          await appController.deleteCourse(slotCourseId);
        }
      }
    } finally {
      _saving = false;
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final validationError = _validate();
    final canSubmit = validationError == null;
    final overlap = _hasOverlap();
    final nameLocked = _usesExistingCourse;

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
              Text(
                _existingSlot != null ? 'Edit Class' : 'New Class',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: canSubmit ? _save : null,
                child: const Text('Save'),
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
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Course',
                          style: TextStyle(color: kTextMuted, fontSize: 11),
                        ),
                        const SizedBox(height: 6),
                        DropdownButton<String?>(
                          isExpanded: true,
                          value: _selectedCourseId,
                          underline: const SizedBox(),
                          dropdownColor: kSurfaceStrong,
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('+ New Course'),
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
                            setState(() {
                              _selectedCourseId = val;
                              if (val != null) {
                                Course? c = appController.courses.findCourse(
                                  val,
                                );
                                if (c != null) {
                                  _nameController.text = c.name;
                                  _colorValue = c.colorValue;
                                }
                              } else {
                                _nameController.clear();
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _nameController,
                          enabled: !nameLocked,
                          style: TextStyle(
                            color: nameLocked ? kTextMuted : kText,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Course Name',
                            hintText: 'e.g. Software Engineering',
                            labelStyle: const TextStyle(color: kTextMuted),
                            disabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: kBorder),
                            ),
                          ),
                          onChanged: nameLocked ? null : (_) => setState(() {}),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Color',
                          style: TextStyle(color: kTextMuted, fontSize: 11),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: defaultCourseColors.map((c) {
                            final isSelected = _colorValue == c;
                            return InkWell(
                              onTap: () => setState(() => _colorValue = c),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: Color(c),
                                  shape: BoxShape.circle,
                                  border: isSelected
                                      ? Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        )
                                      : null,
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check,
                                        size: 16,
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
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_view_day,
                              size: 20,
                              color: kTextMuted,
                            ),
                            const SizedBox(width: 8),
                            const Text('Day of Week'),
                            const Spacer(),
                            DropdownButton<int>(
                              value: _weekday,
                              underline: const SizedBox(),
                              dropdownColor: kSurfaceStrong,
                              items: List.generate(
                                7,
                                (i) => DropdownMenuItem(
                                  value: i + 1,
                                  child: Text(_weekdayNames[i]),
                                ),
                              ),
                              onChanged: (val) {
                                if (val != null) setState(() => _weekday = val);
                              },
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 20,
                              color: kTextMuted,
                            ),
                            const SizedBox(width: 8),
                            const Text('Start'),
                            const Spacer(),
                            InkWell(
                              onTap: () async {
                                final picked = await showTimeListPicker(
                                  context,
                                  initial: _startTime,
                                );
                                if (picked != null) {
                                  setState(() => _startTime = picked);
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: kSurfaceStrong,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: kBorder),
                                ),
                                child: Text(formatTimeOfDay(_startTime)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time_filled,
                              size: 20,
                              color: kTextMuted,
                            ),
                            const SizedBox(width: 8),
                            const Text('End'),
                            const Spacer(),
                            InkWell(
                              onTap: () async {
                                final picked = await showTimeListPicker(
                                  context,
                                  initial: _endTime,
                                );
                                if (picked != null) {
                                  setState(() => _endTime = picked);
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: kSurfaceStrong,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: kBorder),
                                ),
                                child: Text(formatTimeOfDay(_endTime)),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        TextField(
                          controller: _roomController,
                          decoration: const InputDecoration(
                            labelText: 'Room / Location (optional)',
                            prefixIcon: Icon(Icons.room_outlined, size: 20),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                if (overlap) ...[
                  const SizedBox(height: 6),
                  const Text(
                    'Note: This slot overlaps with another scheduled class.',
                    style: TextStyle(color: kStatusDueSoon, fontSize: 13),
                  ),
                ],

                if (validationError != null &&
                    _nameController.text.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    validationError,
                    style: const TextStyle(color: kStatusLate, fontSize: 13),
                  ),
                ],

                if (_existingSlot != null) ...[
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: _deleteSlot,
                    icon: const Icon(Icons.delete_outline, color: kStatusLate),
                    label: const Text(
                      'Delete Class Slot',
                      style: TextStyle(color: kStatusLate),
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
}
