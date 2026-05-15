import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:injectable/injectable.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../routing/app_router.dart';
import '../../features/tasks/domain/entities/task.dart';

@lazySingleton
class NotificationService {
  NotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  String? _pendingTaskId;

  String? get pendingTaskId => _pendingTaskId;

  Future<void> initialize() async {
    await _configureTimezone();
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings();

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
      onDidReceiveBackgroundNotificationResponse:
          _onNotificationTappedBackground,
    );

    final NotificationAppLaunchDetails? launchDetails =
        await _plugin.getNotificationAppLaunchDetails();
    final String? payload = launchDetails?.notificationResponse?.payload;
    if (launchDetails?.didNotificationLaunchApp == true && payload != null) {
      _pendingTaskId = payload;
    }

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    final dynamic androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    try {
      await androidPlugin?.requestExactAlarmsPermission();
    } catch (_) {
      // Some platform/plugin versions may not support this call.
    }
    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  String? consumePendingTaskId() {
    final String? value = _pendingTaskId;
    _pendingTaskId = null;
    return value;
  }

  void clearPendingTaskId() {
    _pendingTaskId = null;
  }

  Future<void> scheduleTaskReminder(Task task) async {
    if (task.reminderDate == null || task.isCompleted || task.isArchived) {
      await cancelTaskReminder(task.id);
      return;
    }
    if (!task.reminderDate!.isAfter(DateTime.now())) {
      await cancelTaskReminder(task.id);
      return;
    }

    final int id = _notificationId(task.id);
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'task_reminders_channel',
          'Task Reminders',
          channelDescription: 'Task reminder notifications',
          importance: Importance.max,
          priority: Priority.max,
          playSound: true,
          enableVibration: true,
          ticker: 'task-reminder',
        );
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    );
    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final tz.TZDateTime scheduledAt = tz.TZDateTime.from(
      task.reminderDate!,
      tz.local,
    );

    try {
      await _plugin.zonedSchedule(
        id: id,
        title: task.title,
        body:
            task.description?.trim().isNotEmpty == true
                ? task.description!.trim()
                : 'Task reminder',
        scheduledDate: scheduledAt,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: task.id,
      );
    } catch (_) {
      try {
        // Fallback for devices where exact-alarm permission is restricted.
        await _plugin.zonedSchedule(
          id: id,
          title: task.title,
          body:
              task.description?.trim().isNotEmpty == true
                  ? task.description!.trim()
                  : 'Task reminder',
          scheduledDate: scheduledAt,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.alarmClock,
          payload: task.id,
        );
      } catch (_) {
        // Last fallback when exact styles are unavailable.
        await _plugin.zonedSchedule(
          id: id,
          title: task.title,
          body:
              task.description?.trim().isNotEmpty == true
                  ? task.description!.trim()
                  : 'Task reminder',
          scheduledDate: scheduledAt,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: task.id,
        );
      }
    }
  }

  Future<void> cancelTaskReminder(String taskId) {
    return _plugin.cancel(id: _notificationId(taskId));
  }

  static void _onNotificationTappedBackground(NotificationResponse response) {
    // No-op in background isolate; foreground handler stores payload.
  }

  void _onNotificationTapped(NotificationResponse response) {
    _pendingTaskId = response.payload;
    AppRouter.router.go('/');
  }

  Future<void> _configureTimezone() async {
    tz.initializeTimeZones();
    final dynamic localTimezone = await FlutterTimezone.getLocalTimezone();
    String timeZoneName = 'UTC';

    if (localTimezone is String && localTimezone.isNotEmpty) {
      timeZoneName = localTimezone;
    } else {
      try {
        final String? identifier = localTimezone.identifier as String?;
        if (identifier != null && identifier.isNotEmpty) {
          timeZoneName = identifier;
        }
      } catch (_) {
        // ignore and try alternate field
      }
      if (timeZoneName == 'UTC') {
        try {
          final String? name = localTimezone.name as String?;
          if (name != null && name.isNotEmpty) {
            timeZoneName = name;
          }
        } catch (_) {
          // ignore and keep UTC fallback
        }
      }
    }

    try {
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }
  }

  int _notificationId(String taskId) {
    return taskId.hashCode & 0x7fffffff;
  }
}
