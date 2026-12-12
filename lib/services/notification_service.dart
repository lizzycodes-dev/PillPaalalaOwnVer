import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'pillpaalala_medication_reminders',
    'Medication Reminders',
    description: 'Reminders for scheduled medication doses.',
    importance: Importance.high,
  );

  Future<void> initialize() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    // Initialize timezone data before checking
    // whether notifications were already initialized.
    tz_data.initializeTimeZones();

    if (_initialized) return;

    final timezoneInfo = await FlutterTimezone.getLocalTimezone();

    tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const initializationSettings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(settings: initializationSettings);

    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    _initialized = true;
  }

  Future<bool> requestPermission() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }

    await initialize();

    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    final granted = await androidPlugin?.requestNotificationsPermission();

    return granted ?? false;
  }

  Future<void> showTestNotification() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      debugPrint('Test notifications are currently Android-only.');
      return;
    }

    await initialize();

    const androidDetails = AndroidNotificationDetails(
      'pillpaalala_medication_reminders',
      'Medication Reminders',
      channelDescription: 'Reminders for scheduled medication doses.',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const notificationDetails = NotificationDetails(android: androidDetails);

    await _notifications.show(
      id: 1001,
      title: 'PillPaalala 💊',
      body: 'Your medication notification system is working!',
      notificationDetails: notificationDetails,
      payload: 'test_notification',
    );
  }

  Future<void> configureTimezone() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    tz_data.initializeTimeZones();

    final timezoneInfo = await FlutterTimezone.getLocalTimezone();

    tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));
  }

  Future<void> scheduleMedicationReminder({
    required int notificationId,
    required String medicineName,
    required DateTime scheduledAt,
    String? doseNote,
    String? payload,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    await initialize();

    if (!scheduledAt.isAfter(DateTime.now())) {
      debugPrint('Skipping past medication reminder: $medicineName');
      return;
    }

    final scheduledTime = tz.TZDateTime.from(scheduledAt, tz.local);

    const androidDetails = AndroidNotificationDetails(
      'pillpaalala_medication_reminders',
      'Medication Reminders',
      channelDescription: 'Reminders for scheduled medication doses.',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const notificationDetails = NotificationDetails(android: androidDetails);

    await _notifications.zonedSchedule(
      id: notificationId,
      title: 'PillPaalala 💊',
      body:
          'Time to take $medicineName'
          '${doseNote == null || doseNote.trim().isEmpty ? '' : ' — $doseNote'}',
      scheduledDate: scheduledTime,
      notificationDetails: notificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: payload ?? 'medication_reminder',
    );

    debugPrint('Scheduled $medicineName for $scheduledTime');
  }

  Future<void> cancelNotification(int notificationId) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    await initialize();

    await _notifications.cancel(id: notificationId);
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return [];
    }

    await initialize();

    return _notifications.pendingNotificationRequests();
  }

  Future<void> cancelMedicationReminders({String? seniorId}) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    await initialize();

    final pending = await getPendingNotifications();

    final prefix = seniorId == null ? 'dose:' : 'dose:$seniorId:';

    for (final notification in pending) {
      final payload = notification.payload;

      if (payload != null && payload.startsWith(prefix)) {
        await cancelNotification(notification.id);
      }
    }
  }
}
