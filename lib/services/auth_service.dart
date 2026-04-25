import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart' as fb_core;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

import '../models/user_model.dart';
import '../firebase_options.dart';

/// Authentication service using Firebase
class AuthService {
  static final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  String? _lastError;
  String? get lastError => _lastError;

  /// Check if user is logged in
  bool get isLoggedIn => fb_core.Firebase.apps.isNotEmpty && _auth.currentUser != null;

  /// Get current user UID
  String? get currentUserId => fb_core.Firebase.apps.isNotEmpty ? _auth.currentUser?.uid : null;

  /// Get current user email
  String? get currentEmail => fb_core.Firebase.apps.isNotEmpty ? _auth.currentUser?.email : null;

  /// Sign in with Google
  Future<bool> signInWithGoogle() async {
    try {
      _lastError = null;

      if (!await _ensureFirebaseInitialized()) {
        return false;
      }

      // Web should use Firebase popup flow directly to avoid requiring
      // a separate google-signin-client_id meta tag.
      if (kIsWeb) {
        final provider = fb.GoogleAuthProvider();
        provider.addScope('email');
        provider.addScope('profile');

        final userCredential = await _auth.signInWithPopup(provider);
        final user = userCredential.user;
        if (user == null) {
          _lastError = 'Google sign-in failed';
          return false;
        }

        await _ensureUserProfile(user.uid, user.displayName ?? 'User', user.email ?? '');
        return true;
      }

      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        _lastError = 'Google sign-in was cancelled';
        return false;
      }

      final googleAuth = await googleUser.authentication;
      final credential = fb.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        _lastError = 'Google sign-in failed';
        return false;
      }

