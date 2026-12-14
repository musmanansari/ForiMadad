import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/firebase_providers.dart';
import '../../../core/utils/firebase_error_messages.dart';
import '../data/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(firebaseAuthProvider),
    ref.watch(firebaseFirestoreProvider),
  );
});

/// true = signed in, false = signed out. Drives the AuthGate.
final authStateProvider = StreamProvider<bool>((ref) {
  return ref.watch(authRepositoryProvider).watchAuthState();
});

final emailVerifiedProvider = StreamProvider<bool>((ref) {
  return ref.watch(authRepositoryProvider).watchEmailVerified();
});

/// Handles sign-in / sign-up / sign-out and exposes user-friendly errors
/// through `AsyncError` (mapped by [friendlyFirebaseError]).
class AuthController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> signIn(String email, String password) {
    return _run(() => ref.read(authRepositoryProvider).signIn(email, password));
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    return _run(
      () => ref
          .read(authRepositoryProvider)
          .signUp(name: name, email: email, password: password),
    );
  }

  Future<void> signOut() {
    return _run(() => ref.read(authRepositoryProvider).signOut());
  }

  /// Clears a stale error banner when the user starts typing again.
  void clearError() {
    if (state.hasError) state = const AsyncData<void>(null);
  }

  Future<void> _run(Future<void> Function() action) async {
    state = const AsyncLoading<void>();
    try {
      await action();
      state = const AsyncData<void>(null);
    } catch (error, stackTrace) {
      state = AsyncError<void>(friendlyFirebaseError(error), stackTrace);
    }
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);
