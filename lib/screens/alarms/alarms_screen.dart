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
        final upcoming = alarmedEvents.where((e) => e.startTime.isAfter(DateTime.now())).toList();
        final past    = alarmedEvents.where((e) => !e.startTime.isAfter(DateTime.now())).toList();

        return CustomScrollView(slivers: [
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: _TestBanner(),
          )),

          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Row(children: [
              _chip(Icons.notifications_active_rounded, '${upcoming.length} upcoming', AppTheme.primaryPurple),
              const SizedBox(width: 8),
              _chip(Icons.history_rounded, '${past.length} past', theme.colorScheme.onSurface.withOpacity(0.35)),
            ]),
          )),

          if (upcoming.isNotEmpty) ...[
            _header('UPCOMING', Icons.schedule_rounded, AppTheme.primaryPurple),
            SliverList(delegate: SliverChildBuilderDelegate(
              (ctx, i) => _AlarmCard(event: upcoming[i], isPast: false,
                  onCancel: () => _cancel(ctx, upcoming[i])),
              childCount: upcoming.length,
            )),
          ],

          if (past.isNotEmpty) ...[
            _header('PAST', Icons.history_rounded, theme.colorScheme.onSurface.withOpacity(0.4)),
            SliverList(delegate: SliverChildBuilderDelegate(
              (ctx, i) => _AlarmCard(event: past[i], isPast: true,
                  onCancel: () => _cancel(ctx, past[i])),
              childCount: past.length,
            )),
          ],

          if (alarmedEvents.isEmpty)
            SliverFillRemaining(child: Center(child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.notifications_off_outlined, size: 56,
                    color: theme.colorScheme.onSurface.withOpacity(0.15)),
                const SizedBox(height: 16),
                Text('No alarms set', style: TextStyle(fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface.withOpacity(0.3))),
                const SizedBox(height: 6),
                Text('Enable "Remind me" when creating an event',
                    style: TextStyle(fontSize: 13,
                        color: theme.colorScheme.onSurface.withOpacity(0.25))),
              ],
            ))),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ]);
      },
    );
  }

  Widget _chip(IconData icon, String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 12, color: color),
      const SizedBox(width: 5),
      Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
    ]),
  );

  Widget _header(String title, IconData icon, Color color) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Row(children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 6),
        Text(title, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color, letterSpacing: 0.8)),
      ]),
    ),
  );

  void _cancel(BuildContext context, Event event) async {
    final ok = await showDialog<bool>(context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Alarm'),
        content: Text('Remove alarm for "${event.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep')),
          TextButton(onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Remove', style: TextStyle(color: Colors.red))),
        ],
      ));
    if (ok == true && context.mounted) {
      context.read<CalendarBloc>().add(UpdateEventInCalendar(event.copyWith(remindMe: false)));
      await NotificationService().cancelEventNotification(event.id);
    }
  }
}

// ── Test banner ────────────────────────────────────────────────────────────────
class _TestBanner extends StatefulWidget {
  @override
  State<_TestBanner> createState() => _TestBannerState();
}

class _TestBannerState extends State<_TestBanner> {
  String _status = 'idle';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color statusColor = _status == 'sent'
        ? Colors.green
        : _status == 'error'
            ? Colors.red
            : AppTheme.primaryPurple;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primaryPurple.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primaryPurple.withOpacity(0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.notifications_none_rounded, size: 16, color: AppTheme.primaryPurple),
          const SizedBox(width: 8),
          const Expanded(child: Text('Notification Test', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
          GestureDetector(
            onTap: _status == 'loading' ? null : _sendTest,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _status == 'loading' ? 'Sending...'
                    : _status == 'sent' ? '✓ Sent'
                    : _status == 'error' ? '✗ Error'
                    : 'Send Test',
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ]),
        if (_status == 'sent') ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: const Text('✅ Notification sent! Pull down status bar to see it.',
                style: TextStyle(fontSize: 11, color: Colors.green)),
          ),
        ],
        if (_status == 'error') ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: const Text('❌ Check that notifications are enabled:\nSettings → Apps → Calender.io → Notifications → Enable',
                style: TextStyle(fontSize: 11, color: Colors.red)),
          ),
        ],
        if (_status == 'idle') ...[
          const SizedBox(height: 6),
          Text('Sends an immediate notification to verify setup.',
              style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurface.withOpacity(0.5))),
        ],
      ]),
    );
  }

  Future<void> _sendTest() async {
    setState(() => _status = 'loading');
    try {
      await NotificationService().showTestNotification();
      if (mounted) setState(() => _status = 'sent');
      await Future.delayed(const Duration(seconds: 5));
      if (mounted) setState(() => _status = 'idle');
    } catch (e) {
      if (mounted) setState(() => _status = 'error');
      await Future.delayed(const Duration(seconds: 6));
      if (mounted) setState(() => _status = 'idle');
    }
  }
}

// ── Alarm card ─────────────────────────────────────────────────────────────────
class _AlarmCard extends StatelessWidget {
  final Event event;
  final bool isPast;
  final VoidCallback onCancel;
  const _AlarmCard({required this.event, required this.isPast, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = AppTheme.categoryColor(event.category);
    final timeFmt = DateFormat('HH:mm');
    final dateFmt = DateFormat('EEE, MMM d');
    final notifyTime = event.startTime.subtract(const Duration(minutes: 15));
    final isToday = _isToday(event.startTime);

    return Opacity(
      opacity: isPast ? 0.5 : 1.0,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.colorScheme.outline.withOpacity(isPast ? 0.25 : 0.5)),
        ),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: (isPast ? theme.colorScheme.outline : color).withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isPast ? Icons.notifications_off_rounded : Icons.notifications_active_rounded,
              color: isPast ? theme.colorScheme.onSurface.withOpacity(0.3) : color,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(event.title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: theme.colorScheme.onSurface)),
            const SizedBox(height: 3),
            Row(children: [
              Icon(Icons.calendar_today_outlined, size: 11, color: theme.colorScheme.onSurface.withOpacity(0.4)),
              const SizedBox(width: 3),
              Text(isToday ? 'Today' : dateFmt.format(event.startTime),
                  style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurface.withOpacity(0.5))),
              const SizedBox(width: 8),
              Icon(Icons.access_time_rounded, size: 11, color: theme.colorScheme.onSurface.withOpacity(0.4)),
              const SizedBox(width: 3),
              Text(timeFmt.format(event.startTime),
                  style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurface.withOpacity(0.5))),
            ]),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: (isPast ? theme.colorScheme.outline : AppTheme.primaryPurple).withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('🔔  ${timeFmt.format(notifyTime)}  ·  15 min before',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500,
                      color: isPast ? theme.colorScheme.onSurface.withOpacity(0.3) : AppTheme.primaryPurple)),
            ),
          ])),
          if (!isPast) const SizedBox(width: 8),
          if (!isPast)
            GestureDetector(
              onTap: onCancel,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: Colors.red.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.notifications_off_outlined, size: 16, color: Colors.red),
              ),
            ),
        ]),
      ),
    );
  }

  bool _isToday(DateTime dt) {
    final now = DateTime.now();
    return dt.year == now.year && dt.month == now.month && dt.day == now.day;
  }
}
