import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:calender_io/blocs/calendar/calendar_bloc.dart';
import 'package:calender_io/blocs/profile/profile_bloc.dart';
import 'package:calender_io/blocs/theme/theme_bloc.dart';
import 'package:calender_io/models/event.dart';
import 'package:calender_io/models/holiday.dart';
import 'package:calender_io/utils/app_theme.dart';
import 'package:calender_io/utils/notification_service.dart';
import 'package:calender_io/widgets/event_card.dart';
import 'package:calender_io/screens/add_event/add_event_screen.dart';
import 'package:calender_io/screens/search/search_screen.dart';
import 'package:calender_io/screens/profile/profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (ctx, profileState) {
        return Theme(
          data: Theme.of(context).copyWith(
            textTheme: Theme.of(context).textTheme.apply(
              fontFamily: _fontFamily(profileState.font),
            ),
          ),
          child: Scaffold(
            body: SafeArea(
              child: BlocBuilder<CalendarBloc, CalendarState>(
                builder: (ctx, state) {
                  if (state is CalendarLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is CalendarLoaded) {
                    final holidays = HolidayData.getHolidays(
                      DateTime.now().year,
                      profileState.enabledHolidayCountries.toList(),
                    );
                    return _CalendarPage(state: state, holidays: holidays);
                  }
                  return const SizedBox();
                },
              ),
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () => _openAddEvent(context),
              child: const Icon(Icons.add_rounded),
            ).animate().scale(delay: 400.ms),
            floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          ),
        );
      },
    );
  }

  String _fontFamily(AppFont f) {
    switch (f) {
      case AppFont.roboto:    return 'Roboto';
      case AppFont.serif:     return 'serif';
      case AppFont.monospace: return 'monospace';
      case AppFont.cursive:   return 'cursive';
    }
  }

  void _openAddEvent(BuildContext context) async {
    final result = await Navigator.of(context).push<Event>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<CalendarBloc>(),
          child: const AddEventScreen(),
        ),
      ),
    );
    if (result != null && context.mounted) {
      context.read<CalendarBloc>().add(AddEventToCalendar(result));
      await NotificationService().scheduleEventNotification(result);
    }
  }
}

// ── Full calendar page ─────────────────────────────────────────────────────────
class _CalendarPage extends StatelessWidget {
  final CalendarLoaded state;
  final List<Holiday> holidays;
  const _CalendarPage({required this.state, required this.holidays});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedHolidays =
        holidays.where((h) => isSameDay(h.date, state.selectedDay)).toList();

    return Column(
      children: [
        // ── Top bar ──────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              // Logo
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: AppTheme.primaryPurple,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.calendar_today_rounded,
                    color: Colors.white, size: 16),
              ),
              const SizedBox(width: 10),
              Text('Calender.io', style: theme.textTheme.titleMedium),
              const Spacer(),