      await _ensureUserProfile(user.uid, user.displayName ?? 'User', user.email ?? '');
      return true;
    } on fb.FirebaseAuthException catch (e) {
      _lastError = _getFirebaseErrorMessage(e.code);
      return false;
    } catch (e) {
      _lastError = 'Google sign-in error: $e';
      return false;
    }
  }

  /// Firebase login with email and password
  Future<bool> login(String email, String password) async {
    try {
      if (!await _ensureFirebaseInitialized()) {
        return false;
      }

      print('Attempting login with email: $email');
      _lastError = null;
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      print('Login successful, user: ${userCredential.user?.email}');
      return true;
    } on fb.FirebaseAuthException catch (e) {
      _lastError = _getFirebaseErrorMessage(e.code);
      print('Login error: ${e.code} - ${e.message}');
      print('User message: $_lastError');
      return false;
    } catch (e) {
      _lastError = 'Unexpected error: $e';
      print('Unexpected error during login: $e');
      return false;
    }
  }

  /// Firebase register with email and password
  Future<bool> register(
    String name,
    String email,
    String password,
    String confirmPassword,
  ) async {
    try {
      if (!await _ensureFirebaseInitialized()) {
        return false;
      }

      // Validate inputs
      if (email.isEmpty || password.isEmpty || name.isEmpty) {
        print('Email, password, and name cannot be empty');
        return false;
      }

      if (password != confirmPassword) {
        print('Passwords do not match');
        return false;
      }

      if (password.length < 8) {
        print('Password must be at least 8 characters');
        return false;
      }

      print('Attempting registration with email: $email');
      // Create user account in Firebase Auth
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final userId = userCredential.user!.uid;
      print('Registration successful, userId: $userId');

      await _ensureUserProfile(userId, name, email.trim());
      _lastError = null;
      return true;
    } on fb.FirebaseAuthException catch (e) {
      _lastError = _getFirebaseErrorMessage(e.code);
      print('Registration error: ${e.code} - ${e.message}');
      print('User message: $_lastError');
      return false;
    } catch (e) {
      _lastError = 'Unexpected error: $e';
      print('Unexpected error during registration: $e');
      return false;
    }
  }

  /// Convert Firebase error codes to user-friendly messages
  String _getFirebaseErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email address';
      case 'wrong-password':
        return 'Incorrect password. Please try again';
      case 'invalid-email':
        return 'Invalid email address format';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'too-many-requests':
        return 'Too many login attempts. Please try again later';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled';
      case 'email-already-in-use':
        return 'An account already exists with this email';
      case 'weak-password':
        return 'Password is too weak. Use at least 8 characters';
      case 'invalid-credential':
        return 'Invalid email or password';
      default:
        return 'Authentication error: $code';
    }
  }

  /// Firebase logout
  Future<void> logout() async {
    try {
      if (fb_core.Firebase.apps.isEmpty) {
        return;
      }

      await _auth.signOut();
      await _googleSignIn.signOut();
    } catch (e) {
      print('Logout error: $e');
    }
  }

  /// Get current user data from Firestore
  Future<User?> getCurrentUserData() async {
    try {
      if (fb_core.Firebase.apps.isEmpty) {
        return null;
      }

      final fbUser = _auth.currentUser;
      if (fbUser == null) return null;

      final doc = await _firestore.collection('users').doc(fbUser.uid).get();
      if (!doc.exists) return null;

      final data = doc.data()! as Map<String, dynamic>;
      return User(
        id: fbUser.uid,
        name: data['name'] ?? 'User',
        email: fbUser.email ?? '',
        height: (data['height'] ?? 170).toDouble(),
        weight: (data['weight'] ?? 65).toDouble(),
        gender: data['gender'] ?? 'Not specified',
        age: data['age'] ?? 0,
        dateOfBirth: data['dateOfBirth'] != null
            ? (data['dateOfBirth'] as Timestamp).toDate()
            : DateTime.now(),
      );
    } catch (e) {
      print('Error fetching user data: $e');
      return null;
    }
  }

  /// Update user profile in Firestore
  Future<bool> updateProfile(User updatedUser) async {
    try {
      if (!await _ensureFirebaseInitialized()) {
        return false;
      }

      final userId = _auth.currentUser?.uid;
      if (userId == null) return false;

      await _firestore.collection('users').doc(userId).update({
        'name': updatedUser.name,
        'height': updatedUser.height,
        'weight': updatedUser.weight,
        'gender': updatedUser.gender,
        'age': updatedUser.age,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }

  /// Reset password
  Future<String?> resetPassword(String email) async {
    try {
      if (!await _ensureFirebaseInitialized()) {
        return null;
      }

      // Generate 6-digit OTP
      final otp = _generateOTP();
      
      await _firestore.collection('passwordResets').doc(email.trim().toLowerCase()).set({
        'otp': otp,
        'email': email.trim().toLowerCase(),
        'createdAt': FieldValue.serverTimestamp(),
        'expiresAt': Timestamp.fromDate(DateTime.now().add(const Duration(minutes: 10))),
      });

      print('OTP for $email: $otp');
      return otp;
    } catch (e) {
      print('Error sending password reset: $e');
      return null;
    }
  }

  /// Verify OTP and send password reset email
  Future<bool> verifyOTPAndSendReset(String email, String otp) async {
    try {
      if (!await _ensureFirebaseInitialized()) {
        return false;
      }

      final doc = await _firestore.collection('passwordResets').doc(email.trim().toLowerCase()).get();
      if (!doc.exists) {
        _lastError = 'OTP not found or expired';
        return false;
      }

      final data = doc.data()!;
      final storedOTP = data['otp'];
      final expiresAt = (data['expiresAt'] as Timestamp).toDate();

      if (DateTime.now().isAfter(expiresAt)) {
        _lastError = 'OTP has expired';
        await doc.reference.delete();
        return false;
      }

      if (storedOTP != otp) {
        _lastError = 'Invalid OTP';
        return false;
      }

      // Send password reset email
      await _auth.sendPasswordResetEmail(email: email.trim());

      // Delete the OTP document
      await doc.reference.delete();
      _lastError = null;
      return true;
    } catch (e) {
      _lastError = 'Error verifying OTP: $e';
      return false;
    }
  }

  /// Generate a 6-digit OTP
  String _generateOTP() {
    final random = DateTime.now().millisecondsSinceEpoch % 1000000;
    return random.toString().padLeft(6, '0');
  }

  Future<void> _ensureUserProfile(String userId, String name, String email) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) return;

      await _firestore.collection('users').doc(userId).set({
        'uid': userId,
        'name': name,
        'email': email,
        'height': 170.0,
        'weight': 65.0,
        'gender': 'Not specified',
        'age': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Warning: Failed to create user profile in Firestore: $e');
    }
  }

  Future<bool> _ensureFirebaseInitialized() async {
    if (fb_core.Firebase.apps.isNotEmpty) {
      return true;
    }

    try {
      await fb_core.Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      return true;
    } catch (e) {
      _lastError = 'Firebase initialization failed: $e';
      return false;
    }
  }
}
