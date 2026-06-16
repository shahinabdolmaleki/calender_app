import 'dart:convert';
import 'dart:ui';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';
import 'package:intl/intl.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    try {
      if (taskName == BackgroundService.dailyTaskName) {
        await _showDailyEventsNotification();
      } else if (taskName == BackgroundService.eventReminderTask) {
        await _showEventReminder(inputData);
      }
    } catch (_) {}
    return true;
  });
}

String _dayIcon(int day) => 'ic_notif_day_${day.toString().padLeft(2, '0')}';

Future<FlutterLocalNotificationsPlugin> _initPlugin() async {
  final plugin = FlutterLocalNotificationsPlugin();
  const settings = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
  );
  await plugin.initialize(settings);
  return plugin;
}

Future<void> _ensureChannel(FlutterLocalNotificationsPlugin plugin, String id,
    String name, Importance importance) async {
  await plugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(
          AndroidNotificationChannel(id, name, importance: importance));
}

Future<void> _showDailyEventsNotification() async {
  final plugin = await _initPlugin();
  await _ensureChannel(
      plugin, 'daily_summary', 'Daily Summary', Importance.high);

  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString('calender_events');
  final today = DateTime.now();
  final dateFmt = DateFormat('EEE, MMM d yyyy');
  final timeFmt = DateFormat('HH:mm');

  final lines = <String>[];
  if (raw != null) {
    final List<dynamic> decoded = jsonDecode(raw);
    for (final e in decoded) {
      final date = DateTime.parse(e['date'] as String);
      if (date.year == today.year &&
          date.month == today.month &&
          date.day == today.day) {
        final start = DateTime.parse(e['startTime'] as String);
        lines.add('${timeFmt.format(start)}  ${e['title']}');
      }
    }
  }

  final body =
      lines.isEmpty ? 'No events scheduled for today' : lines.join('\n');

  await plugin.show(
    999,
    '📅  ${dateFmt.format(today)}',
    body,
    NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_summary', 'Daily Summary',
        importance: Importance.high,
        priority: Priority.high,
        icon: _dayIcon(today.day), // ← today's date number
        largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        color: const Color(0xFF7C5CFC),
        styleInformation: BigTextStyleInformation(body,
            contentTitle: '📅  ${dateFmt.format(today)}',
            summaryText: 'Calender.io'),
        subText: 'Calender.io',
      ),
    ),
  );
}

Future<void> _showEventReminder(Map<String, dynamic>? data) async {
  if (data == null) return;
  final plugin = await _initPlugin();
  await _ensureChannel(
      plugin, 'event_reminders', 'Event Reminders', Importance.max);

  final title = data['title'] as String? ?? 'Event Reminder';
  final dateStr = data['dateStr'] as String? ?? '';
  final timeRange = data['timeRange'] as String? ?? '';
  final id = data['id'] as int? ?? 0;
  final day = data['day'] as int? ?? DateTime.now().day;

  await plugin.show(
    id,
    title,
    '$dateStr  •  $timeRange  •  Starting in 15 min',
    NotificationDetails(
      android: AndroidNotificationDetails(
        'event_reminders', 'Event Reminders',
        importance: Importance.max,
        priority: Priority.high,
        icon: _dayIcon(day), // ← event's date number
        largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        color: const Color(0xFF7C5CFC),
        styleInformation: BigTextStyleInformation('$dateStr\n$timeRange',
            contentTitle: title, summaryText: 'Starting in 15 minutes'),
        subText: dateStr,
        when: DateTime.now().millisecondsSinceEpoch,
        showWhen: true,
      ),
    ),
  );
}

class BackgroundService {
  static const dailyTaskName = 'calender_daily_summary';
  static const eventReminderTask = 'calender_event_reminder';

  static Future<void> initialize() async {
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
  }

  static Future<void> registerDailySummary() async {
    await Workmanager().registerOneOffTask(
      'daily_summary_now',
      dailyTaskName,
      existingWorkPolicy: ExistingWorkPolicy.replace,
      constraints: Constraints(networkType: NetworkType.notRequired),
    );
    await Workmanager().registerPeriodicTask(
      'daily_summary_periodic',
      dailyTaskName,
      frequency: const Duration(hours: 24),
      initialDelay: _timeUntilHour(8),
      existingWorkPolicy: ExistingWorkPolicy.replace,
      constraints: Constraints(networkType: NetworkType.notRequired),
    );
  }

  static Future<void> scheduleEventReminder({
    required String eventId,
    required String title,
    required String dateStr,
    required String timeRange,
    required DateTime reminderTime,
    required int dayOfMonth,
  }) async {
    final delay = reminderTime.difference(DateTime.now());
    if (delay.isNegative) return;
    await Workmanager().registerOneOffTask(
      'event_reminder_$eventId',
      eventReminderTask,
      initialDelay: delay,
      inputData: {
        'id': eventId.hashCode,
        'title': title,
        'dateStr': dateStr,
        'timeRange': timeRange,
        'day': dayOfMonth, // ← pass day number
      },
      existingWorkPolicy: ExistingWorkPolicy.replace,
      constraints: Constraints(networkType: NetworkType.notRequired),
    );
  }

  static Future<void> cancelEventReminder(String eventId) async =>
      await Workmanager().cancelByUniqueName('event_reminder_$eventId');

  static Future<void> cancelAll() async => await Workmanager().cancelAll();

  static Duration _timeUntilHour(int hour) {
    final now = DateTime.now();
    var target = DateTime(now.year, now.month, now.day, hour);
    if (target.isBefore(now)) target = target.add(const Duration(days: 1));
    return target.difference(now);
  }
}
