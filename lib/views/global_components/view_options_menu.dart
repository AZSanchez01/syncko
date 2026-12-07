import 'package:flutter/material.dart';

import 'app_routes.dart';

/// Three-dot menu with optional day-count choices and Settings.
class ViewOptionsMenu extends StatelessWidget {
  final List<int> dayOptions;
  final ValueChanged<int>? onDaySelected;

  const ViewOptionsMenu({
    super.key,
    this.dayOptions = const [],
    this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    final showDayOptions = dayOptions.isNotEmpty && onDaySelected != null;

    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      tooltip: 'More options',
      onSelected: (val) {
        if (val == 'settings') {
          Navigator.pushNamed(context, AppRoutes.settings);
          return;
        }

        final days = int.tryParse(val);
        if (days != null) onDaySelected?.call(days);
      },
      itemBuilder: (context) => [
        if (showDayOptions) ...[
          ...dayOptions.map(
            (days) => PopupMenuItem(
              value: days.toString(),
              child: Text(days == 1 ? '1 Day' : '$days Days'),
            ),
          ),
          const PopupMenuDivider(),
        ],
        const PopupMenuItem(value: 'settings', child: Text('Settings')),
      ],
    );
  }
}
