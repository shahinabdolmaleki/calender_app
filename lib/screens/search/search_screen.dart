import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calender_io/blocs/calendar/calendar_bloc.dart';
import 'package:calender_io/blocs/search/search_bloc.dart';
import 'package:calender_io/models/event.dart';
import 'package:calender_io/repositories/event_repository.dart';
import 'package:calender_io/utils/app_theme.dart';
import 'package:calender_io/widgets/event_card.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SearchBloc(EventRepository()),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();
  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final _controller = TextEditingController();

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Events'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => Navigator.pop(context)),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: BlocBuilder<CalendarBloc, CalendarState>(
            builder: (ctx, calState) => TextField(
              controller: _controller,
              autofocus: true,
              onChanged: (q) {
                if (calState is CalendarLoaded) {
                  context.read<SearchBloc>().add(SearchQuery(q, calState.allEvents));
                }
              },
              decoration: InputDecoration(
                hintText: 'Search events, categories...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear_rounded, size: 18), onPressed: () {
                        _controller.clear();
                        context.read<SearchBloc>().add(ClearSearch());
                      })
                    : null,
              ),
            ),
          ),
        ),
        Expanded(
          child: BlocBuilder<SearchBloc, SearchState>(
            builder: (ctx, state) {
              if (state is SearchInitial) return _SearchSuggestions();
              if (state is SearchResults) {
                if (state.results.isEmpty) return _NoResults(query: state.query);
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  itemCount: state.results.length,
                  itemBuilder: (_, i) => EventCard(event: state.results[i]),
                );
              }
              return const SizedBox();
            },
          ),
        ),
      ]),
    );
  }
}

class _SearchSuggestions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Categories', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: theme.colorScheme.onSurface.withOpacity(0.6))),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: EventCategory.values.map((cat) {
              final color = AppTheme.categoryColor(cat);
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.3))),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                  Text(_catLabel(cat), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: color)),
                ]),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _catLabel(EventCategory c) {
    switch (c) {
      case EventCategory.brainstorm: return 'Brainstorm';
      case EventCategory.design:     return 'Design';
      case EventCategory.workout:    return 'Workout';
      case EventCategory.personal:   return 'Personal';
      case EventCategory.work:       return 'Work';
      case EventCategory.other:      return 'Other';
    }
  }
}

class _NoResults extends StatelessWidget {
  final String query;
  const _NoResults({required this.query});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.search_off_rounded, size: 48, color: theme.colorScheme.onSurface.withOpacity(0.2)),
      const SizedBox(height: 12),
      Text('No results for "$query"', style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurface.withOpacity(0.5))),
    ]));
  }
}
