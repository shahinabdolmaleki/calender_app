import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calender_io/models/event.dart';
import 'package:calender_io/repositories/event_repository.dart';

// Events
abstract class SearchEvent extends Equatable {
  @override List<Object?> get props => [];
}

class SearchQuery extends SearchEvent {
  final String query;
  final List<Event> allEvents;
  SearchQuery(this.query, this.allEvents);
  @override List<Object?> get props => [query];
}

class ClearSearch extends SearchEvent {}

// States
abstract class SearchState extends Equatable {
  @override List<Object?> get props => [];
}

class SearchInitial extends SearchState {}

class SearchResults extends SearchState {
  final List<Event> results;
  final String query;
  SearchResults(this.results, this.query);
  @override List<Object?> get props => [results, query];
}

// BLoC
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final EventRepository _repo;

  SearchBloc(this._repo) : super(SearchInitial()) {
    on<SearchQuery>(_onSearch);
    on<ClearSearch>(_onClear);
  }

  void _onSearch(SearchQuery event, Emitter<SearchState> emit) {
    if (event.query.isEmpty) {
      emit(SearchInitial());
      return;
    }
    final results = _repo.searchEvents(event.allEvents, event.query);
    emit(SearchResults(results, event.query));
  }

  void _onClear(ClearSearch event, Emitter<SearchState> emit) {
    emit(SearchInitial());
  }
}
