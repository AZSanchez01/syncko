import 'time_slot.dart';

class Event {
  String id;
  String title;
  DateTime start;
  DateTime end;
  int colorValue;
  String location;
  String notes;
  int bufferMin; // 0, 15, 30, 45, 60
  bool remind;

  Event({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    required this.colorValue,
    this.location = '',
    this.notes = '',
    this.bufferMin = 0,
    this.remind = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'startAt': dateToText(start),
      'endAt': dateToText(end),
      'colorValue': colorValue,
      'location': location,
      'notes': notes,
      'bufferMin': bufferMin,
      'remind': remind ? 1 : 0,
    };
  }

  factory Event.fromMap(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as String,
      title: json['title'] as String,
      start: dateFromText(json['startAt']) ?? DateTime.now(),
      end:
          dateFromText(json['endAt']) ??
          DateTime.now().add(const Duration(hours: 1)),
      colorValue: json['colorValue'] as int,
      location: (json['location'] as String?) ?? '',
      notes: (json['notes'] as String?) ?? '',
      bufferMin: (json['bufferMin'] as int?) ?? 0,
      remind: json['remind'] == 1,
    );
  }
}
