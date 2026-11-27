import 'package:cloud_firestore/cloud_firestore.dart';

class Dose {
  final String id;

  // Medicine reference and snapshot information.
  final String medicineId;
  final String medicineName;
  final String? doseNote;

  // Scheduled date and time.
  final DateTime scheduledAt;

  // pending, taken, skipped, missed
  final String status;

  // Actual time the dose was marked taken.
  final DateTime? takenAt;

  // Actual time the dose was marked skipped.
  final DateTime? skippedAt;

  // Optional reason for skipping.
  final String? skipReason;

  // User who recorded the outcome.
  final String? recordedBy;

  // Firestore metadata.
  final DateTime createdAt;
  final DateTime updatedAt;

  const Dose({
    required this.id,
    required this.medicineId,
    required this.medicineName,
    this.doseNote,
    required this.scheduledAt,
    this.status = 'pending',
    this.takenAt,
    this.skippedAt,
    this.skipReason,
    this.recordedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isPending => status == 'pending';

  bool get isTaken => status == 'taken';

  bool get isSkipped => status == 'skipped';

  bool get isMissed => status == 'missed';

  bool get isOverdue {
    return isPending && scheduledAt.isBefore(DateTime.now());
  }

  factory Dose.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;

    DateTime? optionalDate(dynamic value) {
      return value is Timestamp ? value.toDate() : null;
    }

    DateTime requiredDate(dynamic value, String fieldName) {
      if (value is Timestamp) {
        return value.toDate();
      }

      throw FormatException('Dose ${doc.id} has an invalid $fieldName.');
    }

    final createdAt = requiredDate(data['createdAt'], 'createdAt');

    // Older or incomplete documents may not have updatedAt.
    final updatedAt = optionalDate(data['updatedAt']) ?? createdAt;

    return Dose(
      id: doc.id,
      medicineId: data['medicineId'] as String,
      medicineName: data['medicineName'] as String,
      doseNote: data['doseNote'] as String?,
      scheduledAt: requiredDate(data['scheduledAt'], 'scheduledAt'),
      status: data['status'] as String? ?? 'pending',
      takenAt: optionalDate(data['takenAt']),
      skippedAt: optionalDate(data['skippedAt']),
      skipReason: data['skipReason'] as String?,
      recordedBy: data['recordedBy'] as String?,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'medicineId': medicineId,
      'medicineName': medicineName,
      'doseNote': doseNote,
      'scheduledAt': Timestamp.fromDate(scheduledAt),
      'status': status,
      'takenAt': takenAt == null ? null : Timestamp.fromDate(takenAt!),
      'skippedAt': skippedAt == null ? null : Timestamp.fromDate(skippedAt!),
      'skipReason': skipReason,
      'recordedBy': recordedBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
