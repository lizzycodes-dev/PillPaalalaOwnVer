import 'package:cloud_firestore/cloud_firestore.dart';

class SyncService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchUser(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .snapshots(includeMetadataChanges: true);
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchMemberships(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('memberships')
        .snapshots(includeMetadataChanges: true);
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchSenior(String seniorId) {
    return _db
        .collection('seniors')
        .doc(seniorId)
        .snapshots(includeMetadataChanges: true);
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchMedicines(String seniorId) {
    return _db
        .collection('seniors')
        .doc(seniorId)
        .collection('medicines')
        .snapshots(includeMetadataChanges: true);
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchDoses(String seniorId) {
    return _db
        .collection('seniors')
        .doc(seniorId)
        .collection('doses')
        .snapshots(includeMetadataChanges: true);
  }
}
