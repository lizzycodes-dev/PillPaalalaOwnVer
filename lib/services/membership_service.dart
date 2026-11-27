import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/membership.dart';
import '../models/senior.dart';

class MembershipService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Watch all memberships belonging to the current user.
  Stream<List<Membership>> watchMyMemberships() {
    final user = _auth.currentUser;

    if (user == null) {
      return Stream.value(<Membership>[]);
    }

    return _db
        .collection('users')
        .doc(user.uid)
        .collection('memberships')
        .snapshots()
        .map((snapshot) {
          final memberships = snapshot.docs
              .map((doc) => Membership.fromDoc(doc))
              .toList();

          memberships.sort((a, b) => a.seniorName.compareTo(b.seniorName));

          return memberships;
        });
  }

  // Watch the current user's membership for a specific senior.
  Stream<Membership?> watchMembership(String seniorId) {
    final user = _auth.currentUser;

    if (user == null) {
      return Stream.value(null);
    }

    return _db
        .collection('users')
        .doc(user.uid)
        .collection('memberships')
        .doc(seniorId)
        .snapshots()
        .map((snapshot) {
          if (!snapshot.exists) {
            return null;
          }

          return Membership.fromDoc(snapshot);
        });
  }

  // Watch a specific senior profile.
  // Firestore Security Rules enforce access permissions.
  Stream<Senior?> watchSeniorById(String seniorId) {
    if (_auth.currentUser == null) {
      return Stream.value(null);
    }

    return _db.collection('seniors').doc(seniorId).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        return null;
      }

      return Senior.fromDoc(snapshot);
    });
  }
}
