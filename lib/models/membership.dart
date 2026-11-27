import 'package:cloud_firestore/cloud_firestore.dart';

class Membership {
  final String seniorId;
  final String seniorName;
  final String role;
  final DateTime joinedAt;

  const Membership({
    required this.seniorId,
    required this.seniorName,
    required this.role,
    required this.joinedAt,
  });

  bool get isCaregiver => role == 'caregiver';

  bool get isFamily => role == 'family';

  bool get isSenior => role == 'senior';

  factory Membership.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();

    if (data == null) {
      throw StateError('Membership document not found.');
    }

    final role = data['role'];

    if (!['caregiver', 'family', 'senior'].contains(role)) {
      throw StateError('Invalid membership role: $role');
    }

    final joinedAt = data['joinedAt'];

    return Membership(
      seniorId: doc.id,
      seniorName: data['seniorName'] as String,
      role: role as String,
      joinedAt: joinedAt is Timestamp
          ? joinedAt.toDate()
          : DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'seniorName': seniorName,
      'role': role,
      'joinedAt': Timestamp.fromDate(joinedAt),
    };
  }
}
