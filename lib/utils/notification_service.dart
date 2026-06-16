import 'dart:ui';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:intl/intl.dart';
import 'package:calender_io/models/event.dart';
import 'package:calender_io/utils/background_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  /// Returns the drawable name for today's date icon e.g. "ic_notif_day_07"
  static String _dayIcon([DateTime? dt]) {
    final day = (dt ?? DateTime.now()).day;
    return 'ic_notif_day_${day.toString().padLeft(2, '0')}';
  }

  Future<void> initialize() async {
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _plugin.initialize(
        const InitializationSettings(android: androidSettings, iOS: iosSettings));

    for (final channel in [
      const AndroidNotificationChannel(
        'event_reminders', 'Event Reminders',
        description: 'Notifications for upcoming calendar events',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      ),
      const AndroidNotificationChannel(
        'daily_summary', 'Daily Summary',
        description: 'Daily events summary on app open',
        importance: Importance.high,
      ),
    ]) {
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }

    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // ── Test notification ───────────────────────────────────────
  Future<void> showTestNotification() async {
    final dateFmt = DateFormat('EEE, MMM d yyyy');
    final now = DateTime.now();
    await _plugin.show(
      0,
      'Calender.io · Test',
      '${dateFmt.format(now)}  •  Notifications are working!',
      NotificationDetails(
        android: AndroidNotificationDetails(
          'event_reminders', 'Event Reminders',
          importance: Importance.max,
          priority: Priority.high,
          icon: _dayIcon(now),                        // ← date number icon
          largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
          color: const Color(0xFF7C5CFC),
          styleInformation: BigTextStyleInformation(
            'Date: ${dateFmt.format(now)}\nCalender.io is working correctly.',
            contentTitle: 'Test Notification',
            summaryText: 'Calender.io',
          ),
          subText: 'Calender.io',
        ),
      ),
    );
  }

  // ── Schedule event reminder ─────────────────────────────────
  Future<void> scheduleEventNotification(Event event) async {
    if (!event.remindMe) return;

    final dateFmt = DateFormat('EEE, MMM d yyyy');
    final timeFmt = DateFormat('HH:mm');
    final dateStr = dateFmt.format(event.startTime);
    final timeRange =
        '${timeFmt.format(event.startTime)} - ${timeFmt.format(event.endTime)}';
    final reminderTime = event.startTime.subtract(const Duration(minutes: 15));

    // WorkManager: survives app kill / reboot
    await BackgroundService.scheduleEventReminder(
      eventId: event.id,
      title: event.title,
      dateStr: dateStr,
      timeRange: timeRange,
      reminderTime: reminderTime,
      dayOfMonth: event.startTime.day,
    );

    // zonedSchedule: precise when app is running / in background
    if (reminderTime.isAfter(DateTime.now())) {
      await _plugin.zonedSchedule(
        event.id.hashCode,
        event.title,
        '$dateStr  •  $timeRange  •  Starting in 15 min',
        tz.TZDateTime.from(reminderTime, tz.local),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'event_reminders', 'Event Reminders',
            importance: Importance.max,
            priority: Priority.high,
            icon: _dayIcon(event.startTime),           // ← event's day icon
            largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
            color: const Color(0xFF7C5CFC),
            styleInformation: BigTextStyleInformation(
              '$dateStr\n$timeRange',
              contentTitle: event.title,
              summaryText: 'Starting in 15 minutes',
            ),
            subText: dateStr,
          ),
          iOS: const DarwinNotificationDetails(
              presentAlert: true, presentBadge: true, presentSound: true),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  Future<void> cancelEventNotification(String eventId) async {
    await _plugin.cancel(eventId.hashCode);
    await BackgroundService.cancelEventReminder(eventId);
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
    await BackgroundService.cancelAll();
  }
}
