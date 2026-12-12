import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'subscription_service.dart';
import '../models/invitation.dart';

class InvitationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const Duration invitationLifetime = Duration(hours: 24);

  CollectionReference<Map<String, dynamic>> get _invitations =>
      _db.collection('invitations');

  User _requireUser() {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('Please log in first.');
    }

    return user;
  }

  // Generate a cryptographically secure invitation code.
  String _generateCode() {
    final random = Random.secure();

    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join().toUpperCase();
  }

  String _normalizeCode(String code) {
    return code.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();
  }

  // Caregiver: generate an invitation.
  Future<Invitation> generateInvitation({
    required String seniorId,
    required String role,
  }) async {
    final user = _requireUser();

    if (!['family', 'senior'].contains(role)) {
      throw ArgumentError('Invalid invitation role.');
    }

    final userDoc = await _db.collection('users').doc(user.uid).get();

    final accountType = userDoc.data()?['accountType'];

    if (accountType != 'caregiver' && accountType != 'standard') {
      throw StateError('Only caregivers can generate invitations.');
    }

    final seniorDoc = await _db.collection('seniors').doc(seniorId).get();

    final seniorData = seniorDoc.data();

    if (seniorData == null) {
      throw StateError('Senior profile not found.');
    }

    if (seniorData['createdBy'] != user.uid) {
      throw StateError('You do not own this senior profile.');
    }

    if (seniorData['archived'] == true) {
      throw StateError('Cannot invite users to an archived profile.');
    }

    if (role == 'family') {
      final subscriptionService = SubscriptionService();

      if (!await subscriptionService.canInviteFamily(seniorId)) {
        throw StateError('SUBSCRIPTION_FAMILY_LIMIT');
      }
    }

    final code = _generateCode();

    final expiresAt = DateTime.now().add(invitationLifetime);

    final invitationRef = _invitations.doc(code);

    await invitationRef.set({
      'seniorId': seniorId,
      'seniorName': seniorData['name'],
      'role': role,
      'createdBy': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
      'expiresAt': Timestamp.fromDate(expiresAt),
      'status': 'active',
      'usedBy': null,
      'usedAt': null,
    });

    final snapshot = await invitationRef.get(
      const GetOptions(source: Source.server),
    );

    return Invitation.fromDoc(snapshot);
  }

  // Family or Senior: redeem an invitation.
  Future<String> joinUsingCode(String input) async {
    final user = _requireUser();
    final code = _normalizeCode(input);

    if (!RegExp(r'^[A-F0-9]{32}$').hasMatch(code)) {
      throw const FormatException('Please enter a valid invitation code.');
    }

    final userRef = _db.collection('users').doc(user.uid);

    final invitationRef = _invitations.doc(code);

    return _db.runTransaction<String>((transaction) async {
      final userDoc = await transaction.get(userRef);

      final userData = userDoc.data();

      if (userData == null) {
        throw StateError('Account not found.');
      }

      final accountType = userData['accountType'];

      if (!['family', 'senior'].contains(accountType)) {
        throw StateError('This account cannot redeem invitations.');
      }

      final invitationDoc = await transaction.get(invitationRef);

      if (!invitationDoc.exists) {
        throw StateError('Invalid invitation code.');
      }

      final invitation = Invitation.fromDoc(invitationDoc);

      if (!invitation.canBeUsed) {
        throw StateError('This invitation is expired or unavailable.');
      }

      if (invitation.role != accountType) {
        throw StateError(
          'This invitation is not intended '
          'for your account type.',
        );
      }

      final membershipRef = userRef
          .collection('memberships')
          .doc(invitation.seniorId);

      final memberRef = _db
          .collection('seniors')
          .doc(invitation.seniorId)
          .collection('members')
          .doc(user.uid);

      final existingMembership = await transaction.get(membershipRef);

      if (existingMembership.exists) {
        throw StateError('You are already linked to this profile.');
      }

      final displayName =
          userData['displayName'] as String? ?? user.displayName ?? 'Member';

      // Create senior-side member document.
      transaction.set(memberRef, {
        'role': invitation.role,
        'displayName': displayName,
        'joinedAt': FieldValue.serverTimestamp(),
        'invitationCode': code,
      });

      // Create user-side membership document.
      transaction.set(membershipRef, {
        'role': invitation.role,
        'seniorName': invitation.seniorName,
        'joinedAt': FieldValue.serverTimestamp(),
        'invitationCode': code,
      });

      // Mark invitation as used.
      transaction.update(invitationRef, {
        'status': 'used',
        'usedBy': user.uid,
        'usedAt': FieldValue.serverTimestamp(),
      });

      if (invitation.role == 'family') {
        transaction.update(
          _db.collection('family_quotas').doc(invitation.seniorId),
          {'count': FieldValue.increment(1), 'lastMemberUid': user.uid},
        );
      }

      return invitation.seniorId;
    });
  }

  // Caregiver: revoke an unused invitation.
  Future<void> revokeInvitation(String code) async {
    _requireUser();

    await _invitations.doc(_normalizeCode(code)).update({'status': 'revoked'});
  }
}
