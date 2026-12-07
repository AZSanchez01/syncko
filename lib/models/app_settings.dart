import 'dart:convert';

enum WorkloadMode { balanced, frontLoad }

class DayHours {
  bool enabled;
  int startMin;
  int endMin;

  DayHours({
    required this.enabled,
    required this.startMin,
    required this.endMin,
  });

  List<dynamic> toJsonList() => [enabled ? 1 : 0, startMin, endMin];

  factory DayHours.fromJsonList(List<dynamic> list) {
    return DayHours(
      enabled: list[0] == 1,
      startMin: list[1] as int,
      endMin: list[2] as int,
    );
  }

  DayHours copyWith({bool? enabled, int? startMin, int? endMin}) {
    return DayHours(
      enabled: enabled ?? this.enabled,
      startMin: startMin ?? this.startMin,
      endMin: endMin ?? this.endMin,
    );
  }
}

const Set<int> _viewDayOptions = {1, 3, 5, 7};

int _readViewDays(Map<String, String> map, String key, int fallback) {
  final parsed = int.tryParse(map[key] ?? '');
  return parsed != null && _viewDayOptions.contains(parsed) ? parsed : fallback;
}

class AppSettings {
  WorkloadMode workload;
  bool autoRebalance;
  int bufferDays;
  int cutoffWeeks;
  int classGapMin;
  List<DayHours> weekHours;
  int weekViewDays;
  int coursesViewDays;
  bool sampleLoaded;
  bool askedNotifications;

  AppSettings({
    this.workload = WorkloadMode.balanced,
    this.autoRebalance = true,
    this.bufferDays = 1,
    this.cutoffWeeks = 4,
    this.classGapMin = 15,
    List<DayHours>? weekHours,
    this.weekViewDays = 7,
    this.coursesViewDays = 5,
    this.sampleLoaded = false,
    this.askedNotifications = false,
  }) : weekHours =
           weekHours ??
           List.generate(
             7,
             (_) => DayHours(
               enabled: true,
               startMin: 480,
               endMin: 1320,
             ), // 08:00 to 22:00
           );

  DayHours hoursFor(int weekday) => weekHours[weekday - 1];

  Map<String, String> toMap() {
    List<List<dynamic>> hoursList = weekHours
        .map((h) => h.toJsonList())
        .toList();
    return {
      'workload': workload.name,
      'autoRebalance': autoRebalance ? '1' : '0',
      'bufferDays': bufferDays.toString(),
      'cutoffWeeks': cutoffWeeks.toString(),
      'classGapMin': classGapMin.toString(),
      'weekHours': jsonEncode(hoursList),
      'weekViewDays': weekViewDays.toString(),
      'coursesViewDays': coursesViewDays.toString(),
      'sampleLoaded': sampleLoaded ? '1' : '0',
      'askedNotifications': askedNotifications ? '1' : '0',
    };
  }

  factory AppSettings.fromMap(Map<String, String> map) {
    List<DayHours> hours = List.generate(
      7,
      (_) => DayHours(enabled: true, startMin: 480, endMin: 1320),
    );

    if (map.containsKey('weekHours')) {
      try {
        List<dynamic> decoded = jsonDecode(map['weekHours']!) as List<dynamic>;
        hours = decoded
            .map((item) => DayHours.fromJsonList(item as List<dynamic>))
            .toList();
      } catch (_) {}
    }

    return AppSettings(
      workload: map['workload'] == 'frontLoad'
          ? WorkloadMode.frontLoad
          : WorkloadMode.balanced,
      autoRebalance: map['autoRebalance'] != '0',
      bufferDays: int.tryParse(map['bufferDays'] ?? '1') ?? 1,
      cutoffWeeks: int.tryParse(map['cutoffWeeks'] ?? '4') ?? 4,
      classGapMin: int.tryParse(map['classGapMin'] ?? '15') ?? 15,
      weekHours: hours,
      weekViewDays: _readViewDays(map, 'weekViewDays', 7),
      coursesViewDays: _readViewDays(map, 'coursesViewDays', 5),
      sampleLoaded: map['sampleLoaded'] == '1',
      askedNotifications: map['askedNotifications'] == '1',
    );
  }
}
