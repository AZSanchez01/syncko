import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CoursesDayHeader extends StatelessWidget {
  final DateTime date;

  const CoursesDayHeader({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        DateFormat('EEE').format(date),
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
      ),
    );
  }
}
