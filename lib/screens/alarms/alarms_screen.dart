import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:calender_io/blocs/calendar/calendar_bloc.dart';
import 'package:calender_io/models/event.dart';
import 'package:calender_io/utils/app_theme.dart';
import 'package:calender_io/utils/notification_service.dart';

class AlarmsScreen extends StatelessWidget {
  const AlarmsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<CalendarBloc, CalendarState>(
      builder: (ctx, state) {
        if (state is! CalendarLoaded) {
          return const Center(child: CircularProgressIndicator());
        }

        final alarmedEvents = state.allEvents
            .where((e) => e.remindMe)
            .toList()
          ..sort((a, b) => a.startTime.compareTo(b.startTime));

        final upcoming = alarmedEvents
            .where((e) => e.startTime.isAfter(DateTime.now()))
            .toList();
        final past = alarmedEvents
            .where((e) => !e.startTime.isAfter(DateTime.now()))
            .toList();

        return CustomScrollView(
          slivers: [
            // Test notification button
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: _TestNotificationBanner(),
              ),
            ),

            // Stats row
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Row(children: [
                  _StatChip(
                    icon: Icons.notifications_active_rounded,
                    label: '${upcoming.length} upcoming',
                    color: AppTheme.primaryPurple,
                  ),
                  const SizedBox(width: 8),
                  _StatChip(
                    icon: Icons.history_rounded,
                    label: '${past.length} past',
                    color: theme.colorScheme.onSurface.withOpacity(0.35),
                  ),
                ]),
              ),
            ),

            if (upcoming.isNotEmpty) ...[
              _SectionHeader(
                title: 'UPCOMING',
                icon: Icons.schedule_rounded,
                color: AppTheme.primaryPurple,
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => _AlarmCard(
                    event: upcoming[i],
                    isPast: false,
                    onCancel: () => _cancelAlarm(ctx, upcoming[i]),
                  ),
                  childCount: upcoming.length,
                ),
              ),
            ],

            if (past.isNotEmpty) ...[
              _SectionHeader(
                title: 'PAST',
                icon: Icons.history_rounded,
                color: theme.colorScheme.onSurface.withOpacity(0.4),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => _AlarmCard(
                    event: past[i],
                    isPast: true,
                    onCancel: () => _cancelAlarm(ctx, past[i]),
                  ),
                  childCount: past.length,
                ),
              ),
            ],

            if (alarmedEvents.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.notifications_off_outlined,
                          size: 56,
                          color: theme.colorScheme.onSurface.withOpacity(0.15)),
                      const SizedBox(height: 16),
                      Text('No alarms set',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color:
                                  theme.colorScheme.onSurface.withOpacity(0.3))),
                      const SizedBox(height: 6),
                      Text('Enable "Remind me" when creating an event',
                          style: TextStyle(
                              fontSize: 13,
                              color:
                                  theme.colorScheme.onSurface.withOpacity(0.25))),
                    ],
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        );
      },
    );
  }

  void _cancelAlarm(BuildContext context, Event event) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Alarm'),
        content: Text('Remove alarm for "${event.title}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancel Alarm',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      final updated = event.copyWith(remindMe: false);
      context.read<CalendarBloc>().add(UpdateEventInCalendar(updated));
      await NotificationService().cancelEventNotification(event.id);
    }
  }
}

// ── Test banner ──────────────────────────────────────────────
class _TestNotificationBanner extends StatefulWidget {
  @override
  State<_TestNotificationBanner> createState() =>
      _TestNotificationBannerState();
}

class _TestNotificationBannerState extends State<_TestNotificationBanner> {
  bool _sent = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.primaryPurple.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryPurple.withOpacity(0.2)),
      ),
      child: Row(children: [
        Icon(Icons.notifications_none_rounded,
            size: 18, color: AppTheme.primaryPurple),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            _sent
                ? 'Notification sent! Check your status bar.'
                : 'Tap to send a test notification',
            style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurface.withOpacity(0.7)),
          ),
        ),
        GestureDetector(
          onTap: _sent
              ? null
              : () async {
                  await NotificationService().showTestNotification();
                  if (mounted) setState(() => _sent = true);
                  await Future.delayed(const Duration(seconds: 4));
                  if (mounted) setState(() => _sent = false);
                },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _sent ? Colors.green : AppTheme.primaryPurple,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _sent ? 'Sent ✓' : 'Test',
              style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ]),
    );
  }
}

