import '../models/event.dart';
import '../models/time_slot.dart';

class EventController {
  final List<Event> items = [];

  Event? findById(String id) {
    for (Event e in items) {
      if (e.id == id) return e;
    }
    return null;
  }

  void add(Event event) {
    int index = items.indexWhere((e) => e.id == event.id);
    if (index >= 0) {
      items[index] = event;
    } else {
      items.add(event);
    }
  }

  Event? remove(String id) {
    int index = items.indexWhere((e) => e.id == id);
    if (index >= 0) {
      return items.removeAt(index);
    }
    return null;
  }

  /// Moves an event. Returns the moved event, or null when [id] is unknown.
  Event? move(String id, DateTime start, DateTime end) {
    final Event? e = findById(id);
    if (e == null) return null;
    e.start = start;
    e.end = end;
    return e;
  }

  List<Event> eventsOn(DateTime day) {
    String target = dayKey(day);
    List<Event> list = [];
    for (Event e in items) {
      if (dayKey(e.start) == target) {
        list.add(e);
      }
    }
    list.sort((a, b) => a.start.compareTo(b.start));
    return list;
  }
}
