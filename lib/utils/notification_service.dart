import 'dart:ui';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:intl/intl.dart';
import 'package:calender_io/models/event.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static String _dayIcon(DateTime dt) =>
      'ic_notif_day_${dt.day.toString().padLeft(2, '0')}';

  Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    final initialized = await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );
    print('[Notif] initialize result: $initialized');

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    // Create channel
    const channel = AndroidNotificationChannel(
      'calender_channel',
      'Calender Notifications',
      description: 'All Calender.io notifications',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      enableLights: true,
    );
    await android?.createNotificationChannel(channel);
    print('[Notif] channel created');

    // Request permission
    final granted = await android?.requestNotificationsPermission();
    print('[Notif] permission granted: $granted');

    _initialized = true;
  }

  Future<void> showTestNotification() async {
    await initialize();
    print('[Notif] showing test...');

    try {
      await _plugin.show(
        1,
        'Test ${DateTime.now().day}/${DateTime.now().month}',
        'Calender.io notification test',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'calender_channel',
            'Calender Notifications',
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            color: Color(0xFF7C5CFC),
          ),
        ),
      );
      print('[Notif] show() called successfully');
    } catch (e) {
      print('[Notif] ERROR: $e');
    }
  }

  Future<void> showDailySummary(List<Event> todayEvents) async {
    await initialize();
    final now = DateTime.now();
    final dateFmt = DateFormat('EEE, MMM d yyyy');
    final timeFmt = DateFormat('HH:mm');

    final lines = todayEvents
        .map((e) => '${timeFmt.format(e.startTime)}  ${e.title}')
        .toList();
    final body = lines.isEmpty ? 'No events today' : lines.join('\n');

    try {
      await _plugin.show(
        999,
        '📅 ${dateFmt.format(now)}',
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'calender_channel',
            'Calender Notifications',
            importance: Importance.high,
            priority: Priority.high,
            icon: _dayIcon(now),
            color: const Color(0xFF7C5CFC),
            styleInformation: BigTextStyleInformation(body,
                contentTitle: '📅 ${dateFmt.format(now)}',
                summaryText: 'Calender.io'),
            subText: 'Calender.io',
          ),
        ),
      );
      print('[Notif] daily summary shown');
    } catch (e) {
      print('[Notif] daily summary ERROR: $e');
    }
  }

  Future<void> scheduleEventNotification(Event event) async {
    await initialize();
    if (!event.remindMe) return;

    final dateFmt = DateFormat('EEE, MMM d yyyy');
    final timeFmt = DateFormat('HH:mm');
    final dateStr = dateFmt.format(event.startTime);
    final timeRange = '${timeFmt.format(event.startTime)} - ${timeFmt.format(event.endTime)}';
    final reminderTime = event.startTime.subtract(const Duration(minutes: 15));

    if (reminderTime.isBefore(DateTime.now())) {
      // Show immediately if past
      await _plugin.show(
        event.id.hashCode,
        event.title,
        '$dateStr  •  $timeRange',
        NotificationDetails(
          android: AndroidNotificationDetails(
            'calender_channel',
            'Calender Notifications',
            importance: Importance.max,
            priority: Priority.high,
            icon: _dayIcon(event.startTime),
            color: const Color(0xFF7C5CFC),
          ),
        ),
      );
      return;
    }

    await _plugin.zonedSchedule(
      event.id.hashCode,
      event.title,
      '$dateStr  •  $timeRange  •  15 min reminder',
      tz.TZDateTime.from(reminderTime, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'calender_channel',
          'Calender Notifications',
          importance: Importance.max,
          priority: Priority.high,
          icon: _dayIcon(event.startTime),
          color: const Color(0xFF7C5CFC),
          styleInformation: BigTextStyleInformation(
            '$dateStr\n$timeRange',
            contentTitle: event.title,
            summaryText: 'Starting in 15 minutes',
          ),
          subText: dateStr,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
    print('[Notif] scheduled for $reminderTime');
  }

  Future<void> cancelEventNotification(String eventId) async {
    await _plugin.cancel(eventId.hashCode);
  }

  Future<void> cancelAll() async => await _plugin.cancelAll();
}
