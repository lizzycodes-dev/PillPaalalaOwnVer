import 'package:flutter/foundation.dart';

import '../models/dose.dart';
import 'notification_service.dart';

class DoseNotificationSyncService {
  DoseNotificationSyncService._();

  static final DoseNotificationSyncService instance =
      DoseNotificationSyncService._();

  final NotificationService _notifications = NotificationService.instance;

  static const String _prefix = 'dose:';

  // Class-level queue: shared by every synchronization request.
  Future<void> _syncQueue = Future<void>.value();

  // Generate a deterministic notification ID.
  int _notificationId(String seniorId, String doseId) {
    final key = '$seniorId:$doseId';

    var hash = 0x811c9dc5;

    for (final codeUnit in key.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }

    return hash & 0x7fffffff;
  }

  // Include the scheduled time to detect schedule changes.
  String _payload(String seniorId, Dose dose) {
    return '$_prefix$seniorId:${dose.id}:'
        '${dose.scheduledAt.toUtc().millisecondsSinceEpoch}';
  }

  // Perform one synchronization operation.
  Future<void> _performSync({
    required String seniorId,
    required List<Dose> doses,
    required bool remindersEnabled,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    await _notifications.initialize();

    final pending = await _notifications.getPendingNotifications();

    final occupiedIds = <int, String>{};

    for (final notification in pending) {
      occupiedIds[notification.id] = notification.payload ?? '';
    }

    final existing = <String, int>{};

    // Find scheduled notifications belonging to this senior.
    for (final notification in pending) {
      final payload = notification.payload;

      if (payload == null || !payload.startsWith('$_prefix$seniorId:')) {
        continue;
      }

      existing[payload] = notification.id;
    }

    final now = DateTime.now();

    // Only future pending doses are eligible.
    final eligibleDoses = remindersEnabled
        ? doses.where(
            (dose) => dose.status == 'pending' && dose.scheduledAt.isAfter(now),
          )
        : <Dose>[];

    final expected = <String, Dose>{};

    for (final dose in eligibleDoses) {
      expected[_payload(seniorId, dose)] = dose;
    }

    // Cancel outdated notifications.
    for (final entry in existing.entries) {
      if (!expected.containsKey(entry.key)) {
        await _notifications.cancelNotification(entry.value);

        occupiedIds.remove(entry.value);
      }
    }

    // Schedule missing notifications.
    for (final entry in expected.entries) {
      if (existing.containsKey(entry.key)) {
        continue;
      }

      final dose = entry.value;

      final notificationId = _notificationId(seniorId, dose.id);

      final occupiedPayload = occupiedIds[notificationId];

      if (occupiedPayload != null && occupiedPayload != entry.key) {
        final pendingAfterSync = await _notifications.getPendingNotifications();

        debugPrint('========== NOTIFICATION DEBUG ==========');
        debugPrint('Senior ID: $seniorId');
        debugPrint('Total doses received: ${doses.length}');
        debugPrint('Reminders enabled: $remindersEnabled');
        debugPrint('Eligible future doses: ${eligibleDoses.length}');
        debugPrint(
          'Total pending Android notifications: ${pendingAfterSync.length}',
        );
        debugPrint('========================================');
        continue;
      }

      await _notifications.scheduleMedicationReminder(
        notificationId: notificationId,
        medicineName: dose.medicineName,
        scheduledAt: dose.scheduledAt,
        doseNote: dose.doseNote,
        payload: entry.key,
      );
      occupiedIds[notificationId] = entry.key;
    }

    final pendingAfterSync = await _notifications.getPendingNotifications();

    debugPrint('========== NOTIFICATION DEBUG ==========');
    debugPrint('Senior ID: $seniorId');
    debugPrint('Total doses received: ${doses.length}');
    debugPrint('Reminders enabled: $remindersEnabled');
    debugPrint('Eligible future doses: ${eligibleDoses.length}');
    debugPrint(
      'Total pending Android notifications: ${pendingAfterSync.length}',
    );

    for (final notification in pendingAfterSync) {
      debugPrint(
        'Pending ID: ${notification.id}, '
        'Payload: ${notification.payload}',
      );
    }

    debugPrint('========================================');
  }

  // Public method: queue operations sequentially.
  Future<void> syncSeniorDoses({
    required String seniorId,
    required List<Dose> doses,
    required bool remindersEnabled,
  }) {
    final operation = _syncQueue.then((_) {
      return _performSync(
        seniorId: seniorId,
        doses: doses,
        remindersEnabled: remindersEnabled,
      );
    });

    // Keep the internal queue usable even if an operation fails.
    _syncQueue = operation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Notification sync failed: $error');
      },
    );

    // Let the caller handle errors from this operation.
    return operation;
  }

  Future<void> cancelSeniorReminders(String seniorId) {
    final operation = _syncQueue.then((_) {
      return _notifications.cancelMedicationReminders(seniorId: seniorId);
    });

    _syncQueue = operation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Reminder cancellation failed: $error');
      },
    );

    return operation;
  }
}
