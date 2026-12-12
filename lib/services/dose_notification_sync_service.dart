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

  // Snoozes use the original ID and retain the original dose identity.
  Future<void> snooze(String seniorId, Dose dose) {
    final operation = _syncQueue.then((_) async {
      final id = _notificationId(seniorId, dose.id);
      final base = _payload(seniorId, dose);
      final pending = await _notifications.getPendingNotifications();
      if (pending.any(
        (n) =>
            n.id == id &&
            n.payload != base &&
            !(n.payload?.startsWith('$base:snooze:') ?? false),
      )) {
        throw StateError('Notification ID conflict');
      }
      final until = DateTime.now().add(const Duration(minutes: 10));
      await _notifications.scheduleMedicationReminder(
        notificationId: id,
        medicineName: dose.medicineName,
        scheduledAt: until,
        doseNote: dose.doseNote,
        payload: '$base:snooze:${until.millisecondsSinceEpoch}',
      );
    });
    _syncQueue = operation.then<void>(
      (_) {},
      onError: (Object e, StackTrace st) {},
    );
    return operation;
  }

  // Perform one synchronization operation.
  Future<void> _performSync({
    required String seniorId,
    required List<Dose> doses,
    required bool remindersEnabled,
    String? language,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    await _notifications.initialize();

    final selectedLanguage = language ?? await _notifications.currentLanguage();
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

    // Preserve a pending snooze only while its original dose is still pending.
    final snoozed = <String>{};
    for (final entry in existing.entries) {
      final parts = entry.key.split(':snooze:');
      if (parts.length != 2 || !remindersEnabled) continue;
      final until = int.tryParse(parts.last);
      if (until == null || until <= now.millisecondsSinceEpoch) continue;
      for (final dose in doses) {
        if (dose.isPending && _payload(seniorId, dose) == parts.first) {
          expected[entry.key] = dose;
          snoozed.add(parts.first);
          break;
        }
      }
    }
    // Cancel outdated notifications.
    for (final entry in existing.entries) {
      if (!expected.containsKey(entry.key)) {
        // Do not cancel a still-pending dose just as Android delivers it.
        final base = entry.key.split(':snooze:').first;
        final due = int.tryParse(entry.key.split(':').last);
        if (remindersEnabled &&
            due != null &&
            now.millisecondsSinceEpoch >= due &&
            now.millisecondsSinceEpoch - due < 120000 &&
            doses.any((d) => d.isPending && _payload(seniorId, d) == base)) {
          continue;
        }
        await _notifications.cancelNotification(entry.value);

        occupiedIds.remove(entry.value);
      }
    }

    // Schedule missing notifications.
    for (final entry in expected.entries) {
      if (snoozed.contains(entry.key) || entry.key.contains(':snooze:')) {
        continue;
      }
      final existingId = existing[entry.key];
      if (existingId != null &&
          _notifications.upgradedIds.contains(existingId) &&
          pending.any(
            (notification) =>
                notification.id == existingId &&
                notification.body ==
                    _notifications.medicationBody(
                      selectedLanguage,
                      entry.value.medicineName,
                      entry.value.doseNote,
                    ),
          )) {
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
        language: selectedLanguage,
      );
      occupiedIds[notificationId] = entry.key;
    }

    await _notifications.restoreForegroundTimers();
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
    String? language,
  }) {
    final operation = _syncQueue.then((_) {
      return _performSync(
        seniorId: seniorId,
        doses: doses,
        remindersEnabled: remindersEnabled,
        language: language,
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
