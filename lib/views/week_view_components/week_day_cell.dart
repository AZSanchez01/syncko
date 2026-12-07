import 'package:flutter/material.dart';
import 'package:kalender/kalender.dart';

import '../../controllers/app_controller.dart';

class WeekDayCell extends StatelessWidget {
  final DayCellDetails details;

  const WeekDayCell({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    final dayHours = appController.settings.value.hoursFor(
      details.date.weekday,
    );
    final heightPerMinute = details.heightPerMinute;

    if (!dayHours.enabled) {
      return Container(color: Colors.black.withValues(alpha: 0.25));
    }

    final topShadingHeight =
        (dayHours.startMin - details.timeOfDayRange.start.hour * 60) *
        heightPerMinute;
    final bottomShadingHeight =
        (details.timeOfDayRange.end.hour * 60 - dayHours.endMin) *
        heightPerMinute;

    return Stack(
      children: [
        if (topShadingHeight > 0)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: topShadingHeight,
            child: Container(color: Colors.black.withValues(alpha: 0.20)),
          ),
        if (bottomShadingHeight > 0)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: bottomShadingHeight,
            child: Container(color: Colors.black.withValues(alpha: 0.20)),
          ),
      ],
    );
  }
}
