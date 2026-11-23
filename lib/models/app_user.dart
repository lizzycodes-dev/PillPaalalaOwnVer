
import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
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

  factory AppUser.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;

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
