import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calender_io/models/event.dart';
import 'package:calender_io/repositories/event_repository.dart';

// Events
abstract class CalendarEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadCalendar extends CalendarEvent {}
class SelectDay extends CalendarEvent {
  final DateTime day;
  SelectDay(this.day);
  @override List<Object?> get props => [day];
}
class AddEventToCalendar extends CalendarEvent {
  final Event event;
  AddEventToCalendar(this.event);
  @override List<Object?> get props => [event];
}
class UpdateEventInCalendar extends CalendarEvent {
  final Event event;
  UpdateEventInCalendar(this.event);
  @override List<Object?> get props => [event];
}
class DeleteEventFromCalendar extends CalendarEvent {
  final String eventId;
  DeleteEventFromCalendar(this.eventId);
  @override List<Object?> get props => [eventId];
}

// States
abstract class CalendarState extends Equatable {
  @override List<Object?> get props => [];
}

class CalendarLoading extends CalendarState {}

class CalendarLoaded extends CalendarState {
  final List<Event> allEvents;
  final DateTime selectedDay;
  final List<Event> selectedDayEvents;

  CalendarLoaded({
    required this.allEvents,
    required this.selectedDay,
    required this.selectedDayEvents,
  });

  @override List<Object?> get props => [allEvents, selectedDay, selectedDayEvents];
}

class CalendarError extends CalendarState {
  final String message;
  CalendarError(this.message);
  @override List<Object?> get props => [message];
}

// BLoC
class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {
  final EventRepository _repo;
  List<Event> _allEvents = [];
  DateTime _selectedDay = DateTime.now();

  CalendarBloc(this._repo) : super(CalendarLoading()) {
    on<LoadCalendar>(_onLoad);
    on<SelectDay>(_onSelectDay);
    on<AddEventToCalendar>(_onAdd);
    on<UpdateEventInCalendar>(_onUpdate);
    on<DeleteEventFromCalendar>(_onDelete);
  }

  Future<void> _onLoad(LoadCalendar event, Emitter<CalendarState> emit) async {
    try {
      _allEvents = await _repo.getEvents();
      _emit(emit);
    } catch (e) {
      emit(CalendarError(e.toString()));
    }
  }

  void _onSelectDay(SelectDay event, Emitter<CalendarState> emit) {
    _selectedDay = event.day;
    _emit(emit);
  }

  Future<void> _onAdd(AddEventToCalendar event, Emitter<CalendarState> emit) async {
    await _repo.addEvent(event.event);
    _allEvents = await _repo.getEvents();
    _emit(emit);
  }

  Future<void> _onUpdate(UpdateEventInCalendar event, Emitter<CalendarState> emit) async {
    await _repo.updateEvent(event.event);
    _allEvents = await _repo.getEvents();
    _emit(emit);
  }

  Future<void> _onDelete(DeleteEventFromCalendar event, Emitter<CalendarState> emit) async {
    await _repo.deleteEvent(event.eventId);
    _allEvents = await _repo.getEvents();
    _emit(emit);
  }

  void _emit(Emitter<CalendarState> emit) {
    emit(CalendarLoaded(
      allEvents: _allEvents,
      selectedDay: _selectedDay,
      selectedDayEvents: _repo.getEventsForDay(_allEvents, _selectedDay),
    ));
  }
}
