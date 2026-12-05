import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import 'firebase_providers.dart';

/// Current signed-in uid (null when logged out). Everything user-specific
/// watches this, so state resets automatically on login/logout.
final authUidProvider = StreamProvider<String?>((ref) {
  return ref
      .watch(firebaseAuthProvider)
      .authStateChanges()
      .map((user) => user?.uid);
});

/// Live stream of the signed-in user's profile document.
final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final String? uid = ref.watch(authUidProvider).value;
  if (uid == null) return Stream<AppUser?>.value(null);
  return ref.watch(userRepositoryProvider).watchUser(uid);
});

/// Live stream of the signed-in user's favorite provider ids.
final favoriteIdsProvider = StreamProvider<List<String>>((ref) {
  final String? uid = ref.watch(authUidProvider).value;
  if (uid == null) return Stream<List<String>>.value(const <String>[]);
  return ref.watch(userRepositoryProvider).watchFavoriteIds(uid);
});