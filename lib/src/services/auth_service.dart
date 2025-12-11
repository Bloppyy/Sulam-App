// lib/src/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Ensure the auth subsystem is ready / produce a resolved Future when
  /// the first auth state event arrives. This is useful if app wants to
  /// wait for Firebase to initialize auth state.
  static Future<void> ensureSignedIn() async {
    // Wait for the first auth state event (will immediately emit current user).
    await _auth.authStateChanges().first;
  }

  /// Sign Up user (vendor or buyer)
  static Future<User?> signUp({
    required String email,
    required String password,
    required String role, // "vendor" or "buyer"
    required String displayName,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = cred.user!.uid;

      // store user data in Firestore
      await _db.collection('users').doc(uid).set({
        'uid': uid,
        'email': email,
        'role': role,
        'displayName': displayName,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return cred.user;
    } catch (e, st) {
      // Use debugPrint instead of print (avoids analyzer warning)
      debugPrint('SignUp error: $e\n$st');
      return null;
    }
  }

  /// Login
  static Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return cred.user;
    } catch (e, st) {
      debugPrint('SignIn error: $e\n$st');
      return null;
    }
  }

  /// Logout
  static Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Stream of auth state changes (alias)
  static Stream<User?> get userChanges => _auth.userChanges();

  /// Helper to get current user's role (or null)
  static Future<String?> getCurrentUserRole() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _db.collection('users').doc(user.uid).get();
    if (!doc.exists) return null;
    return (doc.data()?['role'] as String?)?.toLowerCase();
  }
}
