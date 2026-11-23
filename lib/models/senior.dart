import 'package:cloud_firestore/cloud_firestore.dart';

class Senior {
  final String id;
  final String name;
  final int? birthYear;
  final String? notes;
  final String? emergencyContact;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool archived;
  final DateTime? archivedAt;

  const Senior({
    required this.id,
    required this.name,
    this.birthYear,
    this.notes,
    this.emergencyContact,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.archived = false,
    this.archivedAt,
  });

  factory Senior.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;

    return Senior(
      id: doc.id,
      name: data['name'] as String,
      birthYear: (data['birthYear'] as num?)?.toInt(),
      notes: data['notes'] as String?,
      emergencyContact: data['emergencyContact'] as String?,
      createdBy: data['createdBy'] as String,

      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(0),

      updatedAt: data['updatedAt'] is Timestamp
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(0),

      archived: data['archived'] as bool? ?? false,
      archivedAt: data['archivedAt'] is Timestamp
          ? (data['archivedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'birthYear': birthYear,
      'notes': notes,
      'emergencyContact': emergencyContact,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'archived': archived,
      'archivedAt': archivedAt == null ? null : Timestamp.fromDate(archivedAt!),
    };
  }

  Senior copyWith({
    String? name,
    int? birthYear,
    String? notes,
    String? emergencyContact,
    DateTime? updatedAt,
    bool? archived,
    DateTime? archivedAt,
  }) {
    return Senior(
      id: id,
      name: name ?? this.name,
      birthYear: birthYear ?? this.birthYear,
      notes: notes ?? this.notes,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      createdBy: createdBy,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      archived: archived ?? this.archived,
      archivedAt: archivedAt ?? this.archivedAt,
    );
  }
}
