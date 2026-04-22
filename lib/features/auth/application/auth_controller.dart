import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_providers.dart';

class AuthController extends StateNotifier<AsyncValue<void>> {
  AuthController(this._ref) : super(const AsyncData(null));

  final Ref _ref;

  void reset() {
    state = const AsyncData(null);
  }

  Future<bool> signIn({
    required String identifier,
    required String password,
  }) async {
    state = const AsyncLoading();
    try {
      await _ref.read(authServiceProvider).signIn(
            identifier: identifier,
            password: password,
          );
      state = const AsyncData(null);
      return true;
    } catch (error, stack) {
      state = AsyncError(_mapError(error), stack);
      return false;
    }
  }

  Future<bool> signUp({
    required String fullName,
    required String username,
    required String phone,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    try {
      await _ref.read(authServiceProvider).signUp(
            fullName: fullName,
            username: username,
            phone: phone,
            email: email,
            password: password,
          );
      state = const AsyncData(null);
      return true;
    } catch (error, stack) {
      state = AsyncError(_mapError(error), stack);
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    state = const AsyncLoading();
    try {
      await _ref.read(authServiceProvider).signInWithGoogle();
      state = const AsyncData(null);
      return true;
    } catch (error, stack) {
      state = AsyncError(_mapError(error), stack);
      return false;
    }
  }

  Future<bool> sendPasswordReset(String identifier) async {
    state = const AsyncLoading();
    try {
      await _ref.read(authServiceProvider).sendPasswordReset(identifier);
      state = const AsyncData(null);
      return true;
    } catch (error, stack) {
      state = AsyncError(_mapError(error), stack);
      return false;
    }
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    try {
      await _ref.read(authServiceProvider).signOut();
      state = const AsyncData(null);
    } catch (error, stack) {
      state = AsyncError(_mapError(error), stack);
    }
  }

  String _mapError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'user-disabled':
          return 'This account has been disabled.';
        case 'user-not-found':
          return 'No account found with this email or username.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email/username or password.';
        case 'email-already-in-use':
          return 'This email is already registered.';
        case 'weak-password':
          return 'Password must be at least 6 characters.';
        case 'username-already-in-use':
          return 'This username is already taken.';
        case 'network-request-failed':
          return 'Network error. Please check your connection.';
        case 'popup-closed-by-user':
          return 'Google sign-in was cancelled.';
        case 'account-exists-with-different-credential':
          return 'An account already exists with a different sign-in method.';
        default:
          return error.message ?? 'Authentication failed. Please try again.';
      }
    }

    if (error is UnsupportedError) {
      return error.message ?? 'This sign-in method is not supported here.';
    }

    return 'Something went wrong. Please try again.';
  }
}