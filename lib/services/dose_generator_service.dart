import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/medicine.dart';

class DoseGeneratorService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Initial deployment timezone: Asia/Manila (UTC+08:00).
  // This fixed offset is suitable for Philippine schedules.
  static const Duration _manilaOffset = Duration(hours: 8);

  // Maximum generation window per operation.
  static const int maxGenerationDays = 7;

  DateTime _manilaDate(DateTime instant) {
    return instant.toUtc().add(_manilaOffset);
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime.utc(date.year, date.month, date.day);
  }

  DateTime _manilaCalendarDate(DateTime instant) {
    final manila = _manilaDate(instant);
    return _dateOnly(manila);
  }

  DateTime _scheduledUtc(DateTime date, String time) {
    final parts = time.split(':');

    if (parts.length != 2) {
      throw FormatException('Invalid reminder time: $time');
    }

    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      throw FormatException('Invalid reminder time: $time');
    }

    // Date represents the Manila calendar date.
    // Subtract eight hours to obtain the UTC instant.
    return DateTime.utc(
      date.year,
      date.month,
      date.day,
      hour,
      minute,
    ).subtract(_manilaOffset);
  }

  String _doseId(String medicineId, DateTime date, String time) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    final compactTime = time.replaceAll(':', '');

    return '${medicineId}_$year$month${day}_$compactTime';
  }

  Future<int> generateDoses({
    required String seniorId,
    DateTime? startDate,
    int daysAhead = 7,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('You must be logged in.');
    }

    if (daysAhead < 1 || daysAhead > maxGenerationDays) {
      throw ArgumentError('daysAhead must be between 1 and 7.');
    }

    final seniorRef = _db.collection('seniors').doc(seniorId);

    final seniorSnapshot = await seniorRef.get();

    if (!seniorSnapshot.exists) {
      throw Exception('Senior profile not found.');
    }

    final seniorData = seniorSnapshot.data()!;

    if (seniorData['createdBy'] != user.uid) {
      throw Exception('You cannot manage this senior.');
    }

    if (seniorData['archived'] == true) {
      return 0;
    }

    final medicinesSnapshot = await seniorRef.collection('medicines').get();

    final medicines = medicinesSnapshot.docs
        .map((doc) => Medicine.fromDoc(doc))
        .where((medicine) => !medicine.paused)
        .toList();

    final firstDate = startDate == null
        ? _manilaCalendarDate(DateTime.now())
        : _manilaCalendarDate(startDate);

    final dosesRef = seniorRef.collection('doses');

    int createdCount = 0;

    for (int dayOffset = 0; dayOffset < daysAhead; dayOffset++) {
      final date = firstDate.add(Duration(days: dayOffset));

      for (final medicine in medicines) {
        if (!medicine.days.contains(date.weekday)) {
          continue;
        }

        if (medicine.startDate != null &&
            date.isBefore(_manilaCalendarDate(medicine.startDate!))) {
          continue;
        }

        if (medicine.endDate != null &&
            date.isAfter(_manilaCalendarDate(medicine.endDate!))) {
          continue;
        }

        for (final time in medicine.times) {
          final scheduledAt = _scheduledUtc(date, time);
          final id = _doseId(medicine.id, date, time);

          final doseDoc = dosesRef.doc(id);

          final wasCreated = await _db.runTransaction<bool>((
            transaction,
          ) async {
            final existing = await transaction.get(doseDoc);

            if (existing.exists) {
              return false;
            }

            transaction.set(doseDoc, {
              'medicineId': medicine.id,
              'medicineName': medicine.name,
              'doseNote': medicine.doseNote,
              'scheduledAt': Timestamp.fromDate(scheduledAt),
              'status': 'pending',
              'takenAt': null,
              'skippedAt': null,
              'skipReason': null,
              'recordedBy': null,
              'createdAt': FieldValue.serverTimestamp(),
              'updatedAt': FieldValue.serverTimestamp(),
            });

            return true;
          });

          if (wasCreated) {
            createdCount++;
          }
        }
      }
    }

    return createdCount;
  }
}
