import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
  _languageSubscription;
  String? _language;
  List<Dose>? _latestDoses;
  ReminderSettings? _latestSettings;

  bool _running = false;
  bool _syncing = false;
  bool _needsSync = false;

  Future<void>? _activeSync;

  Future<void> start() async {
    if (_running) return;

    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    _running = true;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      _languageSubscription = FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .snapshots()
          .listen(
            (snapshot) {
              if (!_running) return;
              final value = snapshot.data()?['language'];
              final language = value == 'fil' || value == 'ceb'
                  ? value as String
                  : 'en';
              if (_language == language) return;
              _language = language;
              _requestSync();
            },
            onError: (Object error) {
              debugPrint('[COORDINATOR] Language stream error: $error');
              if (!_running) return;
              _language ??= 'en';
              _requestSync();
            },
          );
    } else {
      _language = 'en';
    }

    _doseSubscription = _firestoreService
        .watchDoses(seniorId)
        .listen(
          (doses) {
            if (!_running) return;

            _latestDoses = doses;

            debugPrint('[COORDINATOR] Received ${doses.length} doses');

            _requestSync();
          },
          onError: (Object error) {
            _latestDoses = null;
            _handleStreamError(error);
          },
        );

    _settingsSubscription = _firestoreService
        .watchReminderSettings(seniorId)
        .listen(
          (settings) {
            if (!_running) return;

            _latestSettings = settings;

            debugPrint(
              '[COORDINATOR] Reminders enabled: '
              '${settings.enabled}',
            );

            _requestSync();
          },
          onError: (Object error) {
            _latestSettings = null;
            _handleStreamError(error);
          },
        );
  }

  void _handleStreamError(Object error) {
    debugPrint('[COORDINATOR] Stream error: $error');

    if (!_running) return;

    _requestSync();
  }

  void _requestSync() {
    if (!_running) return;

    _needsSync = true;

    if (!_syncing) {
      _activeSync = _processSync();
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

        if (doses == null || settings == null || _language == null) {
          continue;
        }

        await _syncService.syncSeniorDoses(
          seniorId: seniorId,
          doses: doses,
          remindersEnabled: settings.enabled,
          language: _language,
        );
      }
    } catch (error) {
      debugPrint('[COORDINATOR] Notification sync failed: $error');
    } finally {
      _syncing = false;

      if (_running && _needsSync) {
        _requestSync();
      }
    }
  }

  Future<void> dispose({bool cancelReminders = false}) async {
    _running = false;
    _needsSync = false;

    await _doseSubscription?.cancel();
    await _settingsSubscription?.cancel();
    await _languageSubscription?.cancel();
    _languageSubscription = null;

    _doseSubscription = null;
    _settingsSubscription = null;

    await _activeSync;

    _latestDoses = null;
    _latestSettings = null;
    _language = null;

    if (cancelReminders) {
      await _syncService.cancelSeniorReminders(seniorId);
    }
  }
}
