import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service = AuthService();

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Stream<User?> get authStateChanges => _service.authStateChanges;

  Future<AppUser?> getUserProfile(String uid) => _service.getUserProfile(uid);

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String accountType,
  }) async {
    _setLoading(true);

    try {
      await _service.register(
        name: name,
        email: email,
        password: password,
        accountType: accountType,
      );

      return true;
    } on FirebaseAuthException catch (e) {
      _error = _firebaseError(e);
      return false;
    } catch (_) {
      _error = 'Registration failed. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> login({required String email, required String password}) async {
    _setLoading(true);

    try {
      await _service.login(email: email, password: password);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _firebaseError(e);
      return false;
    } catch (_) {
      _error = 'Login failed. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() => _service.logout();

  void _setLoading(bool value) {
    _isLoading = value;
    if (value) _error = null;
    notifyListeners();
  }

  String _firebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Your password is too weak.';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Incorrect email or password.';
      case 'network-request-failed':
        return 'Check your internet connection.';
      default:
        return e.message ?? 'Authentication failed.';
    }
  }
}
