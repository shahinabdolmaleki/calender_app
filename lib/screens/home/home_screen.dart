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
import 'package:calender_io/screens/alarms/alarms_screen.dart';
import 'package:calender_io/screens/profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTab = 0;
  final _titles = ['Calendar', 'Search', '', 'Alarms', 'Profile'];
  // Map tab index → display title
  String get _currentTitle {
    switch (_currentTab) {
      case 0: return 'Calender.io';
      case 2: return 'Alarms';
      case 3: return 'Profile';
      default: return 'Calender.io';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (ctx, profileState) {
        final fontFamily = _fontFamily(profileState.font);

        return Theme(
          data: theme.copyWith(
            textTheme: theme.textTheme.apply(fontFamily: fontFamily),
          ),
          child: Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  // Top AppBar
                  _AppBar(
                    title: _currentTab == 0 ? null : _currentTitle,
                    onSearch: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SearchScreen())),
                  ),
                  // Body
                  Expanded(child: _buildTab(context, profileState)),
                ],
              ),
            ),
            floatingActionButton: _currentTab == 0
                ? FloatingActionButton(
                    onPressed: () => _openAddEvent(context),
                    child: const Icon(Icons.add_rounded),
                  ).animate().scale(delay: 400.ms)
                : null,
            floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
            bottomNavigationBar: _BottomBar(
              currentTab: _currentTab,
              onTap: (i) {
                if (i == 1) {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SearchScreen()));
                } else {
                  setState(() => _currentTab = i);
                }
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildTab(BuildContext context, ProfileState profileState) {
    switch (_currentTab) {
      case 0:
        return BlocBuilder<CalendarBloc, CalendarState>(
          builder: (ctx, state) {
            if (state is CalendarLoading) return const Center(child: CircularProgressIndicator());
            if (state is CalendarLoaded) {
              final holidays = HolidayData.getHolidays(
                DateTime.now().year, profileState.enabledHolidayCountries.toList());
              return _CalendarTab(state: state, holidays: holidays);
            }
            return const SizedBox();
          },
        );
      case 2: // Alarms (index after FAB space)
        return const AlarmsScreen();
      case 3:
        return BlocProvider.value(
          value: context.read<ProfileBloc>(),
          child: const ProfileScreen(),
        );
      default:
        return const SizedBox();
    }
  }

  String _fontFamily(AppFont f) {
    switch (f) {
      case AppFont.roboto: return 'Roboto';
      case AppFont.serif: return 'serif';
      case AppFont.monospace: return 'monospace';
      case AppFont.cursive: return 'cursive';
    }
  }

  void _openAddEvent(BuildContext context) async {
    final result = await Navigator.of(context).push<Event>(
      MaterialPageRoute(builder: (_) => BlocProvider.value(
        value: context.read<CalendarBloc>(),
        child: const AddEventScreen(),
      )),
    );
    if (result != null && context.mounted) {
      context.read<CalendarBloc>().add(AddEventToCalendar(result));
      await NotificationService().scheduleEventNotification(result);
    }
  }
}

// ───── App Bar ─────
class _AppBar extends StatelessWidget {
  final String? title;
  final VoidCallback onSearch;
  const _AppBar({this.title, required this.onSearch});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(color: AppTheme.primaryPurple, borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.calendar_today_rounded, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 10),
          Text(title ?? 'Calender.io', style: theme.textTheme.titleMedium),
          const Spacer(),
          BlocBuilder<ThemeBloc, ThemeState>(
            builder: (ctx, ts) => GestureDetector(
              onTap: () => ctx.read<ThemeBloc>().add(ToggleTheme()),
              child: _iconBtn(theme, ts.mode == ThemeMode.dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(onTap: onSearch, child: _iconBtn(theme, Icons.search_rounded)),
        ],
      ),
    );
  }

  Widget _iconBtn(ThemeData t, IconData icon) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: t.cardTheme.color,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: t.colorScheme.outline.withOpacity(0.5)),
    ),
    child: Icon(icon, size: 18, color: t.colorScheme.onSurface),
  );
}

