import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required String accountType,
  }) async {
    // Allow only supported registration account types.
    final allowedAccountTypes = AppUser.registrationAccountTypes;

    if (!allowedAccountTypes.contains(accountType)) {
      throw ArgumentError('Invalid account type.');
    }

    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user!;

    final appUser = AppUser(
      uid: user.uid,
      displayName: name.trim(),
      email: email.trim(),
      accountType: accountType,
      language: 'en',
      textScale: 1.0,
      notifications: {
        'doseReminders': true,
        'sound': true,
        'snoozeMinutes': 10,
      },
      createdAt: DateTime.now(),
    );

    try {
      final batch = _db.batch();

      batch.set(_db.collection('users').doc(user.uid), appUser.toMap());

      if (accountType == AppUser.caregiverType) {
        batch.set(_db.collection('senior_quotas').doc(user.uid), {
          'count': 0,
          'lastSeniorId': null,
        });
      }

      await batch.commit();

      await user.updateDisplayName(name.trim());

      return appUser;
    } catch (_) {
      // Do not leave a newly registered user signed in
      // with an incomplete Firestore profile.
      await _auth.signOut();
      rethrow;
    }
  }

  Future<UserCredential> login({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<AppUser?> getUserProfile(String uid) async {
    final snapshot = await _db.collection('users').doc(uid).get();

    if (!snapshot.exists) {
      return null;
    }

    return AppUser.fromDoc(snapshot);
  }

  Future<void> logout() {
    return _auth.signOut();
  }
}
