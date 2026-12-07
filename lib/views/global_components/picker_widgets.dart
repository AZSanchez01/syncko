import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'app_theme.dart';

String formatDuration(int minutes) {
  if (minutes < 60) return '${minutes}m';
  int h = minutes ~/ 60;
  int m = minutes % 60;
  if (m == 0) return '${h}h';
  return '${h}h ${m}m';
}

String formatDay(DateTime d) {
  return DateFormat('EEE d MMM').format(d.toLocal());
}

String formatTime(DateTime d) {
  return DateFormat('HH:mm').format(d.toLocal());
}

String formatTimeOfDay(TimeOfDay t) {
  final h = t.hour.toString().padLeft(2, '0');
  final m = t.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

String formatRange(DateTime start, DateTime end) {
  return '${formatTime(start)} – ${formatTime(end)}';
}

class DateField extends StatelessWidget {
  final DateTime date;
  final ValueChanged<DateTime> onChanged;
  final String? label;

  const DateField({
    super.key,
    required this.date,
    required this.onChanged,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime(2035),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.dark(
                  primary: kPrimary,
                  onPrimary: Colors.black,
                  surface: kSurface,
                  onSurface: kText,
                ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) {
          onChanged(
            DateTime(
              picked.year,
              picked.month,
              picked.day,
              date.hour,
              date.minute,
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: kSurfaceStrong,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: kBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.calendar_today, size: 14, color: kTextMuted),
            const SizedBox(width: 6),
            Text(
              formatDay(date),
              style: const TextStyle(color: kText, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

Future<TimeOfDay?> showTimeListPicker(
  BuildContext context, {
  required TimeOfDay initial,
  String title = 'Select time',
}) async {
  return showDialog<TimeOfDay>(
    context: context,
    builder: (context) => _TimeListDialog(initial: initial, title: title),
  );
}

class _TimeListDialog extends StatefulWidget {
  final TimeOfDay initial;
  final String title;

  const _TimeListDialog({required this.initial, required this.title});

  @override
  State<_TimeListDialog> createState() => _TimeListDialogState();
}

class _TimeListDialogState extends State<_TimeListDialog> {
  late final TextEditingController _controller;
  late final ScrollController _scrollController;
  late TimeOfDay _selected;
  String? _errorText;
  final List<TimeOfDay> _steps = [];

  @override
  void initState() {
    super.initState();
    _selected = widget.initial;
    _controller = TextEditingController(text: formatTimeOfDay(_selected));
    _scrollController = ScrollController();

    // 15-minute steps 00:00 to 23:45 plus 23:59
    for (int h = 0; h < 24; h++) {
      for (int m = 0; m < 60; m += 15) {
        _steps.add(TimeOfDay(hour: h, minute: m));
      }
    }
    _steps.add(const TimeOfDay(hour: 23, minute: 59));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToSelected();
    });
  }

  void _scrollToSelected() {
    int index = _steps.indexWhere(
      (t) =>
          t.hour == _selected.hour && (t.minute - _selected.minute).abs() < 8,
    );
    if (index >= 0 && _scrollController.hasClients) {
      double target = (index * 44.0) - 80;
      if (target < 0) target = 0;
      _scrollController.jumpTo(target);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onTyped(String text) {
    final parsed = _parseInput(text);
    if (parsed != null) {
      setState(() {
        _selected = parsed;
        _errorText = null;
      });
      _scrollToSelected();
    } else {
      setState(() {
        _errorText = 'Invalid time';
      });
    }
  }

  TimeOfDay? _parseInput(String s) {
    String clean = s.trim().replaceAll(':', '');
    int? hour;
    int? min;

    if (clean.length == 1 || clean.length == 2) {
      hour = int.tryParse(clean);
      min = 0;
    } else if (clean.length == 3) {
      hour = int.tryParse(clean.substring(0, 1));
      min = int.tryParse(clean.substring(1));
    } else if (clean.length == 4) {
      hour = int.tryParse(clean.substring(0, 2));
      min = int.tryParse(clean.substring(2));
    }

    if (hour != null &&
        min != null &&
        hour >= 0 &&
        hour < 24 &&
        min >= 0 &&
        min < 60) {
      return TimeOfDay(hour: hour, minute: min);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340, maxHeight: 480),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, _selected),
                    child: const Text('Done'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                keyboardType: TextInputType.datetime,
                decoration: InputDecoration(
                  labelText: 'Time (HH:mm)',
                  errorText: _errorText,
                  prefixIcon: const Icon(Icons.access_time, size: 18),
                ),
                onChanged: _onTyped,
              ),
              const SizedBox(height: 12),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: _steps.length,
                  itemBuilder: (context, index) {
                    final item = _steps[index];
                    final isSelected =
                        item.hour == _selected.hour &&
                        item.minute == _selected.minute;
                    return ListTile(
                      dense: true,
                      selected: isSelected,
                      selectedTileColor: kPrimary.withValues(alpha: 0.15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      title: Text(
                        formatTimeOfDay(item),
                        style: TextStyle(
                          color: isSelected ? kPrimary : kText,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.normal,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _selected = item;
                          _controller.text = formatTimeOfDay(item);
                          _errorText = null;
                        });
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<int?> showDurationPicker(
  BuildContext context, {
  required int initialMinutes,
}) async {
  return showDialog<int>(
    context: context,
    builder: (context) => _DurationPickerDialog(initialMinutes: initialMinutes),
  );
}

class _DurationPickerDialog extends StatefulWidget {
  final int initialMinutes;

  const _DurationPickerDialog({required this.initialMinutes});

  @override
  State<_DurationPickerDialog> createState() => _DurationPickerDialogState();
}

class _DurationPickerDialogState extends State<_DurationPickerDialog> {
  late final TextEditingController _hoursController;
  late final TextEditingController _minsController;
  String? _error;

  static const List<int> _presetOptions = [30, 45, 60, 90, 120, 150, 180, 240];

  @override
  void initState() {
    super.initState();
    int h = widget.initialMinutes ~/ 60;
    int m = widget.initialMinutes % 60;
    _hoursController = TextEditingController(text: h.toString());
    _minsController = TextEditingController(text: m.toString());
  }

  @override
  void dispose() {
    _hoursController.dispose();
    _minsController.dispose();
    super.dispose();
  }

  int _calculateMinutes() {
    int h = int.tryParse(_hoursController.text) ?? 0;
    int m = int.tryParse(_minsController.text) ?? 0;
    return (h * 60) + m;
  }

  void _submit() {
    int total = _calculateMinutes();
    if (total < 5) {
      setState(() => _error = 'Minimum duration is 5 minutes');
      return;
    }
    Navigator.pop(context, total);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Text(
                    'Duration',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  FilledButton(onPressed: _submit, child: const Text('Done')),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _hoursController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Hours',
                        suffixText: 'h',
                      ),
                      onChanged: (_) => setState(() => _error = null),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _minsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Minutes',
                        suffixText: 'm',
                      ),
                      onChanged: (_) => setState(() => _error = null),
                    ),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: const TextStyle(color: kStatusLate, fontSize: 12),
                ),
              ],
              const SizedBox(height: 16),
              const Text(
                'PRESETS',
                style: TextStyle(
                  color: kTextMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.06,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButton<int?>(
                value: _presetOptions.contains(_calculateMinutes())
                    ? _calculateMinutes()
                    : null,
                isExpanded: true,
                hint: const Text('Select preset'),
                underline: const SizedBox(),
                dropdownColor: kSurfaceStrong,
                style: const TextStyle(color: kText, fontSize: 13),
                items: _presetOptions.map((mins) {
                  return DropdownMenuItem<int?>(
                    value: mins,
                    child: Text(formatDuration(mins)),
                  );
                }).toList(),
                onChanged: (mins) {
                  if (mins == null) return;
                  setState(() {
                    _hoursController.text = (mins ~/ 60).toString();
                    _minsController.text = (mins % 60).toString();
                    _error = null;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