// ───── Calendar Tab ─────
class _CalendarTab extends StatelessWidget {
  final CalendarLoaded state;
  final List<Holiday> holidays;
  const _CalendarTab({required this.state, required this.holidays});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Find holidays for selected day
    final selectedHolidays = holidays.where((h) => isSameDay(h.date, state.selectedDay)).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: _CalendarWidget(selectedDay: state.selectedDay, allEvents: state.allEvents, holidays: holidays),
        ),

        // Holiday banner for selected day
        if (selectedHolidays.isNotEmpty)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [const Color(0xFFFFB547).withOpacity(0.15), const Color(0xFFFF7847).withOpacity(0.1)],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFFB547).withOpacity(0.3)),
            ),
            child: Row(children: [
              const Text('🎉', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: selectedHolidays.map((h) => Text(
                  '${HolidayData.countryFlags[h.countryCode] ?? ''} ${h.name}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFFCC7700)),
                )).toList(),
              )),
            ]),
          ),

        // Events header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Row(children: [
            Text(DateFormat('MMMM d').format(state.selectedDay), style: theme.textTheme.titleMedium?.copyWith(fontSize: 13)),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: AppTheme.primaryPurple, borderRadius: BorderRadius.circular(8)),
              child: Text('${state.selectedDayEvents.length}',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ]),
        ),

        // Events list
        Expanded(
          child: state.selectedDayEvents.isEmpty
              ? _EmptyEvents(onAdd: () => _openAddEvent(context))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: state.selectedDayEvents.length,
                  itemBuilder: (ctx, i) {
                    final event = state.selectedDayEvents[i];
                    return EventCard(
                      event: event,
                      onDelete: () => _showDeleteDialog(context, event),
                    ).animate().fadeIn(delay: (i * 60).ms).slideY(begin: 0.15);
                  },
                ),
        ),
      ],
    );
  }

  void _openAddEvent(BuildContext context) async {
    final result = await Navigator.of(context).push<Event>(
      MaterialPageRoute(builder: (_) => BlocProvider.value(
        value: context.read<CalendarBloc>(),
        child: const AddEventScreen(),
      )),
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
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              context.read<CalendarBloc>().add(DeleteEventFromCalendar(event.id));
              NotificationService().cancelEventNotification(event.id);
              Navigator.pop(ctx);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _CalendarWidget extends StatelessWidget {
  final DateTime selectedDay;
  final List<Event> allEvents;
  final List<Holiday> holidays;
  const _CalendarWidget({required this.selectedDay, required this.allEvents, required this.holidays});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TableCalendar(
      firstDay: DateTime(2020),
      lastDay: DateTime(2030),
      focusedDay: selectedDay,
      selectedDayPredicate: (day) => isSameDay(day, selectedDay),
      onDaySelected: (selected, _) => context.read<CalendarBloc>().add(SelectDay(selected)),
      eventLoader: (day) => allEvents.where((e) => isSameDay(e.date, day)).toList(),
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
            child: Text('${day.day}', style: const TextStyle(fontSize: 13, color: Color(0xFFCC7700), fontWeight: FontWeight.w600)),
          );
        },
      ),
      calendarFormat: CalendarFormat.month,
      headerStyle: HeaderStyle(
        formatButtonVisible: false,
        titleCentered: true,
        titleTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: theme.colorScheme.onSurface),
        leftChevronIcon: Icon(Icons.chevron_left, color: theme.colorScheme.onSurface, size: 20),
        rightChevronIcon: Icon(Icons.chevron_right, color: theme.colorScheme.onSurface, size: 20),
      ),
      daysOfWeekStyle: DaysOfWeekStyle(
        weekdayStyle: TextStyle(fontSize: 11, color: theme.colorScheme.onSurface.withOpacity(0.5)),
        weekendStyle: TextStyle(fontSize: 11, color: theme.colorScheme.onSurface.withOpacity(0.5)),
      ),
      calendarStyle: CalendarStyle(
        outsideDaysVisible: true,
        defaultTextStyle: TextStyle(fontSize: 13, color: theme.colorScheme.onSurface),
        weekendTextStyle: TextStyle(fontSize: 13, color: theme.colorScheme.onSurface),
        outsideTextStyle: TextStyle(fontSize: 13, color: theme.colorScheme.onSurface.withOpacity(0.3)),
        todayDecoration: BoxDecoration(color: AppTheme.primaryPurple.withOpacity(0.2), shape: BoxShape.circle),
        todayTextStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.primaryPurple),
        selectedDecoration: const BoxDecoration(color: AppTheme.primaryPurple, shape: BoxShape.circle),
        selectedTextStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white),
        markerDecoration: const BoxDecoration(color: AppTheme.primaryPurple, shape: BoxShape.circle),
        markersMaxCount: 3,
        markerSize: 4,
        markerMargin: const EdgeInsets.symmetric(horizontal: 0.5),
      ),
      rowHeight: 42,
    );
  }
}

class _EmptyEvents extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyEvents({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.event_available_rounded, size: 48, color: theme.colorScheme.onSurface.withOpacity(0.2)),
      const SizedBox(height: 12),
      Text('No events today', style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurface.withOpacity(0.4))),
      const SizedBox(height: 8),
      TextButton.icon(onPressed: onAdd, icon: const Icon(Icons.add, size: 16), label: const Text('Add event')),
    ]));
  }
}

// ───── Bottom Nav ─────
class _BottomBar extends StatelessWidget {
  final int currentTab;
  final ValueChanged<int> onTap;
  const _BottomBar({required this.currentTab, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        border: Border(top: BorderSide(color: theme.colorScheme.outline.withOpacity(0.3))),
      ),
      child: Row(children: [
        _BarItem(icon: Icons.calendar_month_rounded, label: 'Calendar', selected: currentTab == 0, onTap: () => onTap(0)),
        _BarItem(icon: Icons.search_rounded, label: 'Search', selected: currentTab == 1, onTap: () => onTap(1)),
        const Expanded(child: SizedBox()), // FAB space
        _BarItem(icon: Icons.notifications_none_rounded, label: 'Alarms', selected: currentTab == 2, onTap: () => onTap(2)),
        _BarItem(icon: Icons.person_outline_rounded, label: 'Profile', selected: currentTab == 3, onTap: () => onTap(3)),
      ]),
    );
  }
}

class _BarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _BarItem({required this.icon, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppTheme.primaryPurple : Theme.of(context).colorScheme.onSurface.withOpacity(0.4);
    return Expanded(child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: selected ? FontWeight.w600 : FontWeight.w400)),
      ]),
    ));
  }
}
