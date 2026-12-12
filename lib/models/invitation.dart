import 'package:cloud_firestore/cloud_firestore.dart';

class Invitation {
  final String code;
  final String seniorId;
  final String seniorName;
  final String role;
  final String createdBy;
  final DateTime? createdAt;
  final DateTime expiresAt;
  final String status;
  final String? usedBy;
  final DateTime? usedAt;

  const Invitation({
    required this.code,
    required this.seniorId,
    required this.seniorName,
    required this.role,
    required this.createdBy,
    required this.createdAt,
    required this.expiresAt,
    required this.status,
    this.usedBy,
    this.usedAt,
  });

  bool get isActive => status == 'active';

  bool get isUsed => status == 'used';

  bool get isRevoked => status == 'revoked';

  bool get isExpired => !DateTime.now().isBefore(expiresAt);

  bool get canBeUsed => isActive && !isExpired;

  bool get isFamily => role == 'family';

  bool get isSenior => role == 'senior';

  String get roleLabel {
    switch (role) {
      case 'family':
        return 'Family';
      case 'senior':
        return 'Senior';
      default:
        return 'Unknown';
    }
  }

  factory Invitation.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();

    if (data == null) {
      throw StateError('Invitation does not exist.');
    }

    return Invitation(
      code: doc.id,
      seniorId: data['seniorId'] as String,
      seniorName: data['seniorName'] as String,
      role: data['role'] as String,
      createdBy: data['createdBy'] as String,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      expiresAt: (data['expiresAt'] as Timestamp).toDate(),
      status: data['status'] as String,
      usedBy: data['usedBy'] as String?,
      usedAt: (data['usedAt'] as Timestamp?)?.toDate(),
    );
  }
}
