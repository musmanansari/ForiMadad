import 'package:firebase_auth/firebase_auth.dart';

/// Maps raw Firebase SDK errors to friendly, human-readable messages.
String friendlyFirebaseError(Object error) {
  if (error is FirebaseAuthException) {
    return switch (error.code) {
      'invalid-email' => 'That email address looks invalid. Please check it.',
      'user-disabled' => 'This account has been disabled. Contact support.',
      'user-not-found' => 'No account found with this email. Try creating one.',
      'wrong-password' ||
      'invalid-credential' =>
        'Incorrect email or password. Please try again.',
      'email-already-in-use' =>
        'An account already exists with this email. Try signing in instead.',
      'weak-password' => 'That password is too weak. Use at least 6 characters.',
      'too-many-requests' =>
        'Too many attempts. Please wait a moment, then try again.',
      'network-request-failed' =>
        'Network error. Check your internet connection and try again.',
      'operation-not-allowed' =>
        'Email/password sign-in is not enabled yet. Enable it in the '
            'Firebase Console (Authentication → Sign-in method).',
      'requires-recent-login' => 'Please sign in again to continue.',
      _ => 'Sign-in failed. Please try again.',
    };
  }

  if (error is FirebaseException) {
    return switch (error.code) {
      'permission-denied' => 'You do not have permission to do that.',
      'unavailable' => 'Firebase is unreachable right now. Try again shortly.',
      'not-found' => 'The requested data could not be found.',
      'failed-precondition' =>
        'The database could not complete the request. Try again.',
      _ => 'Something went wrong. Please try again.',
    };
  }

  return 'Something unexpected happened. Please try again.';
}
