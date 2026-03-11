import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logger/logger.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import '../../shared/models/task_model.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static final _log = Logger();

  static const _androidChannel = AndroidNotificationChannel(
    'trackmate_tasks',
    'Task Reminders',
    description: 'Reminds you to complete your scheduled tasks',
    importance: Importance.high,
  );

  /// Call this once in main() after HiveService.initHive()
  static Future<void> init() async {
    tz_data.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        _log.d('Notification tapped: ${response.payload}');
      },
    );

    // Create Android notification channel
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_androidChannel);

    _log.i('NotificationService initialized');
  }

  /// Request notification permissions (iOS / Android 13+)
  static Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final result = await android?.requestNotificationsPermission();
    return result ?? true;
  }

  /// Schedule a reminder for a task at its dueTime
  static Future<void> scheduleTaskReminder(TaskModel task) async {
    if (task.dueTime == null) return;

    final now = DateTime.now();
    var scheduledDate = DateTime(
      now.year,
      now.month,
      now.day,
      task.dueTime!.hour,
      task.dueTime!.minute,
    );

    // If time already passed today, skip (or schedule tomorrow for daily tasks)
    if (scheduledDate.isBefore(now)) {
      if (task.autoReset) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      } else {
        return;
      }
    }

    final tzDate = tz.TZDateTime.from(scheduledDate, tz.local);

    const androidDetails = AndroidNotificationDetails(
      'trackmate_tasks',
      'Task Reminders',
      channelDescription: 'Reminds you to complete scheduled tasks',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Use a stable int ID derived from task id
    final notifId = task.id.hashCode.abs() % 100000;

    try {
      await _plugin.zonedSchedule(
        notifId,
        '⏰ ${task.title}',
        'Time to check off this task — ${task.weight} pts waiting!',
        tzDate,
        details,
        payload: task.id,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.wallClockTime,
        matchDateTimeComponents: task.autoReset
            ? DateTimeComponents.time
            : null,
      );
      _log.d('Scheduled reminder for "${task.title}" at $tzDate');
    } catch (e) {
      _log.e('Failed to schedule notification: $e');
    }
  }

  /// Cancel a previously scheduled reminder
  static Future<void> cancelReminder(String taskId) async {
    final notifId = taskId.hashCode.abs() % 100000;
    await _plugin.cancel(notifId);
    _log.d('Cancelled reminder for task $taskId');
  }

  /// Cancel all scheduled notifications
  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  /// Show an instant notification (e.g., on task completion)
  static Future<void> showInstant({
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'trackmate_tasks',
      'Task Reminders',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(0, title, body, details, payload: payload);
  }
}
