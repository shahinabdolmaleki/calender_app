import 'package:equatable/equatable.dart';

enum EventCategory { brainstorm, design, workout, personal, work, other }

enum RecurrenceType { none, daily, weekly, monthly }

class Event extends Equatable {
  final String id;
  final String title;
  final String? note;
  final DateTime date;
  final DateTime startTime;
  final DateTime endTime;
  final EventCategory category;
  final bool remindMe;
  final RecurrenceType recurrence;
  final DateTime? recurrenceEndDate;

  const Event({
    required this.id,
    required this.title,
    this.note,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.category,
    this.remindMe = false,
    this.recurrence = RecurrenceType.none,
    this.recurrenceEndDate,
  });

  Event copyWith({
    String? id,
    String? title,
    String? note,
    DateTime? date,
    DateTime? startTime,
    DateTime? endTime,
    EventCategory? category,
    bool? remindMe,
    RecurrenceType? recurrence,
    DateTime? recurrenceEndDate,
  }) {
    return Event(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      category: category ?? this.category,
      remindMe: remindMe ?? this.remindMe,
      recurrence: recurrence ?? this.recurrence,
      recurrenceEndDate: recurrenceEndDate ?? this.recurrenceEndDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'note': note,
      'date': date.toIso8601String(),
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'category': category.index,
      'remindMe': remindMe,
      'recurrence': recurrence.index,
      'recurrenceEndDate': recurrenceEndDate?.toIso8601String(),
    };
  }

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'],
      title: json['title'],
      note: json['note'],
      date: DateTime.parse(json['date']),
      startTime: DateTime.parse(json['startTime']),
      endTime: DateTime.parse(json['endTime']),
      category: EventCategory.values[json['category']],
      remindMe: json['remindMe'] ?? false,
      recurrence: RecurrenceType.values[json['recurrence'] ?? 0],
      recurrenceEndDate: json['recurrenceEndDate'] != null
          ? DateTime.parse(json['recurrenceEndDate'])
          : null,
    );
  }

  String get categoryLabel {
    switch (category) {
      case EventCategory.brainstorm:
        return 'Brainstorm';
      case EventCategory.design:
        return 'Design';
      case EventCategory.workout:
        return 'Workout';
      case EventCategory.personal:
        return 'Personal';
      case EventCategory.work:
        return 'Work';
      case EventCategory.other:
        return 'Other';
    }
  }

  @override
  List<Object?> get props => [
        id,
        title,
        note,
        date,
        startTime,
        endTime,
        category,
        remindMe,
        recurrence,
        recurrenceEndDate,
      ];
}
