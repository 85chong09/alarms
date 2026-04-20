import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/reminder.dart';

typedef OnNotificationTriggered = void Function(int reminderId);

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  OnNotificationTriggered? onNotificationTriggered;

  NotificationService._internal();

  Future<void> init() async {
    if (kIsWeb) {
      return;
    }

    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosInitializationSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: androidInitializationSettings,
      iOS: iosInitializationSettings,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _handleNotificationResponse,
    );
    
    if (Platform.isAndroid) {
      await _requestAndroidPermissions();
    }
  }

  void _handleNotificationResponse(NotificationResponse response) {
    debugPrint('收到通知响应: ${response.payload}, actionId: ${response.actionId}');
    if (response.id != null) {
      debugPrint('通知 ID: ${response.id}');
      onNotificationTriggered?.call(response.id!);
    }
  }

  Future<void> _requestAndroidPermissions() async {
    if (kIsWeb) return;

    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidImplementation?.requestNotificationsPermission();
    await androidImplementation?.requestExactAlarmsPermission();
  }

  Future<void> scheduleNotification(Reminder reminder) async {
    if (kIsWeb) return;
    if (reminder.id == null) return;

    debugPrint('调度通知: id=${reminder.id}, title=${reminder.title}, startTime=${reminder.startTime}');

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'lifecycle_reminder_channel',
      '周期提醒',
      channelDescription: '用于植物、动物、人物生长周期的周期性提醒',
      importance: Importance.high,
      priority: Priority.high,
      enableVibration: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    final tz.TZDateTime scheduledDate = _nextInstanceOfTime(reminder);
    debugPrint('下次调度时间: $scheduledDate');

    await _notificationsPlugin.zonedSchedule(
      reminder.id!,
      reminder.title,
      reminder.description ?? '请记得处理！',
      scheduledDate,
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: _getDateTimeComponents(reminder.repeatInterval),
    );
  }

  tz.TZDateTime _nextInstanceOfTime(Reminder reminder) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime.from(reminder.startTime, tz.local);

    while (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(reminder.repeatDuration);
    }

    return scheduledDate;
  }

  DateTimeComponents? _getDateTimeComponents(ReminderRepeatInterval interval) {
    switch (interval) {
      case ReminderRepeatInterval.minutes:
        return DateTimeComponents.time;
      case ReminderRepeatInterval.hours:
        return DateTimeComponents.time;
      case ReminderRepeatInterval.days:
        return DateTimeComponents.time;
      case ReminderRepeatInterval.weeks:
        return DateTimeComponents.dayOfWeekAndTime;
      case ReminderRepeatInterval.months:
        return DateTimeComponents.dayOfMonthAndTime;
      case ReminderRepeatInterval.years:
        return DateTimeComponents.dateAndTime;
    }
  }

  Future<void> cancelNotification(int id) async {
    if (kIsWeb) return;
    debugPrint('取消通知: id=$id');
    await _notificationsPlugin.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    if (kIsWeb) return;
    await _notificationsPlugin.cancelAll();
  }

  Future<void> rescheduleNotification(Reminder reminder) async {
    if (kIsWeb) return;
    if (reminder.id == null) return;
    
    debugPrint('重新调度通知: id=${reminder.id}, isActive=${reminder.isActive}');
    await cancelNotification(reminder.id!);
    if (reminder.isActive) {
      await scheduleNotification(reminder);
    }
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    if (kIsWeb) return [];
    return await _notificationsPlugin.pendingNotificationRequests();
  }
}
