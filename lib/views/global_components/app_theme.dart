import 'package:flutter/material.dart';
import 'package:kalender/kalender.dart';

import '../../models/priority.dart';

const Color kBg = Color(0xFF0C0C10);
const Color kSurface = Color(0xFF16161C);
const Color kSurfaceStrong = Color(0xFF1E1E26);
const Color kBorder = Color.fromRGBO(255, 255, 255, 0.09);
const Color kText = Color(0xFFE8E8EC);
const Color kTextMuted = Color(0xFF9A9AA5);
const Color kPrimary = Color(0xFF7C9CFF);
const Color kAccent = Color(0xFF7FD9C4);

// Status colors
const Color kStatusOnTrack = Color(0xFF8FBF7F);
const Color kStatusDueSoon = Color(0xFFE0A96D);
const Color kStatusLate = Color(0xFFE57F84);
const Color kStatusUnscheduled = Color(0xFF9A9AA5);

Color contrastTextColor(Color background) {
  return background.computeLuminance() > 0.5 ? Colors.black : Colors.white;
}

Color priorityColor(TaskPriority priority) {
  return switch (priority) {
    TaskPriority.urgent => kStatusLate,
    TaskPriority.high => kStatusDueSoon,
    TaskPriority.normal => kPrimary,
    TaskPriority.low => kTextMuted,
  };
}

ThemeData buildDarkTheme() {
  final base = ThemeData.dark(useMaterial3: true);

  return base.copyWith(
    scaffoldBackgroundColor: kBg,
    colorScheme: const ColorScheme.dark(
      primary: kPrimary,
      onPrimary: Colors.black,
      secondary: kAccent,
      onSecondary: Colors.black,
      surface: kSurface,
      onSurface: kText,
      outline: kBorder,
      outlineVariant: kBorder,
      error: kStatusLate,
      onError: Colors.black,
    ),
    dividerTheme: const DividerThemeData(
      color: kBorder,
      thickness: 1,
      space: 1,
    ),
    cardTheme: CardThemeData(
      color: kSurface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: kBorder),
      ),
      margin: EdgeInsets.zero,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: kSurface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: kSurface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: kBorder),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: kBg,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      foregroundColor: kText,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: kSurface,
      elevation: 0,
      indicatorColor: kPrimary.withValues(alpha: 0.2),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            color: kPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          );
        }
        return const TextStyle(color: kTextMuted, fontSize: 12);
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: kPrimary);
        }
        return const IconThemeData(color: kTextMuted);
      }),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: kSurface,
      elevation: 0,
      indicatorColor: kPrimary.withValues(alpha: 0.2),
      selectedIconTheme: const IconThemeData(color: kPrimary),
      unselectedIconTheme: const IconThemeData(color: kTextMuted),
      selectedLabelTextStyle: const TextStyle(
        color: kPrimary,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelTextStyle: const TextStyle(
        color: kTextMuted,
        fontSize: 12,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kPrimary,
        foregroundColor: Colors.black,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kPrimary,
        foregroundColor: Colors.black,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: kText,
        side: const BorderSide(color: kBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kSurfaceStrong,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: kBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: kBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: kPrimary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      hintStyle: const TextStyle(color: kTextMuted),
    ),
    extensions: [
      KalenderThemeData(
        timelineStyle: const TimelineStyle(
          textStyle: TextStyle(fontSize: 10, color: kTextMuted),
          textPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 36),
        ),
        hourLinesStyle: const HourLinesStyle(color: kBorder, thickness: 1),
        timeIndicatorStyle: const TimeIndicatorStyle(
          lineColor: kAccent,
          thickness: 1.5,
        ),
        dayCellStyle: DayCellStyle(
          selectedColor: kPrimary.withValues(alpha: 0.12),
        ),
        // Compact month cell styles for small screens
        monthDayHeaderStyle: const MonthDayHeaderStyle(
          numberTextStyle: TextStyle(fontSize: 12, color: kText),
          buttonSize: Size(22, 22),
          margin: EdgeInsets.symmetric(vertical: 1),
        ),
        multiDayPortalOverlayButtonStyle:
            const MultiDayPortalOverlayButtonStyle(
              textStyle: TextStyle(fontSize: 10, height: 1, color: kText),
              textPadding: EdgeInsets.symmetric(horizontal: 2, vertical: 2),
            ),
      ),
    ],
  );
}
