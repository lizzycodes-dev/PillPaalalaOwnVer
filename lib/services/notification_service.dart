import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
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
  final Map<int, Timer> _foregroundTimers = {};
  final Set<int> upgradedIds = {};

  void _armForeground(int id, String payload, DateTime time) {
    _foregroundTimers.remove(id)?.cancel();

    final delay = time.difference(DateTime.now());

    if (!payload.startsWith('dose:') || delay.isNegative) {
      return;
    }

    debugPrint('[ALARM] Timer registered: $id');
    debugPrint('[ALARM] Triggers in ${delay.inSeconds}s');

    _foregroundTimers[id] = Timer(delay, () {
      _foregroundTimers.remove(id);

      debugPrint('[ALARM] TIMER TRIGGERED: $id');

      launchReminder = payload;
      reminderTaps.add(payload);
    });
  }

  Future<void> restoreForegroundTimers() async {
    for (final item in await getPendingNotifications()) {
      final payload = item.payload;
      if (payload == null || !payload.startsWith('dose:')) continue;
      final parts = payload.split(':');
      final millis = int.tryParse(parts.last);
      if (millis != null) {
        _armForeground(
          item.id,
          payload,
          DateTime.fromMillisecondsSinceEpoch(millis),
        );
      }
    }
  }

  final reminderTaps = StreamController<String>.broadcast();
  String? launchReminder;

  void _handleTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null && payload.startsWith('dose:')) {
      launchReminder = payload;
      reminderTaps.add(payload);
    }
  }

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

    await _notifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: _handleTap,
    );
    final launch = await _notifications.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp == true) {
      final response = launch?.notificationResponse;
      if (response != null) _handleTap(response);
    }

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

    if (granted == true) {
      await androidPlugin?.requestExactAlarmsPermission();
      await androidPlugin?.requestFullScreenIntentPermission();
      upgradedIds.clear();
    }
    return granted ?? false;
  }

  Future<String> currentLanguage() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return 'en';
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      final value = snapshot.data()?['language'];
      return value == 'fil' || value == 'ceb' ? value as String : 'en';
    } catch (error) {
      debugPrint('Unable to read notification language: $error');
      return 'en';
    }
  }

  String medicationBody(
    String language,
    String medicineName,
    String? doseNote,
  ) {
    final message = switch (language) {
      'fil' => 'Oras na para inumin o gamitin ang $medicineName',
      'ceb' => 'Oras na sa pag-inom o paggamit sa $medicineName',
      _ => 'Time to take $medicineName',
    };
    return '$message${doseNote == null || doseNote.trim().isEmpty ? '' : ' — $doseNote'}';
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
      body: switch (await currentLanguage()) {
        'fil' => 'Gumagana ang iyong mga paalala sa gamot!',
        'ceb' => 'Nagtrabaho ang imong mga pahinumdom sa tambal!',
        _ => 'Your medication notification system is working!',
      },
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
    String? language,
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

    final isDose = payload?.startsWith('dose:') ?? false;
    final androidDetails = AndroidNotificationDetails(
      isDose ? 'pillpaalala_alarm_v2' : 'pillpaalala_medication_reminders',
      isDose ? 'Medication Alarms' : 'Medication Reminders',
      importance: Importance.max,
      priority: Priority.max,
      icon: '@mipmap/ic_launcher',
      fullScreenIntent: isDose,
      category: isDose ? AndroidNotificationCategory.alarm : null,
      audioAttributesUsage: isDose
          ? AudioAttributesUsage.alarm
          : AudioAttributesUsage.notification,
      playSound: true,
      enableVibration: true,
    );
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final exact = await android?.canScheduleExactNotifications() ?? false;
    await _notifications.zonedSchedule(
      id: notificationId,
      title: 'PillPaalala 💊',
      body: medicationBody(
        language ?? await currentLanguage(),
        medicineName,
        doseNote,
      ),
      scheduledDate: scheduledTime,
      notificationDetails: NotificationDetails(android: androidDetails),
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      payload: payload ?? 'medication_reminder',
    );
    upgradedIds.add(notificationId);
    if (payload != null) _armForeground(notificationId, payload, scheduledAt);

    debugPrint('Scheduled $medicineName for $scheduledTime');
  }

  Future<void> cancelNotification(int notificationId) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    await initialize();

    _foregroundTimers.remove(notificationId)?.cancel();
    upgradedIds.remove(notificationId);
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
