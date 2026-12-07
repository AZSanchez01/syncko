import 'package:flutter/material.dart';

import '../global_components/app_page_title.dart';
import '../global_components/app_theme.dart';
import '../global_components/ui_timing.dart';
import '../global_components/view_options_menu.dart';

class WeekTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final int lateCount;
  final VoidCallback onToday;
  final VoidCallback onShowLate;
  final Future<String> Function() onRebalance;
  final ValueChanged<int> onDayCountChanged;

  const WeekTopBar({
    super.key,
    required this.title,
    required this.lateCount,
    required this.onToday,
    required this.onShowLate,
    required this.onRebalance,
    required this.onDayCountChanged,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  Future<void> _showRebalanceMessage(BuildContext context) async {
    final message = await onRebalance();
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(message), duration: kSnackBarDuration),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: AppPageTitle(title),
      actions: [
        TextButton(onPressed: onToday, child: const Text('Today')),
        if (lateCount > 0)
          TextButton.icon(
            style: TextButton.styleFrom(
              backgroundColor: kStatusLate.withValues(alpha: 0.15),
              foregroundColor: kStatusLate,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
            onPressed: onShowLate,
            icon: const Icon(Icons.warning_amber_rounded),
            label: Text(
              '$lateCount',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        const SizedBox(width: 8),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          onPressed: () => _showRebalanceMessage(context),
          icon: const Icon(Icons.autorenew, size: 16),
          label: const Text('Rebalance', style: TextStyle(fontSize: 13)),
        ),
        ViewOptionsMenu(
          dayOptions: const [1, 3, 5, 7],
          onDaySelected: onDayCountChanged,
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
