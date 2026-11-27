import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  static const String caregiverType = 'caregiver';
  static const String familyType = 'family';
  static const String seniorType = 'senior';

  // Temporary compatibility with existing accounts.
  static const String legacyStandardType = 'standard';

  static const List<String> registrationAccountTypes = [
    caregiverType,
    familyType,
    seniorType,
  ];

  final String uid;
  final String displayName;
  final String email;
  final String accountType;
  final String language;
  final double textScale;
  final Map<String, dynamic> notifications;
  final DateTime createdAt;

  const AppUser({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.accountType,
    required this.language,
    required this.textScale,
    required this.notifications,
    required this.createdAt,
  });

  // Account role helpers.
  bool get isCaregiver => accountType == caregiverType;

  bool get isFamily => accountType == familyType;

  bool get isSenior => accountType == seniorType;

  bool get isLegacyStandard => accountType == legacyStandardType;

  bool get hasValidAccountType =>
      registrationAccountTypes.contains(accountType) || isLegacyStandard;

  String get roleLabel {
    switch (accountType) {
      case caregiverType:
        return 'Caregiver';

      case familyType:
        return 'Family';

      case seniorType:
        return 'Senior';

      case legacyStandardType:
        return 'Standard (Legacy)';

      default:
        return 'Unknown';
    }
  }

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();

    if (data == null) {
      throw StateError('User profile not found.');
    }

    return AppUser(
      uid: doc.id,
      displayName: data['displayName'] as String,
      email: data['email'] as String,
      accountType: data['accountType'] as String,
      language: data['language'] as String? ?? 'en',
      textScale: (data['textScale'] as num?)?.toDouble() ?? 1.0,
      notifications: Map<String, dynamic>.from(
        data['notifications'] as Map? ?? {},
      ),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'email': email,
      'accountType': accountType,
      'language': language,
      'textScale': textScale,
      'notifications': notifications,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
