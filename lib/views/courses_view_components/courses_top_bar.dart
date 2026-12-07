import 'package:flutter/material.dart';

import '../global_components/app_page_title.dart';
import '../global_components/view_options_menu.dart';
import 'courses_add_button.dart';

class CoursesTopBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onAddClass;
  final ValueChanged<int> onDayCountChanged;

  const CoursesTopBar({
    super.key,
    required this.onAddClass,
    required this.onDayCountChanged,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const AppPageTitle('My Courses'),
      actions: [
        CoursesAddButton(onPressed: onAddClass),
        ViewOptionsMenu(
          dayOptions: const [1, 3, 5, 7],
          onDaySelected: onDayCountChanged,
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
