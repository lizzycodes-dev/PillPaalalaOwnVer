import 'package:cloud_firestore/cloud_firestore.dart';

class Medicine {
  final String id;
  final String name;
  final String? form;
  final String? doseNote;
  final String? notes;

  // Reminder times stored in 24-hour HH:mm format.
  final List<String> times;

  // ISO weekdays: Monday = 1, Sunday = 7.
  final List<int> days;

  final DateTime? startDate;
  final DateTime? endDate;

  final bool paused;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Medicine({
    required this.id,
    required this.name,
    this.form,
    this.doseNote,
    this.notes,
    required this.times,
    required this.days,
    this.startDate,
    this.endDate,
    this.paused = false,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Medicine.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;

    DateTime? readOptionalDate(dynamic value) {
      if (value is Timestamp) {
        return value.toDate();
      }
      return null;
    }

    DateTime readRequiredDate(dynamic value, String fieldName) {
      if (value is Timestamp) {
        return value.toDate();
      }

      throw FormatException('Medicine ${doc.id} has an invalid $fieldName.');
    }

    // createdAt must always be valid.
    final createdAt = readRequiredDate(data['createdAt'], 'createdAt');

    // updatedAt may temporarily be null while Firestore
    // resolves FieldValue.serverTimestamp().
    final updatedAt = readOptionalDate(data['updatedAt']) ?? createdAt;

    return Medicine(
      id: doc.id,
      name: data['name'] as String,
      form: data['form'] as String?,
      doseNote: data['doseNote'] as String?,
      notes: data['notes'] as String?,
      times: List<String>.from(data['times'] as List<dynamic>? ?? []),
      days: List<int>.from(data['days'] as List<dynamic>? ?? []),
      startDate: readOptionalDate(data['startDate']),
      endDate: readOptionalDate(data['endDate']),
      paused: data['paused'] as bool? ?? false,
      createdBy: data['createdBy'] as String,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'form': form,
      'doseNote': doseNote,
      'notes': notes,
      'times': times,
      'days': days,
      'startDate': startDate == null ? null : Timestamp.fromDate(startDate!),
      'endDate': endDate == null ? null : Timestamp.fromDate(endDate!),
      'paused': paused,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
