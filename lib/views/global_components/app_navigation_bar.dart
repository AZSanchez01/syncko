import 'package:flutter/material.dart';

import 'app_routes.dart';

class _NavItem {
  final IconData icon;
  final String label;
  final String route;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
  });
}

/// Shared bottom navigation bar for the four main screens.
class AppNavigationBar extends StatelessWidget {
  final int currentIndex;

  const AppNavigationBar({super.key, required this.currentIndex});

  static const List<_NavItem> _items = [
    _NavItem(
      icon: Icons.calendar_view_week,
      label: 'Week',
      route: AppRoutes.week,
    ),
    _NavItem(
      icon: Icons.calendar_month,
      label: 'Month',
      route: AppRoutes.month,
    ),
    _NavItem(icon: Icons.checklist, label: 'Tasks', route: AppRoutes.tasks),
    _NavItem(icon: Icons.school, label: 'Courses', route: AppRoutes.courses),
  ];

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (index) {
        if (index == currentIndex) return;
        Navigator.pushReplacementNamed(context, _items[index].route);
      },
      destinations: _items
          .map(
            (item) =>
                NavigationDestination(icon: Icon(item.icon), label: item.label),
          )
          .toList(),
    );
  }
}
