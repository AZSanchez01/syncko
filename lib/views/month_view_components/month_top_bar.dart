import 'package:flutter/material.dart';

import '../global_components/app_page_title.dart';
import '../global_components/view_options_menu.dart';

class MonthTopBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onToday;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const MonthTopBar({
    super.key,
    required this.onToday,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const AppPageTitle('Month'),
      actions: [
        TextButton(onPressed: onToday, child: const Text('Today')),
        IconButton(
          icon: const Icon(Icons.chevron_left),
          tooltip: 'Previous month',
          onPressed: onPrevious,
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          tooltip: 'Next month',
          onPressed: onNext,
        ),
        const ViewOptionsMenu(),
        const SizedBox(width: 8),
      ],
    );
  }
}
