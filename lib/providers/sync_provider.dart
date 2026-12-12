import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/sync_status.dart';
import '../services/sync_service.dart';

class SyncProvider extends ChangeNotifier {
  final SyncService _service = SyncService();

  final Map<String, StreamSubscription<dynamic>> _subscriptions = {};
  final Map<String, SnapshotMetadata?> _metadata = {};
  final Set<String> _errors = {};
  final Set<String> _seniorIds = {};

  String? _uid;
  bool _disposed = false;
  int _generation = 0;

  SyncStatus get status {
    if (_errors.isNotEmpty) {
      return SyncStatus.error;
    }

    if (_metadata.values.any(
      (metadata) => metadata?.hasPendingWrites == true,
    )) {
      return SyncStatus.syncing;
    }

    if (_metadata.isEmpty ||
        _metadata.values.any((metadata) => metadata == null)) {
      return SyncStatus.checking;
    }

    if (_metadata.values.any((metadata) => metadata?.isFromCache == true)) {
      return SyncStatus.cached;
    }

    return SyncStatus.synced;
  }

  String get statusLabel {
    switch (status) {
      case SyncStatus.checking:
        return 'Checking';
      case SyncStatus.synced:
        return 'Synced';
      case SyncStatus.syncing:
        return 'Syncing';
      case SyncStatus.cached:
        return 'Cached data';
      case SyncStatus.error:
        return 'Sync error';
    }
  }

  String get statusDescription {
    switch (status) {
      case SyncStatus.checking:
        return 'Checking synchronization status.';

      case SyncStatus.synced:
        return 'Monitored records are up to date '
            'with the server.';

      case SyncStatus.syncing:
        return 'Local changes are waiting for '
            'server confirmation.';

      case SyncStatus.cached:
        return 'Some records are loaded from local cache '
            'and may not be up to date.';

      case SyncStatus.error:
        return 'Some records could not be synchronized.';
    }
  }

  void startListening(String uid) {
    if (_disposed) return;

    _stopListening();

    _uid = uid;

    _listen('user', _service.watchUser(uid), (snapshot) => snapshot.metadata);

    _listen(
      'memberships',
      _service.watchMemberships(uid),
      (snapshot) => snapshot.metadata,
      onData: (snapshot) {
        final ids = snapshot.docs.map((doc) => doc.id).toSet();

        _updateSeniorSubscriptions(ids);
      },
    );

    _notify();
  }

  void _listen<T>(
    String key,
    Stream<T> stream,
    SnapshotMetadata Function(T) getMetadata, {
    void Function(T)? onData,
  }) {
    final generation = _generation;

    _metadata[key] = null;

    _subscriptions[key] = stream.listen(
      (snapshot) {
        if (_disposed ||
            generation != _generation ||
            !_subscriptions.containsKey(key)) {
          return;
        }

        _metadata[key] = getMetadata(snapshot);
        _errors.remove(key);

        onData?.call(snapshot);

        _notify();
      },
      onError: (Object error) {
        if (_disposed ||
            generation != _generation ||
            !_subscriptions.containsKey(key)) {
          return;
        }

        _errors.add(key);

        debugPrint('[SYNC] Listener failed: $key');

        _notify();
      },
    );
  }

  void _updateSeniorSubscriptions(Set<String> newIds) {
    final removedIds = _seniorIds.difference(newIds);
    final addedIds = newIds.difference(_seniorIds);

    for (final id in removedIds) {
      _removeListener('senior:$id');
      _removeListener('medicines:$id');
      _removeListener('doses:$id');
    }

    for (final id in addedIds) {
      _listen(
        'senior:$id',
        _service.watchSenior(id),
        (snapshot) => snapshot.metadata,
      );

      _listen(
        'medicines:$id',
        _service.watchMedicines(id),
        (snapshot) => snapshot.metadata,
      );

      _listen(
        'doses:$id',
        _service.watchDoses(id),
        (snapshot) => snapshot.metadata,
      );
    }

    _seniorIds
      ..clear()
      ..addAll(newIds);
  }

  void _removeListener(String key) {
    final subscription = _subscriptions.remove(key);

    if (subscription != null) {
      unawaited(subscription.cancel());
    }

    _metadata.remove(key);
    _errors.remove(key);
  }

  void retry() {
    final uid = _uid;

    if (uid != null) {
      startListening(uid);
    }
  }

  void _stopListening() {
    _generation++;

    for (final subscription in _subscriptions.values) {
      unawaited(subscription.cancel());
    }

    _subscriptions.clear();
    _metadata.clear();
    _errors.clear();
    _seniorIds.clear();

    _uid = null;
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;

    _stopListening();

    super.dispose();
  }
}
