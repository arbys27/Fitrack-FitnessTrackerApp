import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Provider for authentication state management
class AuthProvider extends ChangeNotifier {

  /// Initialize provider and load current user
  AuthProvider() {
    _loadCurrentUser();
  }
  final AuthService _authService = AuthService();
  User? _currentUser;

  bool get isLoggedIn => _authService.isLoggedIn;
  User? get currentUser => _currentUser;
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Load current user from Firebase
  Future<void> _loadCurrentUser() async {
    if (_authService.isLoggedIn) {
      _currentUser = await _authService.getCurrentUserData();
      notifyListeners();
    }
  }

  /// Login user
  Future<bool> login(String email, String password) async {
    try {
      _errorMessage = null;
      final success = await _authService.login(email, password);
      if (success) {
        await _loadCurrentUser();
        notifyListeners();
      } else {
        _errorMessage = _authService.lastError ?? 'Invalid email or password';
      }
      return success;
    } catch (e) {
      _errorMessage = 'Login error: ${e.toString()}';
      return false;
    }
  }

  /// Sign in with Google
  Future<bool> signInWithGoogle() async {
    try {
      _errorMessage = null;
      final success = await _authService.signInWithGoogle();
      if (success) {
        await _loadCurrentUser();
        notifyListeners();
      } else {
        _errorMessage = _authService.lastError ?? 'Google sign-in failed';
      }
      return success;
    } catch (e) {
      _errorMessage = 'Google sign-in error: ${e.toString()}';
      return false;
    }
  }

  /// Register new user
  Future<bool> register(
    String name,
    String email,
    String password,
    String confirmPassword,
  ) async {
    try {
      _errorMessage = null;
      if (password != confirmPassword) {
        _errorMessage = 'Passwords do not match';
        return false;
      }
      if (password.length < 8) {
        _errorMessage = 'Password must be at least 8 characters';
        return false;
      }
      final success = await _authService.register(
        name,
        email,
        password,
        confirmPassword,
      );
      if (success) {
        await _loadCurrentUser();
        notifyListeners();
      } else {
        _errorMessage = 'Registration failed. Email may already exist.';
      }
      return success;
    } catch (e) {
      _errorMessage = 'Registration error: ${e.toString()}';
      return false;
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      _errorMessage = null;
      await _authService.logout();
      _currentUser = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Logout error: ${e.toString()}';
    }
  }

  /// Update user profile
  Future<bool> updateProfile(User updatedUser) async {
    try {
      _errorMessage = null;
      final success = await _authService.updateProfile(updatedUser);
      if (success) {
        _currentUser = updatedUser;
        notifyListeners();
      }
      return success;
    } catch (e) {
      _errorMessage = 'Profile update error: ${e.toString()}';
      return false;
    }
  }

  /// Reset password
  Future<String?> resetPassword(String email) async {
    try {
      _errorMessage = null;
      final otp = await _authService.resetPassword(email);
      if (otp == null) {
        _errorMessage = _authService.lastError ?? 'Failed to send reset email';
      }
      return otp;
    } catch (e) {
      _errorMessage = 'Reset password error: ${e.toString()}';
      return null;
    }
  }

  /// Verify OTP and send password reset email
  Future<bool> verifyOTPAndSendReset(String email, String otp) async {
    try {
      _errorMessage = null;
      final success = await _authService.verifyOTPAndSendReset(email, otp);
      if (!success) {
        _errorMessage = _authService.lastError ?? 'Failed to verify OTP';
      }
      return success;
    } catch (e) {
      _errorMessage = 'Verify OTP error: ${e.toString()}';
      return false;
    }
  }
}
