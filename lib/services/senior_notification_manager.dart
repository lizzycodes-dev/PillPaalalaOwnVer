import 'package:flutter/foundation.dart';

import 'dose_notification_coordinator.dart';

class SeniorNotificationManager {
  final Map<String, DoseNotificationCoordinator> _coordinators = {};

  Future<void> _queue = Future<void>.value();

  bool _disposed = false;

  Future<void> updateProfiles(Set<String> seniorIds) {
    if (_disposed) {
      return Future<void>.value();
    }

    final ids = Set<String>.of(seniorIds);

    final operation = _queue.then((_) async {
      if (_disposed) return;

      final existingIds = _coordinators.keys.toSet();

      final removedIds = existingIds.difference(ids);
      final addedIds = ids.difference(existingIds);

      for (final seniorId in removedIds) {
        final coordinator = _coordinators.remove(seniorId);

        await coordinator?.dispose(cancelReminders: true);
      }

      for (final seniorId in addedIds) {
        if (_disposed) break;

        final coordinator = DoseNotificationCoordinator(seniorId: seniorId);

        _coordinators[seniorId] = coordinator;

        await coordinator.start();

        debugPrint('[SENIOR NOTIFICATIONS] Coordinator started');
      }
    });

    _queue = operation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('[SENIOR NOTIFICATIONS] Update failed: $error');
      },
    );

    return _queue;
  }

  Future<void> dispose() async {
    _disposed = true;

    await _queue;

    final coordinators = _coordinators.values.toList();

    _coordinators.clear();

    for (final coordinator in coordinators) {
      try {
        await coordinator.dispose(cancelReminders: true);
      } catch (error) {
        debugPrint('[SENIOR NOTIFICATIONS] Cleanup failed: $error');
      }
    }
  }
}
