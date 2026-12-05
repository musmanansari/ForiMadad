import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SuggestionRepository {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  SuggestionRepository(this._db, this._auth);

  Future<void> submit({
    required String shopName,
    required String ownerName,
    required String phone,
    required List<String> skills,
    required String address,
    required String notes,
    required String customService,
  }) async {
    final User? user = _auth.currentUser;
    if (user == null) throw StateError('Please sign in first.');

    await _db.collection('suggestions').add(<String, dynamic>{
      'userId': user.uid,
      'userEmail': user.email ?? '',
      'shopName': shopName,
      'ownerName': ownerName,
      'phone': phone,
      'skills': skills,
      'address': address,
      'notes': notes,
      'status': 'pending',
      'customService': customService,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}