              // Search
              GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SearchScreen()),
                ),
                child: _iconBtn(theme, Icons.search_rounded),
              ),
              const SizedBox(width: 8),

              // Dark/Light toggle
              BlocBuilder<ThemeBloc, ThemeState>(
                builder: (ctx, ts) => GestureDetector(
                  onTap: () => ctx.read<ThemeBloc>().add(ToggleTheme()),
                  child: _iconBtn(
                    theme,
                    ts.mode == ThemeMode.dark
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Settings / Profile
              GestureDetector(
                onTap: () => _openProfile(context),
                child: _iconBtn(theme, Icons.settings_rounded),
              ),
            ],
          ),
        ).animate().fadeIn(),

        // ── Calendar ─────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: _CalendarWidget(
            selectedDay: state.selectedDay,
            allEvents: state.allEvents,
            holidays: holidays,
          ),
        ),

        // ── Holiday banner ────────────────────────────────────────
        if (selectedHolidays.isNotEmpty)
          Container(
            margin: const EdgeInsets.fromLTRB(20, 6, 20, 0),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFB547).withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: const Color(0xFFFFB547).withOpacity(0.35)),
            ),
            child: Row(children: [
              const Text('🎉', style: TextStyle(fontSize: 15)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: selectedHolidays
                      .map((h) => Text(
                            '${HolidayData.countryFlags[h.countryCode] ?? ''} ${h.name}',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFFCC7700)),
                          ))
                      .toList(),
                ),
              ),
            ]),
          ),

        // ── Events header ─────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
          child: Row(children: [
            Text(
              DateFormat('MMMM d').format(state.selectedDay),
              style: theme.textTheme.titleMedium?.copyWith(fontSize: 13),
            ),
            const SizedBox(width: 6),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.primaryPurple,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${state.selectedDayEvents.length}',
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white),
              ),
            ),
          ]),
        ),

        // ── Events list ───────────────────────────────────────────
        Expanded(
          child: state.selectedDayEvents.isEmpty
              ? _EmptyState(onAdd: () => _openAddEventFromEmpty(context))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  itemCount: state.selectedDayEvents.length,
                  itemBuilder: (ctx, i) {
                    final event = state.selectedDayEvents[i];
                    return EventCard(
                      event: event,
                      onDelete: () => _showDeleteDialog(context, event),
                    )
                        .animate()
                        .fadeIn(delay: (i * 60).ms)
                        .slideY(begin: 0.15);
                  },
                ),
        ),
      ],
    );
  }

  Widget _iconBtn(ThemeData t, IconData icon) => Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: t.cardTheme.color,
          borderRadius: BorderRadius.circular(10),
          border:
              Border.all(color: t.colorScheme.outline.withOpacity(0.5)),
        ),
        child: Icon(icon, size: 18, color: t.colorScheme.onSurface),
      );

  void _openProfile(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: context.read<ProfileBloc>()),
          BlocProvider.value(value: context.read<ThemeBloc>()),
        ],
        child: DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (_, controller) => Container(
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(children: [
              const SizedBox(height: 12),
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .outline
                      .withOpacity(0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12),
                child: Row(children: [
                  const Icon(Icons.settings_rounded,
                      size: 18, color: AppTheme.primaryPurple),
                  const SizedBox(width: 8),
                  Text('Settings',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.close_rounded,
                        size: 20,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.4)),
                  ),
                ]),
              ),
              const Divider(height: 1),
              Expanded(
                child: SingleChildScrollView(
                  controller: controller,
                  child: const ProfileScreen(),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  void _openAddEventFromEmpty(BuildContext context) async {
    final result = await Navigator.of(context).push<Event>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<CalendarBloc>(),
          child: const AddEventScreen(),
        ),
      ),
    );
    if (result != null && context.mounted) {
      context.read<CalendarBloc>().add(AddEventToCalendar(result));
      await NotificationService().scheduleEventNotification(result);
    }
  }

  void _showDeleteDialog(BuildContext context, Event event) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Event'),
        content: Text('Delete "${event.title}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              context
                  .read<CalendarBloc>()
                  .add(DeleteEventFromCalendar(event.id));
              NotificationService().cancelEventNotification(event.id);
              Navigator.pop(ctx);
            },
            child: const Text('Delete',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

// ── Calendar widget ────────────────────────────────────────────────────────────
class _CalendarWidget extends StatelessWidget {
  final DateTime selectedDay;
  final List<Event> allEvents;
  final List<Holiday> holidays;
  const _CalendarWidget(
      {required this.selectedDay,
      required this.allEvents,
      required this.holidays});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TableCalendar(
      firstDay: DateTime(2020),
      lastDay: DateTime(2030),
      focusedDay: selectedDay,
      selectedDayPredicate: (day) => isSameDay(day, selectedDay),
      onDaySelected: (selected, _) =>
          context.read<CalendarBloc>().add(SelectDay(selected)),
      eventLoader: (day) =>
          allEvents.where((e) => isSameDay(e.date, day)).toList(),
      calendarBuilders: CalendarBuilders(
        defaultBuilder: (ctx, day, _) {
          final isHoliday = holidays.any((h) => isSameDay(h.date, day));
          if (!isHoliday) return null;
          return Container(
            margin: const EdgeInsets.all(4),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFFFB547).withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Text('${day.day}',
                style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFFCC7700),
                    fontWeight: FontWeight.w600)),
          );
        },
      ),
      calendarFormat: CalendarFormat.month,
      headerStyle: HeaderStyle(
        formatButtonVisible: false,
        titleCentered: true,
        titleTextStyle: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface),
        leftChevronIcon: Icon(Icons.chevron_left,
            color: theme.colorScheme.onSurface, size: 20),
        rightChevronIcon: Icon(Icons.chevron_right,
            color: theme.colorScheme.onSurface, size: 20),
      ),
      daysOfWeekStyle: DaysOfWeekStyle(
        weekdayStyle: TextStyle(
            fontSize: 11,
            color: theme.colorScheme.onSurface.withOpacity(0.5)),
        weekendStyle: TextStyle(
            fontSize: 11,
            color: theme.colorScheme.onSurface.withOpacity(0.5)),
      ),
      calendarStyle: CalendarStyle(
        outsideDaysVisible: true,
        defaultTextStyle:
            TextStyle(fontSize: 13, color: theme.colorScheme.onSurface),
        weekendTextStyle:
            TextStyle(fontSize: 13, color: theme.colorScheme.onSurface),
        outsideTextStyle: TextStyle(
            fontSize: 13,
            color: theme.colorScheme.onSurface.withOpacity(0.3)),
        todayDecoration: BoxDecoration(
            color: AppTheme.primaryPurple.withOpacity(0.2),
            shape: BoxShape.circle),
        todayTextStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTheme.primaryPurple),
        selectedDecoration: const BoxDecoration(
            color: AppTheme.primaryPurple, shape: BoxShape.circle),
        selectedTextStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.white),
        markerDecoration: const BoxDecoration(
            color: AppTheme.primaryPurple, shape: BoxShape.circle),
        markersMaxCount: 3,
        markerSize: 4,
        markerMargin: const EdgeInsets.symmetric(horizontal: 0.5),
      ),
      rowHeight: 42,
    );
  }
}

// ── Empty state ────────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.event_available_rounded,
            size: 48,
            color: theme.colorScheme.onSurface.withOpacity(0.2)),
        const SizedBox(height: 12),
        Text('No events today',
            style: TextStyle(
                fontSize: 14,
                color: theme.colorScheme.onSurface.withOpacity(0.4))),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add, size: 16),
          label: const Text('Add event'),
        ),
      ]),
    );
  }
}
