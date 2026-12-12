import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/subscription.dart';

class SubscriptionService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String _requireUid() {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('Please sign in first.');
    }

    return user.uid;
  }

  DocumentReference<Map<String, dynamic>> _subscriptionRef(String uid) {
    return _db.collection('subscriptions').doc(uid);
  }

  Stream<Subscription> watchSubscription() {
    final uid = _requireUid();

    return _subscriptionRef(uid).snapshots().map(Subscription.fromDoc);
  }

  Future<Subscription> getSubscription() async {
    final uid = _requireUid();

    final snapshot = await _subscriptionRef(uid)
        .get(const GetOptions(source: Source.server));

    return Subscription.fromDoc(snapshot);
  }

  Future<int> getSeniorCount() async {
    final uid = _requireUid();

    final result = await _db
        .collection('seniors')
        .where('createdBy', isEqualTo: uid)
        .get(const GetOptions(source: Source.server));

    return result.docs.length;
  }

  Future<int> getFamilyCount(String seniorId) async {
    final result = await _db
        .collection('seniors')
        .doc(seniorId)
        .collection('members')
        .where('role', isEqualTo: 'family')
        .get(const GetOptions(source: Source.server));

    return result.docs.length;
  }

  Future<bool> canCreateSenior() async {
    final subscription = await getSubscription();
    final count = await getSeniorCount();

    return count < subscription.seniorLimit;
  }

  Future<bool> canInviteFamily(String seniorId) async {
    final subscription = await getSubscription();
    final count = await getFamilyCount(seniorId);

    return count < subscription.familyLimit;
  }
}