// ── Helpers ──────────────────────────────────────────────────
class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _StatChip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 5),
        Text(label,
            style: TextStyle(
                fontSize: 11, color: color, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  const _SectionHeader(
      {required this.title, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
        child: Row(children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 6),
          Text(title,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: color,
                  letterSpacing: 0.8)),
        ]),
      ),
    );
  }
}

class _AlarmCard extends StatelessWidget {
  final Event event;
  final bool isPast;
  final VoidCallback onCancel;

  const _AlarmCard(
      {required this.event, required this.isPast, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = AppTheme.categoryColor(event.category);
    final dateFmt = DateFormat('EEE, MMM d');
    final timeFmt = DateFormat('HH:mm');
    final notifyTime = event.startTime.subtract(const Duration(minutes: 15));
    final isToday = _isToday(event.startTime);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: theme.colorScheme.outline
                .withOpacity(isPast ? 0.25 : 0.6)),
      ),
      child: Opacity(
        opacity: isPast ? 0.5 : 1.0,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            // Bell icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isPast
                    ? theme.colorScheme.outline.withOpacity(0.12)
                    : color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isPast
                    ? Icons.notifications_off_rounded
                    : Icons.notifications_active_rounded,
                color: isPast
                    ? theme.colorScheme.onSurface.withOpacity(0.3)
                    : color,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface)),
                  const SizedBox(height: 3),
                  Row(children: [
                    Icon(Icons.calendar_today_outlined,
                        size: 11,
                        color: theme.colorScheme.onSurface.withOpacity(0.4)),
                    const SizedBox(width: 3),
                    Text(
                      isToday ? 'Today' : dateFmt.format(event.startTime),
                      style: TextStyle(
                          fontSize: 11,
                          color:
                              theme.colorScheme.onSurface.withOpacity(0.5)),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.access_time_rounded,
                        size: 11,
                        color: theme.colorScheme.onSurface.withOpacity(0.4)),
                    const SizedBox(width: 3),
                    Text(timeFmt.format(event.startTime),
                        style: TextStyle(
                            fontSize: 11,
                            color:
                                theme.colorScheme.onSurface.withOpacity(0.5))),
                  ]),
                  const SizedBox(height: 5),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isPast
                          ? theme.colorScheme.outline.withOpacity(0.08)
                          : AppTheme.primaryPurple.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '🔔  ${timeFmt.format(notifyTime)}  ·  15 min before',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: isPast
                              ? theme.colorScheme.onSurface.withOpacity(0.3)
                              : AppTheme.primaryPurple),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (event.recurrence != RecurrenceType.none)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6)),
                    child: Text(_recurrenceLabel(event.recurrence),
                        style: TextStyle(
                            fontSize: 10,
                            color: color,
                            fontWeight: FontWeight.w500)),
                  ),
                if (!isPast)
                  GestureDetector(
                    onTap: onCancel,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.notifications_off_outlined,
                          size: 16, color: Colors.red),
                    ),
                  ),
              ],
            ),
          ]),
        ),
      ),
    );
  }

  bool _isToday(DateTime dt) {
    final now = DateTime.now();
    return dt.year == now.year &&
        dt.month == now.month &&
        dt.day == now.day;
  }

  String _recurrenceLabel(RecurrenceType r) {
    switch (r) {
      case RecurrenceType.daily:   return 'Daily';
      case RecurrenceType.weekly:  return 'Weekly';
      case RecurrenceType.monthly: return 'Monthly';
      case RecurrenceType.none:    return '';
    }
  }
}
