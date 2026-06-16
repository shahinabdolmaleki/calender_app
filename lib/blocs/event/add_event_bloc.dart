import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calender_io/models/event.dart';

// Events
abstract class AddEventEvent extends Equatable {
  @override List<Object?> get props => [];
}

class UpdateEventField extends AddEventEvent {
  final String? title;
  final String? note;
  final DateTime? date;
  final DateTime? startTime;
  final DateTime? endTime;
  final EventCategory? category;
  final bool? remindMe;
  final RecurrenceType? recurrence;
  final DateTime? recurrenceEndDate;

  UpdateEventField({
    this.title, this.note, this.date, this.startTime, this.endTime,
    this.category, this.remindMe, this.recurrence, this.recurrenceEndDate,
  });

  @override List<Object?> get props => [title, note, date, startTime, endTime, category, remindMe, recurrence, recurrenceEndDate];
}

class ResetEventForm extends AddEventEvent {}

// States
class AddEventState extends Equatable {
  final String title;
  final String note;
  final DateTime date;
  final DateTime startTime;
  final DateTime endTime;
  final EventCategory category;
  final bool remindMe;
  final RecurrenceType recurrence;
  final DateTime? recurrenceEndDate;
  final bool isValid;

  AddEventState({
    this.title = '',
    this.note = '',
    DateTime? date,
    DateTime? startTime,
    DateTime? endTime,
    this.category = EventCategory.brainstorm,
    this.remindMe = false,
    this.recurrence = RecurrenceType.none,
    this.recurrenceEndDate,
  })  : date = date ?? DateTime.now(),
        startTime = startTime ?? DateTime.now(),
        endTime = endTime ?? DateTime.now().add(const Duration(hours: 1)),
        isValid = title.isNotEmpty;

  AddEventState copyWith({
    String? title, String? note, DateTime? date, DateTime? startTime, DateTime? endTime,
    EventCategory? category, bool? remindMe, RecurrenceType? recurrence, DateTime? recurrenceEndDate,
  }) {
    return AddEventState(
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

  @override
  List<Object?> get props => [title, note, date, startTime, endTime, category, remindMe, recurrence, recurrenceEndDate, isValid];
}

// BLoC
class AddEventBloc extends Bloc<AddEventEvent, AddEventState> {
  AddEventBloc() : super(AddEventState()) {
    on<UpdateEventField>(_onUpdate);
    on<ResetEventForm>(_onReset);
  }

  void _onUpdate(UpdateEventField event, Emitter<AddEventState> emit) {
    emit(state.copyWith(
      title: event.title,
      note: event.note,
      date: event.date,
      startTime: event.startTime,
      endTime: event.endTime,
      category: event.category,
      remindMe: event.remindMe,
      recurrence: event.recurrence,
      recurrenceEndDate: event.recurrenceEndDate,
    ));
  }

  void _onReset(ResetEventForm event, Emitter<AddEventState> emit) {
    emit(AddEventState());
  }
}
