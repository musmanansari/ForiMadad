import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Email/password authentication (Firebase Auth) + user document creation
/// in the `users` collection, so every account has a place to store
/// favorites.
class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  AuthRepository(this._auth, this._db);

  /// true while a user is signed in; drives the AuthGate.
  Stream<bool> watchAuthState() {
    return _auth.authStateChanges().map((User? user) => user != null);
  }

  Future<void> signIn(String email, String password) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final UserCredential credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final User? user = credential.user;
    if (user == null) return;

    await user.updateDisplayName(name.trim());

    // Merge so a pre-existing doc (rare edge case) keeps its favorites.
    await _db.collection('users').doc(user.uid).set(
          <String, dynamic>{
            'uid': user.uid,
            'email': email.trim(),
            'name': name.trim(),
            'favoriteProviderIds': <String>[],
          },
          SetOptions(merge: true),
        );
  }

  Future<void> signOut() => _auth.signOut();
}
