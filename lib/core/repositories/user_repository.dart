import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

class UserRepository {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  UserRepository(this._db, this._auth);

  static const String collectionName = 'users';

  String? get currentUid => _auth.currentUser?.uid;

  Stream<AppUser?> watchUser(String uid) {
    return _db.collection(collectionName).doc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        final User? authUser = _auth.currentUser;
        return AppUser(
          uid: uid,
          email: authUser?.email ?? '',
          name: authUser?.displayName ?? 'Customer',
          favoriteProviderIds: const <String>[],
        );
      }
      return AppUser.fromDoc(uid, snapshot.data() ?? const <String, dynamic>{});
    });
  }

  Stream<List<String>> watchFavoriteIds(String uid) {
    return watchUser(uid).map((user) {
      return user?.favoriteProviderIds ?? const <String>[];
    });
  }

  /// Adds or removes a provider id from the user's favorites.
  /// set+merge (not update) so it also works if the doc isn't created yet.
  Future<void> toggleFavorite(String providerId) async {
    final String? uid = currentUid;
    if (uid == null) {
      throw StateError('You must be signed in to save favorites.');
    }

    final DocumentReference<Map<String, dynamic>> docRef =
        _db.collection(collectionName).doc(uid);
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await docRef.get();

    final List<String> ids =
        ((snapshot.data()?['favoriteProviderIds'] as List?) ??
                const <dynamic>[])
            .cast<String>();

    await docRef.set(
      <String, dynamic>{
        'favoriteProviderIds': ids.contains(providerId)
            ? FieldValue.arrayRemove(<String>[providerId])
            : FieldValue.arrayUnion(<String>[providerId]),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> updateName(String name) async {
    final String? uid = currentUid;
    if (uid == null) return;
    await _db
        .collection(collectionName)
        .doc(uid)
        .set(<String, dynamic>{'name': name}, SetOptions(merge: true));
    await _auth.currentUser?.updateDisplayName(name);
  }
}