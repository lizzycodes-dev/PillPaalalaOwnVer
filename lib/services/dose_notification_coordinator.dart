import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/dose.dart';
import '../models/reminder_settings.dart';
import 'dose_notification_sync_service.dart';
import 'firestore_service.dart';

class DoseNotificationCoordinator {
  DoseNotificationCoordinator({required this.seniorId});

  final String seniorId;

  final FirestoreService _firestoreService = FirestoreService();

  final DoseNotificationSyncService _syncService =
      DoseNotificationSyncService.instance;

  StreamSubscription<List<Dose>>? _doseSubscription;
  StreamSubscription<ReminderSettings>? _settingsSubscription;

  List<Dose>? _latestDoses;
  ReminderSettings? _latestSettings;

  bool _running = false;
  bool _syncing = false;
  bool _needsSync = false;

  Future<void> start() async {
    if (_running) return;

    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    _running = true;

    _doseSubscription = _firestoreService
        .watchDoses(seniorId)
        .listen(
          (doses) {
            debugPrint(
              '[COORDINATOR] Received ${doses.length} doses '
              'for senior $seniorId',
            );

            _latestDoses = doses;
            _requestSync();
          },
          onError: (Object error) {
            debugPrint('Dose stream error: $error');
          },
        );

    _settingsSubscription = _firestoreService
        .watchReminderSettings(seniorId)
        .listen((settings) {
          debugPrint('[COORDINATOR] Reminders enabled: ${settings.enabled}');

          _latestSettings = settings;
          _requestSync();
        });
  }

  void _requestSync() {
    if (!_running || _latestDoses == null || _latestSettings == null) {
      return;
    }

    _needsSync = true;

    if (!_syncing) {
      unawaited(_processSync());
    }
  }

  Future<void> _processSync() async {
    if (_syncing) return;

    _syncing = true;

    try {
      while (_running && _needsSync) {
        _needsSync = false;

        final doses = _latestDoses;
        final settings = _latestSettings;

        if (doses == null || settings == null) {
          continue;
        }

        await _syncService.syncSeniorDoses(
          seniorId: seniorId,
          doses: doses,
          remindersEnabled: settings.enabled,
        );
      }
    } catch (error) {
      debugPrint('Automatic notification sync failed: $error');
    } finally {
      _syncing = false;
    }
  }

  Future<void> dispose() async {
    _running = false;
    _needsSync = false;

    await _doseSubscription?.cancel();
    await _settingsSubscription?.cancel();

    _doseSubscription = null;
    _settingsSubscription = null;
  }
}
