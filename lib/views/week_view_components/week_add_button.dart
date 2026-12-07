import 'package:flutter/material.dart';

import '../global_components/app_theme.dart';

class WeekAddButton extends StatelessWidget {
  final VoidCallback onPressed;

  const WeekAddButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: 'week-add-fab',
      onPressed: onPressed,
      backgroundColor: kPrimary,
      foregroundColor: Colors.black,
      child: const Icon(Icons.add),
    );
  }
}
