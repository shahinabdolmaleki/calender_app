import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:calender_io/models/event.dart';

class EventRepository {
  static const _eventsKey = 'calender_events';

  Future<List<Event>> getEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_eventsKey);
    if (raw == null) return [];
    final List<dynamic> decoded = jsonDecode(raw);
    return decoded.map((e) => Event.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveEvents(List<Event> events) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(events.map((e) => e.toJson()).toList());
    await prefs.setString(_eventsKey, encoded);
  }

  Future<void> addEvent(Event event) async {
    final events = await getEvents();
    events.add(event);
    await saveEvents(events);
  }

  Future<void> updateEvent(Event event) async {
    final events = await getEvents();
    final idx = events.indexWhere((e) => e.id == event.id);
    if (idx != -1) events[idx] = event;
    await saveEvents(events);
  }

  Future<void> deleteEvent(String id) async {
    final events = await getEvents();
    events.removeWhere((e) => e.id == id);
    await saveEvents(events);
  }

  List<Event> getEventsForDay(List<Event> events, DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return events.where((e) {
      final eventDay = DateTime(e.date.year, e.date.month, e.date.day);
      if (eventDay == d) return true;
      // Handle recurring events
      if (e.recurrence == RecurrenceType.none) return false;
      if (d.isBefore(eventDay)) return false;
      if (e.recurrenceEndDate != null && d.isAfter(e.recurrenceEndDate!)) return false;
      switch (e.recurrence) {
        case RecurrenceType.daily:
          return true;
        case RecurrenceType.weekly:
          return d.weekday == eventDay.weekday;
        case RecurrenceType.monthly:
          return d.day == eventDay.day;
        case RecurrenceType.none:
          return false;
      }
    }).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  List<Event> searchEvents(List<Event> events, String query) {
    final q = query.toLowerCase();
    return events.where((e) {
      return e.title.toLowerCase().contains(q) ||
          (e.note?.toLowerCase().contains(q) ?? false) ||
          e.categoryLabel.toLowerCase().contains(q);
    }).toList();
  }
}
