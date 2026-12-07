import 'package:flutter/material.dart';

class CoursesAddButton extends StatelessWidget {
  final VoidCallback onPressed;

  const CoursesAddButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.add),
      tooltip: 'Add class',
      onPressed: onPressed,
    );
  }
}
