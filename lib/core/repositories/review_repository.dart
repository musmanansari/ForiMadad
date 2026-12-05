import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/review.dart';

class ReviewRepository {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  ReviewRepository(this._db, this._auth);

  CollectionReference<Map<String, dynamic>> _reviews(String providerId) =>
      _db.collection('providers').doc(providerId).collection('reviews');

  Stream<List<Review>> watchReviews(String providerId) {
    return _reviews(providerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => Review.fromDoc(d.id, d.data())).toList());
  }

  /// One review per user per provider (doc id = uid). Submitting again
  /// edits the old review. Provider average is updated in the same
  /// transaction. Seeded rating counts as one vote:
  /// rating = (seed + sumOfStars) / (1 + reviewCount)
  Future<void> submitReview({
    required String providerId,
    required int stars,
    required String comment,
    required String userName,
  }) async {
    final String? uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Please sign in to write a review.');

    final providerRef = _db.collection('providers').doc(providerId);
    final reviewRef = _reviews(providerId).doc(uid);

    await _db.runTransaction((tx) async {
      final pSnap = await tx.get(providerRef);
      final rSnap = await tx.get(reviewRef);
      final Map<String, dynamic> data = pSnap.data() ?? <String, dynamic>{};

      final double seed = (data['seedRating'] as num?)?.toDouble() ??
          (data['rating'] as num?)?.toDouble() ??
          0;
      int count = (data['ratingCount'] as num?)?.toInt() ?? 0;
      int sum = (data['ratingSum'] as num?)?.toInt() ?? 0;

      if (rSnap.exists) {
        sum -= (rSnap.data()?['stars'] as num?)?.toInt() ?? 0;
      } else {
        count += 1;
      }
      sum += stars;

      final double avg =
      seed > 0 ? (seed + sum) / (1 + count) : sum / count;

      tx.set(reviewRef, <String, dynamic>{
        'userName': userName,
        'stars': stars,
        'comment': comment,
        'createdAt': FieldValue.serverTimestamp(),
      });
      tx.update(providerRef, <String, dynamic>{
        'seedRating': seed,
        'ratingSum': sum,
        'ratingCount': count,
        'rating': double.parse(avg.toStringAsFixed(2)),
      });
    });
  }
}