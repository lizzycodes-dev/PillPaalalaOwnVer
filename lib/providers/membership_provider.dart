import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/membership.dart';
import '../services/membership_service.dart';

class MembershipProvider extends ChangeNotifier {
  final MembershipService _service = MembershipService();

  StreamSubscription<List<Membership>>? _subscription;

  List<Membership> _memberships = [];
  bool _isLoading = false;
  String? _error;

  // State getters
  List<Membership> get memberships => List.unmodifiable(_memberships);

  bool get isLoading => _isLoading;

  String? get error => _error;

  bool get hasMemberships => _memberships.isNotEmpty;

  // Caregiver memberships
  List<Membership> get caregiverMemberships =>
      _memberships.where((item) => item.isCaregiver).toList();

  // Family memberships
  List<Membership> get familyMemberships =>
      _memberships.where((item) => item.isFamily).toList();

  // Senior memberships
  List<Membership> get seniorMemberships =>
      _memberships.where((item) => item.isSenior).toList();

  // Start listening to membership updates.
  void startListening() {
    stopListening(notify: false);

    _isLoading = true;
    _error = null;

    notifyListeners();

    _subscription = _service.watchMyMemberships().listen(
      (memberships) {
        _memberships = memberships;
        _isLoading = false;
        _error = null;

        notifyListeners();
      },
      onError: (Object error) {
        _memberships = [];
        _isLoading = false;
        _error = error.toString();

        notifyListeners();
      },
    );
  }

  // Find the membership for a specific senior.
  Membership? getMembership(String seniorId) {
    for (final membership in _memberships) {
      if (membership.seniorId == seniorId) {
        return membership;
      }
    }

    return null;
  }

  // Stop listening and clear membership data.
  void stopListening({bool notify = true}) {
    _subscription?.cancel();
    _subscription = null;

    _memberships = [];
    _isLoading = false;
    _error = null;

    if (notify) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
