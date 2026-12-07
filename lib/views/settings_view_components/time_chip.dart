import 'package:flutter/material.dart';

import '../global_components/app_theme.dart';
import '../global_components/picker_widgets.dart';

class TimeChip extends StatelessWidget {
  final TimeOfDay time;
  final VoidCallback onTap;

  const TimeChip({super.key, required this.time, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        decoration: BoxDecoration(
          color: kSurfaceStrong,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: kBorder),
        ),
        child: Text(
          formatTimeOfDay(time),
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11),
        ),
      ),
    );
  }
}
