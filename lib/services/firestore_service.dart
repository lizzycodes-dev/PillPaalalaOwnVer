import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'subscription_service.dart';
import '../models/app_user.dart';
import '../models/reminder_settings.dart';
import '../models/dose.dart';
import '../models/medicine.dart';
import '../models/senior.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String> createSenior({
    required String name,
    int? birthYear,
    String? notes,
    String? emergencyContact,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('You must be logged in.');
    }

    final userDoc = await _db.collection('users').doc(user.uid).get();

    final accountType = userDoc.data()?['accountType'];

    final canCreateSenior =
        accountType == AppUser.caregiverType ||
        accountType == AppUser.legacyStandardType;

    if (!userDoc.exists || !canCreateSenior) {
      throw Exception('Only caregiver accounts can create senior profiles.');
    }

    if (name.trim().isEmpty) {
      throw Exception('Senior name is required.');
    }
    final subscriptionService = SubscriptionService();

    if (!await subscriptionService.canCreateSenior()) {
      throw StateError('SUBSCRIPTION_SENIOR_LIMIT');
    }

    final now = DateTime.now();

    final seniorRef = _db.collection('seniors').doc();

    final senior = Senior(
      id: seniorRef.id,
      name: name.trim(),
      birthYear: birthYear,
      notes: notes?.trim(),
      emergencyContact: emergencyContact?.trim(),
      createdBy: user.uid,
      createdAt: now,
      updatedAt: now,
    );

    final batch = _db.batch();

    batch.set(seniorRef, senior.toMap());

    batch.set(seniorRef.collection('members').doc(user.uid), {
      'role': 'caregiver',
      'displayName': user.displayName ?? '',
      'joinedAt': Timestamp.fromDate(now),
    });

    batch.set(
      _db
          .collection('users')
          .doc(user.uid)
          .collection('memberships')
          .doc(seniorRef.id),
      {
        'role': 'caregiver',
        'seniorName': name.trim(),
        'joinedAt': Timestamp.fromDate(now),
      },
    );

    batch.update(_db.collection('senior_quotas').doc(user.uid), {
      'count': FieldValue.increment(1),
      'lastSeniorId': seniorRef.id,
    });

    batch.set(_db.collection('family_quotas').doc(seniorRef.id), {
      'count': 0,
      'lastMemberUid': null,
    });

    await batch.commit();

    return seniorRef.id;
  }

  Stream<List<Senior>> watchMySeniors() {
    final user = _auth.currentUser;

    if (user == null) {
      return Stream.value(<Senior>[]);
    }

    return _db
        .collection('seniors')
        .where('createdBy', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
          final seniors = snapshot.docs
              .map((doc) => Senior.fromDoc(doc))
              .where((senior) => !senior.archived)
              .toList();

          seniors.sort((a, b) => a.name.compareTo(b.name));

          return seniors;
        });
  }

  Future<void> updateSenior({
    required String seniorId,
    required String name,
    int? birthYear,
    String? notes,
    String? emergencyContact,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('You must be logged in.');
    }

    if (name.trim().isEmpty) {
      throw Exception('Senior name is required.');
    }

    final seniorRef = _db.collection('seniors').doc(seniorId);

    await seniorRef.update({
      'name': name.trim(),
      'birthYear': birthYear,
      'notes': notes?.trim(),
      'emergencyContact': emergencyContact?.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> archiveSenior(String seniorId) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('You must be logged in.');
    }

    await _db.collection('seniors').doc(seniorId).update({
      'archived': true,
      'archivedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> restoreSenior(String seniorId) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('You must be logged in.');
    }

    await _db.collection('seniors').doc(seniorId).update({
      'archived': false,
      'archivedAt': null,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Senior>> watchArchivedSeniors() {
    final user = _auth.currentUser;

    if (user == null) {
      return Stream.value(<Senior>[]);
    }

    return _db
        .collection('seniors')
        .where('createdBy', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
          final seniors = snapshot.docs
              .map((doc) => Senior.fromDoc(doc))
              .where((senior) => senior.archived)
              .toList();

          seniors.sort((a, b) => a.name.compareTo(b.name));

          return seniors;
        });
  }

  Future<String> createMedicine({
    required String seniorId,
    required String name,
    String? form,
    String? doseNote,
    String? notes,
    required List<String> times,
    required List<int> days,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('You must be logged in.');
    }

    final trimmedName = name.trim();

    if (trimmedName.isEmpty || trimmedName.length > 100) {
      throw ArgumentError('Medicine name must contain 1 to 100 characters.');
    }

    final timePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');
    final uniqueTimes = times.toSet().toList()..sort();
    final uniqueDays = days.toSet().toList()..sort();

    if (uniqueTimes.isEmpty ||
        uniqueTimes.length > 12 ||
        uniqueTimes.any((time) => !timePattern.hasMatch(time))) {
      throw ArgumentError('Invalid medicine reminder times.');
    }

    if (uniqueDays.isEmpty ||
        uniqueDays.length > 7 ||
        uniqueDays.any((day) => day < 1 || day > 7)) {
      throw ArgumentError('Invalid medicine reminder days.');
    }

    if (startDate != null && endDate != null && endDate.isBefore(startDate)) {
      throw ArgumentError('End date cannot be earlier than start date.');
    }

    final doc = _db
        .collection('seniors')
        .doc(seniorId)
        .collection('medicines')
        .doc();

    await doc.set({
      'name': trimmedName,
      'form': form?.trim(),
      'doseNote': doseNote?.trim(),
      'notes': notes?.trim(),
      'times': uniqueTimes,
      'days': uniqueDays,
      'startDate': startDate == null ? null : Timestamp.fromDate(startDate),
      'endDate': endDate == null ? null : Timestamp.fromDate(endDate),
      'paused': false,
      'createdBy': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return doc.id;
  }

  Stream<List<Medicine>> watchMedicines(String seniorId) {
    final user = _auth.currentUser;

    if (user == null) {
      return Stream.value(<Medicine>[]);
    }

    return _db
        .collection('seniors')
        .doc(seniorId)
        .collection('medicines')
        .snapshots()
        .map((snapshot) {
          final medicines = snapshot.docs
              .map((doc) => Medicine.fromDoc(doc))
              .toList();

          medicines.sort((a, b) => a.name.compareTo(b.name));

          return medicines;
        });
  }

  Future<void> updateMedicine({
    required String seniorId,
    required String medicineId,
    required String name,
    String? form,
    String? doseNote,
    String? notes,
    required List<String> times,
    required List<int> days,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('You must be logged in.');
    }

    final trimmedName = name.trim();

    if (trimmedName.isEmpty || trimmedName.length > 100) {
      throw ArgumentError('Medicine name must contain 1 to 100 characters.');
    }

    final timePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

    final uniqueTimes = times.toSet().toList()..sort();
    final uniqueDays = days.toSet().toList()..sort();

    if (uniqueTimes.isEmpty ||
        uniqueTimes.length > 12 ||
        uniqueTimes.any((time) => !timePattern.hasMatch(time))) {
      throw ArgumentError('Invalid medicine reminder times.');
    }

    if (uniqueDays.isEmpty ||
        uniqueDays.length > 7 ||
        uniqueDays.any((day) => day < 1 || day > 7)) {
      throw ArgumentError('Invalid medicine reminder days.');
    }

    if (startDate != null && endDate != null && endDate.isBefore(startDate)) {
      throw ArgumentError('End date cannot be earlier than start date.');
    }

    await _db
        .collection('seniors')
        .doc(seniorId)
        .collection('medicines')
        .doc(medicineId)
        .update({
          'name': trimmedName,
          'form': form?.trim(),
          'doseNote': doseNote?.trim(),
          'notes': notes?.trim(),
          'times': uniqueTimes,
          'days': uniqueDays,
          'startDate': startDate == null ? null : Timestamp.fromDate(startDate),
          'endDate': endDate == null ? null : Timestamp.fromDate(endDate),
          'updatedAt': FieldValue.serverTimestamp(),
        });

    // Remove obsolete future pending doses after a schedule update.
    try {
      debugPrint('[MEDICINE UPDATE] Starting dose cleanup');

      final deletedCount = await removeFuturePendingDoses(
        seniorId: seniorId,
        medicineId: medicineId,
      );

      debugPrint(
        '[MEDICINE UPDATE] Deleted $deletedCount future pending doses',
      );
    } catch (e) {
      debugPrint('[MEDICINE UPDATE] Dose cleanup failed: $e');
      rethrow;
    }
  }

  Future<void> setMedicinePaused({
    required String seniorId,
    required String medicineId,
    required bool paused,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('You must be logged in.');
    }

    final seniorRef = _db.collection('seniors').doc(seniorId);
    final medicineRef = seniorRef.collection('medicines').doc(medicineId);

    final seniorSnapshot = await seniorRef.get();

    if (!seniorSnapshot.exists ||
        seniorSnapshot.data()?['createdBy'] != user.uid) {
      throw Exception('You cannot manage this senior.');
    }

    // Stop generating new doses while paused.
    await medicineRef.update({
      'paused': paused,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (paused) {
      // Remove only future pending doses.
      await removeFuturePendingDoses(
        seniorId: seniorId,
        medicineId: medicineId,
      );
    }
  }

  Future<int> removeFuturePendingDoses({
    required String seniorId,
    required String medicineId,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('You must be logged in.');
    }

    final seniorRef = _db.collection('seniors').doc(seniorId);

    final seniorSnapshot = await seniorRef.get();

    if (!seniorSnapshot.exists ||
        seniorSnapshot.data()?['createdBy'] != user.uid) {
      throw Exception('You cannot manage this senior.');
    }

    final snapshot = await seniorRef
        .collection('doses')
        .where('medicineId', isEqualTo: medicineId)
        .where('status', isEqualTo: 'pending')
        .get();

    final now = DateTime.now();
    var deletedCount = 0;

    // Firestore batches support a limited number of writes.
    // Process documents in smaller groups.
    const batchSize = 400;

    final futureDocs = snapshot.docs.where((doc) {
      final scheduledAt = doc.data()['scheduledAt'];

      return scheduledAt is Timestamp && scheduledAt.toDate().isAfter(now);
    }).toList();

    for (var start = 0; start < futureDocs.length; start += batchSize) {
      final end = (start + batchSize < futureDocs.length)
          ? start + batchSize
          : futureDocs.length;

      final batch = _db.batch();

      for (final doc in futureDocs.sublist(start, end)) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      deletedCount += end - start;
    }

    return deletedCount;
  }

  Future<String> createDose({
    required String seniorId,
    required String medicineId,
    required String medicineName,
    String? doseNote,
    required DateTime scheduledAt,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('You must be logged in.');
    }

    if (medicineId.trim().isEmpty || medicineName.trim().isEmpty) {
      throw ArgumentError('Medicine ID and name are required.');
    }

    final doc = _db
        .collection('seniors')
        .doc(seniorId)
        .collection('doses')
        .doc();

    await doc.set({
      'medicineId': medicineId,
      'medicineName': medicineName.trim(),
      'doseNote': doseNote?.trim(),
      'scheduledAt': Timestamp.fromDate(scheduledAt),
      'status': 'pending',
      'takenAt': null,
      'skippedAt': null,
      'skipReason': null,
      'recordedBy': null,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return doc.id;
  }

  Stream<List<Dose>> watchDoses(String seniorId) {
    final user = _auth.currentUser;

    if (user == null) {
      return Stream.value(<Dose>[]);
    }

    return _db
        .collection('seniors')
        .doc(seniorId)
        .collection('doses')
        .orderBy('scheduledAt')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) => Dose.fromDoc(doc)).toList();
        });
  }

  Future<void> markDoseTaken({
    required String seniorId,
    required String doseId,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('You must be logged in.');
    }

    await _db
        .collection('seniors')
        .doc(seniorId)
        .collection('doses')
        .doc(doseId)
        .update({
          'status': 'taken',
          'takenAt': FieldValue.serverTimestamp(),
          'skippedAt': null,
          'skipReason': null,
          'recordedBy': user.uid,
          'updatedAt': FieldValue.serverTimestamp(),
        });

    debugPrint('[MEDICINE UPDATE] Updating medicine document');
    debugPrint('[MEDICINE UPDATE] Medicine document updated');
  }

  Future<void> markDoseSkipped({
    required String seniorId,
    required String doseId,
    String? reason,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('You must be logged in.');
    }

    await _db
        .collection('seniors')
        .doc(seniorId)
        .collection('doses')
        .doc(doseId)
        .update({
          'status': 'skipped',
          'takenAt': null,
          'skippedAt': FieldValue.serverTimestamp(),
          'skipReason': reason?.trim(),
          'recordedBy': user.uid,
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  Stream<ReminderSettings> watchReminderSettings(String seniorId) {
    return _db.collection('seniors').doc(seniorId).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        throw StateError('Senior profile not found.');
      }

      final data = snapshot.data();

      return ReminderSettings.fromMap(
        data?['reminderSettings'] as Map<String, dynamic>?,
      );
    });
  }

  Future<void> updateReminderSettings({
    required String seniorId,
    required ReminderSettings settings,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('You must be signed in.');
    }

    await _db.collection('seniors').doc(seniorId).update({
      'reminderSettings': settings.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
