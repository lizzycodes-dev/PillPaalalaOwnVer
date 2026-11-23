import 'package:cloud_firestore/cloud_firestore.dart';

class Member {
  final String uid;
  final String role;
  final String displayName;
  final DateTime joinedAt;

  const Member({
    required this.uid,
    required this.role,
    required this.displayName,
    required this.joinedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'role': role,
      'displayName': displayName,
      'joinedAt': Timestamp.fromDate(joinedAt),
    };
  }

  factory Member.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;

    return Member(
      uid: doc.id,
      role: data['role'] as String,
      displayName: data['displayName'] as String,
      joinedAt: (data['joinedAt'] as Timestamp).toDate(),
    );
  }
}
