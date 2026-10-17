import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/session.dart';

/// Safe service layer for authentication.
/// Automatically falls back to offline/guest mode if Firebase native configuration is not present.
class AuthService {
  static bool _firebaseAvailable = false;
  static bool get isFirebaseAvailable => _firebaseAvailable;

  /// Safely attempts to initialize Firebase without crashing the app.
  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      _firebaseAvailable = true;
    } catch (e) {
      _firebaseAvailable = false;
      debugPrint('Running in offline/guest mode (Firebase unconfigured: $e)');
    }
  }

  /// Returns current Firebase user if available and configured.
  static User? get currentFirebaseUser {
    if (!_firebaseAvailable) return null;
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  /// Signs out from both Firebase (if available) and local guest session.
  static Future<void> signOut() async {
    if (_firebaseAvailable) {
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {}
    }
    await Session.setGuest(false);
  }
}
