import 'package:flutter/material.dart';
import 'package:kalender/kalender.dart';

import '../../models/calendar_item.dart';
import '../../models/task.dart';
import 'app_theme.dart';
import 'picker_widgets.dart';

/// Tile builders with drag, drop, and resize previews.
TileComponents interactiveTileComponents() {
  return TileComponents(
    tileBuilder: buildCalendarTile,
    dropTargetTile: buildDragPreviewTile,
    tileWhenDraggingBuilder: buildDraggingTile,
    feedbackTileBuilder: buildFeedbackTile,
  );
}

/// Clips tile text without triggering overflow errors on short tiles.
Widget clippedTileContent(Widget child) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(4),
    child: OverflowBox(
      alignment: Alignment.topLeft,
      maxHeight: double.infinity,
      child: child,
    ),
  );
}

Widget buildDragPreviewTile(BuildContext context, KalenderEvent event) {
  return DecoratedBox(
    decoration: BoxDecoration(
      color: kPrimary.withValues(alpha: 0.12),
      border: Border.all(color: kAccent, width: 2),
      borderRadius: BorderRadius.circular(6),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: buildCalendarTile(context, event, event.dateTimeRange),
    ),
  );
}

Widget buildDraggingTile(BuildContext context, KalenderEvent event) {
  return Opacity(
    opacity: 0.35,
    child: buildCalendarTile(context, event, event.dateTimeRange),
  );
}

Widget buildFeedbackTile(BuildContext context, KalenderEvent event, Size size) {
  if (size.isEmpty) return const SizedBox.shrink();
  return Material(
    type: MaterialType.transparency,
    child: SizedBox(
      width: size.width,
      height: size.height,
      child: buildDragPreviewTile(context, event),
    ),
  );
}

Widget buildCalendarTile(
  BuildContext context,
  KalenderEvent event,
  KalenderDateTimeRange tileRange,
) {
  final item = event as CalendarItem;

  return LayoutBuilder(
    builder: (context, constraints) {
      final height = constraints.maxHeight;
      final isShort = height < 34;

      if (item.type == ItemType.course ||
          item.type == ItemType.event ||
          item.type == ItemType.draft) {
        final textColor = contrastTextColor(item.color);
        final subtextColor = textColor.withValues(alpha: 0.7);

        return Container(
          margin: const EdgeInsets.all(1),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: BoxDecoration(
            color: item.color,
            borderRadius: BorderRadius.circular(4),
          ),
          child: clippedTileContent(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.title,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (!isShort) ...[
                  Text(
                    formatRange(item.start, item.end),
                    style: TextStyle(color: subtextColor, fontSize: 10),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (item.subtitle.isNotEmpty)
                    Text(
                      item.subtitle,
                      style: TextStyle(color: subtextColor, fontSize: 10),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ],
            ),
          ),
        );
      }

      // Task item
      Border? statusBorder;
      if (item.status == TaskStatus.late) {
        statusBorder = Border.all(color: kStatusLate, width: 2);
      } else if (item.status == TaskStatus.dueSoon) {
        statusBorder = Border.all(color: kStatusDueSoon, width: 2);
      }

      double alpha = item.isCompleted ? 0.20 : 0.35;
      final fillBg = item.color.withValues(alpha: alpha);

      return Container(
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          color: fillBg,
          borderRadius: BorderRadius.circular(4),
          border: statusBorder,
        ),
        child: clippedTileContent(
          Row(
            children: [
              // Left color stripe
              Container(
                width: 3,
                decoration: BoxDecoration(
                  color: item.color,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(4),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          if (item.isCompleted) ...[
                            const Icon(
                              Icons.check_circle,
                              size: 12,
                              color: kStatusOnTrack,
                            ),
                            const SizedBox(width: 3),
                          ] else if (!item.isAutoScheduled) ...[
                            const Icon(
                              Icons.push_pin,
                              size: 12,
                              color: kTextMuted,
                            ),
                            const SizedBox(width: 3),
                          ],
                          Expanded(
                            child: Text(
                              item.title,
                              style: TextStyle(
                                color: kText,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                decoration: item.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      if (!isShort) ...[
                        Text(
                          formatRange(item.start, item.end),
                          style: const TextStyle(
                            color: kTextMuted,
                            fontSize: 10,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (item.subtitle.isNotEmpty)
                          Text(
                            item.subtitle,
                            style: const TextStyle(
                              color: kTextMuted,
                              fontSize: 10,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
